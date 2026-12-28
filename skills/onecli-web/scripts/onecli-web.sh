#!/usr/bin/env bash
# onecli-web.sh — open the Mac mini's OneCLI dashboard for the owner, or close it.
#
# OneCLI runs in the Mini's Lima VM and publishes its web (10254) and its API
# (10256) on the VM's Docker bridge only. The web is built to call the API at
# http://localhost:10256 from the browser, so the owner's sign-in needs both
# ports on localhost: with the web alone, login fails with "Failed to fetch".
#
# Contract:
#   Usage: onecli-web.sh open|close
#   Where: on the Mini (it has the VM's Lima ssh config) or on any machine that
#          reaches the Mini by ssh. Elsewhere it runs itself on the Mini first,
#          then forwards the same ports here through its own ssh master, whose
#          control socket is this script's tunnel identity.
#   open:  checks every port before changing anything: one that already reaches
#          OneCLI is kept, one held by anything else stops the run. Then it
#          forwards the free ports and checks that the web and the login's
#          session endpoint answer. Any failure after a forward, here or on
#          the Mini, undoes the forwards this run made. Idempotent.
#   close: removes only this script's forwards: on the Mini, the forward specs
#          on the VM's Lima ssh master; here, the ssh master behind its control
#          socket. Any other listener is reported and left alone.
#   Environment overrides:
#     ONECLI_MINI    ssh alias of the Mini (default: mini)
#     ONECLI_VM      Lima VM that runs OneCLI (default: mini-services)
#     ONECLI_BRIDGE  address OneCLI publishes its ports on in the VM
#                    (default: 172.17.0.1, the compose's ONECLI_BIND_HOST)
#     ONECLI_PORTS   close only: the ports to close, "10254", "10256" or both
#                    (default). A failed open passes the Mini the ports it
#                    forwarded. open always opens both: the login needs both.
#     ONECLI_SOCKET  this script's ssh control socket off the Mini
#                    (default: ~/.ssh/onecli-web.sock)
#     SSH CURL LSOF LIMACTL  binaries; tests replace them with stubs
#   Output: progress on stderr. stdout is one JSON object:
#     open:  {"url": "http://localhost:10254/", "where": "mini"|"local",
#             "ports": [...], "created": [...]}   created: forwarded by this run
#     close: {"removed": [...], "left": [...], "where": "mini"|"local"}
#            left: ports still held by something that isn't this script's
#   Exit:  0 on success; 1 with a diagnostic on stderr otherwise; 2 on usage.

set -euo pipefail

MINI="${ONECLI_MINI:-mini}"
VM="${ONECLI_VM:-mini-services}"
BRIDGE="${ONECLI_BRIDGE:-172.17.0.1}"
SOCKET="${ONECLI_SOCKET:-$HOME/.ssh/onecli-web.sock}"
SSH="${SSH:-ssh}"
CURL="${CURL:-curl}"
LSOF="${LSOF:-lsof}"
LIMACTL="${LIMACTL:-limactl}"
# The ports the web's build names (ONECLI_EXTERNAL_URL and API_URL): others won't do.
WEB=10254
API=10256
PORTS="${ONECLI_PORTS:-$WEB $API}"

die() {
  echo "onecli-web: $*" >&2
  exit 1
}

# Defer a failed diagnostic until the forwards are accounted for. Keep trying
# stderr on every rollback step, even when the previous write failed.
LOG_STATUS=0
log() {
  # Bash 3.2 can flush a failed redirected echo to stdout after restoring fd 1.
  (echo "onecli-web: $*") >&2 || LOG_STATUS=$?
}

[[ $# -eq 1 && ( "$1" == open || "$1" == close ) ]] || {
  echo "usage: $0 open|close" >&2
  exit 2
}
ACTION="$1"
[[ "$VM" =~ ^[a-z0-9][a-z0-9-]*$ ]] || die "ONECLI_VM must be a Lima instance name (got '$VM')"
[[ "$BRIDGE" =~ ^[0-9]{1,3}(\.[0-9]{1,3}){3}$ ]] || die "ONECLI_BRIDGE must be an IPv4 address (got '$BRIDGE')"
[[ "$MINI" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || die "ONECLI_MINI must be an ssh host alias (got '$MINI')"
[[ "$PORTS" =~ ^(10254|10256)( (10254|10256))?$ ]] || die "ONECLI_PORTS must name 10254, 10256 or both (got '$PORTS')"
if [[ "$ACTION" == open && "$PORTS" != "$WEB $API" ]]; then
  die "open forwards both $WEB and $API, since the login needs both: ONECLI_PORTS is for close (got '$PORTS')"
fi

LIMA_CONFIG="$HOME/.lima/$VM/ssh.config"

# "[10254, 10256]" from "10254 10256".
json_list() {
  local out="" port
  for port in $1; do
    out="${out:+$out, }$port"
  done
  printf '[%s]' "$out"
}

# Whether 127.0.0.1:port reaches OneCLI: the web's / or the API's login session endpoint answers 200.
# Nothing listening is a no; any other curl failure stops the script. Call it in the script's own shell.
answers() {
  local url code rc=0
  url="http://127.0.0.1:$1/"
  if [[ "$1" == "$API" ]]; then
    url="http://127.0.0.1:$API/auth/get-session"
  fi
  code=$("$CURL" -s -o /dev/null -m 5 -w '%{http_code}' "$url") || rc=$?
  case "$rc" in
    0) [[ "$code" == 200 ]] ;;
    7 | 28 | 52 | 56) return 1 ;; # refused, timed out, empty reply, reset: nothing serves OneCLI there
    *) die "curl failed on $url (exit $rc)" ;;
  esac
}

# Whether lsof's stderr is warnings only: "lsof: WARNING: ..." lines and their indented continuations.
# lsof warns about a file system it can't stat, such as a stale Time Machine share, on every run, even when
# it is asked about TCP ports only, and still exits 0 for a match and 1 for none.
lsof_warned_only() {
  local line seen=0
  while IFS= read -r line; do
    if [[ "$line" == "lsof: WARNING: "* ]]; then
      seen=1
    elif [[ "$seen" -eq 0 || "$line" != [[:space:]]* ]]; then
      return 1
    fi
  done <<< "$1"
  [[ "$seen" -eq 1 ]]
}

# Whether something listens on 127.0.0.1:port; HOLDER gets lsof's rows. lsof's no-match is exit 1 with
# nothing on stderr but its warnings, which are shown once per run; any other result stops the script.
# Call it in the script's own shell.
HOLDER=""
LSOF_WARNING_SHOWN=0
listener() {
  local out err said real rc=0
  err=$(mktemp)
  out=$("$LSOF" -nP -iTCP:"$1" -sTCP:LISTEN 2> "$err") || rc=$?
  said=$(cat "$err")
  rm "$err"
  real="$said"
  if [[ -n "$said" ]] && lsof_warned_only "$said"; then
    if [[ "$LSOF_WARNING_SHOWN" -eq 0 ]]; then
      log "lsof warns about something other than TCP ports, so its answers still count:
$said"
      LSOF_WARNING_SHOWN=1
    fi
    real=""
  fi
  if [[ "$rc" -eq 0 ]]; then
    HOLDER=$(awk 'NR > 1' <<< "$out")
    return 0
  fi
  if [[ "$rc" -eq 1 && -z "$real" ]]; then
    return 1
  fi
  die "lsof failed on port $1 (exit $rc): $said"
}

# FREE gets the free ports among PORTS, after all of them are checked: a port held by something that
# doesn't reach OneCLI stops the run before anything changes.
FREE=""
preflight() {
  local port
  FREE=""
  for port in $PORTS; do
    if answers "$port"; then
      log "127.0.0.1:$port already reaches OneCLI $1"
    elif listener "$port"; then
      die "127.0.0.1:$port $1 is held by something that isn't OneCLI:
$HOLDER"
    else
      FREE="${FREE:+$FREE }$port"
    fi
  done
}

# Whether an ssh master answers on a control socket: "-S socket host" or "-F config host". MASTER_PID gets
# its pid. ssh's exit 255 with "No such file or directory" (no socket) or "Connection refused" (its master is
# gone) is "no master"; any other result stops the script with ssh's own words.
MASTER_PID=""
master_up() {
  local said rc=0
  said=$("$SSH" "$1" "$2" -O check "$3" 2>&1 < /dev/null) || rc=$?
  if [[ "$rc" -eq 0 ]]; then
    MASTER_PID=$(sed -n 's/.*(pid=\([0-9]*\)).*/\1/p' <<< "$said")
    [[ -n "$MASTER_PID" ]] || die "ssh -O check on $2 answered without a pid: $said"
    return 0
  fi
  if [[ "$rc" -eq 255 && "$said" =~ Control\ socket\ connect.*(No\ such\ file\ or\ directory|Connection\ refused) ]]; then
    return 1
  fi
  die "ssh -O check on $2 failed (exit $rc): $said"
}

verify() {
  local port
  for port in $PORTS; do
    answers "$port" || return 1
  done
}

# --- On the Mini: forward specs on the VM's Lima ssh master, which outlives this script. Run from another
# machine, this script arrives on stdin, so every command that could read stdin gets /dev/null.

lima_forward() {
  "$SSH" -F "$LIMA_CONFIG" -O "$1" -L "127.0.0.1:$2:$BRIDGE:$2" "lima-$VM" < /dev/null
}

# Every port is tried; a port whose cancel fails is reported and makes the return non-zero.
mini_rollback() {
  local port rc failed=0
  for port in $1; do
    rc=0
    lima_forward cancel "$port" || rc=$?
    if [[ "$rc" -eq 0 ]]; then
      log "undid the Mini's 127.0.0.1:$port forward"
    else
      log "COULDN'T undo the Mini's 127.0.0.1:$port forward (ssh -O cancel exit $rc): it is still open"
      failed=1
    fi
  done
  return "$failed"
}

CREATED=""
mini_open() {
  local port rc
  log "checking the $VM VM"
  "$LIMACTL" shell --start=false "$VM" -- true < /dev/null
  preflight "on the Mini"
  for port in $FREE; do
    rc=0
    lima_forward forward "$port" || rc=$?
    if [[ "$rc" -ne 0 ]]; then
      die "couldn't forward 127.0.0.1:$port on the Mini to $BRIDGE:$port in $VM (ssh -O forward exit $rc)"
    fi
    CREATED="${CREATED:+$CREATED }$port"
    log "forwarded 127.0.0.1:$port on the Mini to $BRIDGE:$port in $VM"
  done
  verify || die "OneCLI doesn't answer through the Mini's forwards (web: /, API: /auth/get-session)"
}

REMOVED=""
LEFT=""
mini_close() {
  local port master="" pid
  # The Lima master's pid tells its forwards from other listeners. Without a master, none are ours.
  if master_up -F "$LIMA_CONFIG" "lima-$VM"; then
    master="$MASTER_PID"
  fi
  for port in $PORTS; do
    if ! listener "$port"; then
      log "127.0.0.1:$port isn't forwarded on the Mini"
      continue
    fi
    pid=$(awk 'NR == 1 { print $2 }' <<< "$HOLDER")
    if [[ -z "$master" || "$pid" != "$master" ]]; then
      log "127.0.0.1:$port on the Mini is held by something other than the Lima master, left alone:
$HOLDER"
      LEFT="${LEFT:+$LEFT }$port"
      continue
    fi
    lima_forward cancel "$port"
    if listener "$port"; then
      die "127.0.0.1:$port on the Mini is still held after cancelling its forward:
$HOLDER"
    fi
    REMOVED="${REMOVED:+$REMOVED }$port"
    log "removed the Mini's 127.0.0.1:$port forward"
  done
}

# --- Anywhere else: the same script runs on the Mini, then this script's own ssh master forwards here.

# Homebrew's limactl and bash aren't on a non-interactive ssh session's default PATH.
on_mini() {
  "$SSH" "$MINI" "PATH=/opt/homebrew/bin:/usr/local/bin:\$PATH ONECLI_VM=$VM ONECLI_BRIDGE=$BRIDGE ONECLI_PORTS='$2' bash -s -- $1" \
    < "${BASH_SOURCE[0]}"
}

# Whether this script's ssh master answers on SOCKET. A socket file whose master is gone is removed.
tunnel_up() {
  [[ -e "$SOCKET" ]] || return 1
  if master_up -S "$SOCKET" "$MINI"; then
    return 0
  fi
  rm "$SOCKET"
  log "removed this script's stale control socket $SOCKET: its master is gone"
  return 1
}

local_open() {
  local port remote rc forwards=""
  preflight "here"
  [[ -n "$FREE" ]] || return 0
  if tunnel_up; then
    die "this script's tunnel ($SOCKET) is up, yet 127.0.0.1:$FREE here doesn't reach OneCLI: close, then open"
  fi
  mkdir -p "$(dirname "$SOCKET")" # before the Mini changes: what can fail here fails first
  for port in $FREE; do
    forwards="$forwards -L 127.0.0.1:$port:127.0.0.1:$port"
  done
  rc=0
  remote=$(on_mini open "$PORTS") || rc=$?
  if [[ "$rc" -ne 0 ]]; then
    die "opening OneCLI's ports on $MINI failed (exit $rc; its diagnostic is above). Run close: it removes whatever of this script's is left"
  fi
  # The Mini's stdout is exactly the open line this script prints there, with a created list in order:
  # anything else is refused, and every port this script may have forwarded on the Mini is undone.
  if [[ "$remote" =~ ^\{\"url\":\ \"http://localhost:$WEB/\",\ \"where\":\ \"mini\",\ \"ports\":\ \[$WEB,\ $API\],\ \"created\":\ \[($WEB|$API|$WEB,\ $API)?\]\}$ ]]; then
    MINI_CREATED="${BASH_REMATCH[1]//,/}"
  else
    MINI_CREATED="$PORTS"
    die "the Mini's open answered with something other than its open line: $remote"
  fi
  # After -f forks, OpenSSH (8.4 on) puts the master's stdin, stdout and stderr on /dev/null: a caller
  # reading this script through a pipe isn't held open by the tunnel. ExitOnForwardFailure reports first.
  rc=0
  # shellcheck disable=SC2086 # forwards holds whole "-L spec" words
  "$SSH" -f -N -M -S "$SOCKET" -o ControlPersist=no -o ExitOnForwardFailure=yes -o ServerAliveInterval=30 \
    $forwards "$MINI" || rc=$?
  if [[ "$rc" -ne 0 ]]; then
    die "couldn't forward$forwards through $MINI (ssh exit $rc)"
  fi
  TUNNEL_STARTED=1
  CREATED="$FREE"
  log "forwarded$forwards through $MINI (control socket $SOCKET)"
  verify || die "OneCLI doesn't answer through the tunnel (web: /, API: /auth/get-session)"
}

local_close() {
  local port held="" tries=0
  for port in $PORTS; do
    if listener "$port"; then
      held="${held:+$held }$port"
    fi
  done
  if tunnel_up; then
    "$SSH" -S "$SOCKET" -O exit "$MINI"
    log "stopped this script's tunnel ($SOCKET)"
  else
    log "this script has no tunnel here"
    tries=10 # nothing of ours is exiting: no wait
  fi
  for port in $held; do
    # The master releases its ports as it exits: give it a few seconds.
    while listener "$port" && [[ "$tries" -lt 10 ]]; do
      tries=$((tries + 1))
      sleep 0.5
    done
    if listener "$port"; then
      log "127.0.0.1:$port here is held by something that isn't this script's tunnel, left alone:
$HOLDER"
      LEFT="${LEFT:+$LEFT }$port"
    else
      REMOVED="${REMOVED:+$REMOVED }$port"
    fi
  done
  on_mini close "$PORTS" >&2
}

if [[ -f "$LIMA_CONFIG" ]]; then
  where=mini
else
  where=local
fi

# An open that fails after a forward, at any point, undoes this run's forwards and keeps its exit status.
OPEN_DONE=0
MINI_CREATED=""
TUNNEL_STARTED=0
# Each step runs even when an earlier one fails; a failed step is named, and the exit stays non-zero.
undo_failed_open() {
  local rc=$? step
  trap - EXIT
  if [[ "$ACTION" == open && "$OPEN_DONE" -ne 1 ]]; then
    [[ "$rc" -ne 0 ]] || rc=1
    if [[ "$TUNNEL_STARTED" -eq 1 ]]; then
      step=0
      "$SSH" -S "$SOCKET" -O exit "$MINI" >&2 || step=$?
      if [[ "$step" -eq 0 ]]; then
        log "undid this run's tunnel"
      else
        log "COULDN'T stop this run's tunnel ($SOCKET; ssh -O exit exit $step): its ports here are still open; run close to retry"
      fi
    fi
    if [[ -n "$MINI_CREATED" ]]; then
      step=0
      on_mini close "$MINI_CREATED" >&2 || step=$?
      if [[ "$step" -eq 0 ]]; then
        log "undid this run's forwards on the Mini"
      else
        log "COULDN'T undo this run's forwards on the Mini ($MINI_CREATED; its close exit $step): run close to retry"
      fi
    fi
    if [[ "$where" == mini && -n "$CREATED" ]]; then
      if ! mini_rollback "$CREATED"; then
        log "run close to retry"
      fi
    fi
  fi
  exit "$rc"
}
trap undo_failed_open EXIT

if [[ "$ACTION" == close ]]; then
  "${where}_close"
  printf '{"removed": %s, "left": %s, "where": "%s"}\n' "$(json_list "$REMOVED")" "$(json_list "$LEFT")" "$where"
  exit "$LOG_STATUS"
fi

# Bash on Linux can reuse a closed standard descriptor for the read-only script.
if [ -e /dev/fd/2 ] && [ ! /dev/fd/2 -ef "$0" ]; then
  [ -e /dev/fd/1 ] && [ ! /dev/fd/1 -ef "$0" ] || die "stdout is closed; reconnect stdout and rerun open"
else
  if [ -e /dev/fd/1 ] && [ ! /dev/fd/1 -ef "$0" ]; then
    echo "onecli-web: stderr is closed; reconnect stderr and rerun open"
  fi
  exit 1
fi

# With 2>&1 a disconnected reader breaks progress, the URL and rollback diagnostics.
# Let writes return errors so the EXIT trap can finish every cancellation.
trap '' PIPE
"${where}_open"
verify || die "127.0.0.1 doesn't reach OneCLI on every port of $PORTS (web: /, API: /auth/get-session)"
log "the web and its login API both answer"
if [[ "$LOG_STATUS" -ne 0 ]]; then
  exit "$LOG_STATUS"
fi
printf '{"url": "http://localhost:%d/", "where": "%s", "ports": %s, "created": %s}\n' \
  "$WEB" "$where" "$(json_list "$PORTS")" "$(json_list "$CREATED")" || {
    rc=$?
    die "couldn't write the dashboard URL to stdout (exit $rc); keep the stdout reader connected and rerun open after rollback"
  }
OPEN_DONE=1
