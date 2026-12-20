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
#          session endpoint answer. A failure after a forward undoes the
#          forwards this run made. Idempotent.
#   close: removes only this script's forwards: on the Mini, the forward specs
#          on the VM's Lima ssh master; here, the ssh master behind its control
#          socket. Any other listener is reported and left alone.
#   Environment overrides:
#     ONECLI_MINI    ssh alias of the Mini (default: mini)
#     ONECLI_VM      Lima VM that runs OneCLI (default: mini-services)
#     ONECLI_BRIDGE  address OneCLI publishes its ports on in the VM
#                    (default: 172.17.0.1, the compose's ONECLI_BIND_HOST)
#     ONECLI_PORTS   the ports to act on: "10254", "10256" or both (default);
#                    a failed open passes the Mini only the ports it forwarded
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

log() {
  echo "onecli-web: $*" >&2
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

# Whether something listens on 127.0.0.1:port; HOLDER gets lsof's rows. lsof's no-match is exit 1 with
# nothing on stderr; any other result stops the script. Call it in the script's own shell.
HOLDER=""
listener() {
  local out err rc=0
  err=$(mktemp)
  out=$("$LSOF" -nP -iTCP:"$1" -sTCP:LISTEN 2> "$err") || rc=$?
  if [[ "$rc" -eq 0 ]]; then
    rm "$err"
    HOLDER=$(awk 'NR > 1' <<< "$out")
    return 0
  fi
  if [[ "$rc" -eq 1 && ! -s "$err" ]]; then
    rm "$err"
    return 1
  fi
  out=$(cat "$err")
  rm "$err"
  die "lsof failed on port $1 (exit $rc): $out"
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

mini_rollback() {
  local port
  for port in $1; do
    lima_forward cancel "$port"
    log "undid the Mini's 127.0.0.1:$port forward"
  done
}

CREATED=""
mini_open() {
  local port
  log "checking the $VM VM"
  "$LIMACTL" shell --start=false "$VM" -- true < /dev/null
  preflight "on the Mini"
  for port in $FREE; do
    if ! lima_forward forward "$port"; then
      mini_rollback "$CREATED"
      die "couldn't forward 127.0.0.1:$port on the Mini to $BRIDGE:$port in $VM"
    fi
    CREATED="${CREATED:+$CREATED }$port"
    log "forwarded 127.0.0.1:$port on the Mini to $BRIDGE:$port in $VM"
  done
  if ! verify; then
    mini_rollback "$CREATED"
    die "OneCLI doesn't answer through the Mini's forwards (web: /, API: /auth/get-session)"
  fi
}

REMOVED=""
LEFT=""
mini_close() {
  local port check master="" pid
  # The Lima master's pid tells its forwards from other listeners. Without a master, none are ours.
  if check=$("$SSH" -F "$LIMA_CONFIG" -O check "lima-$VM" 2>&1 < /dev/null); then
    master=$(sed -n 's/.*(pid=\([0-9]*\)).*/\1/p' <<< "$check")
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
  local said
  [[ -e "$SOCKET" ]] || return 1
  if said=$("$SSH" -S "$SOCKET" -O check "$MINI" 2>&1); then
    return 0
  fi
  rm "$SOCKET"
  log "removed this script's stale control socket $SOCKET: $said"
  return 1
}

local_open() {
  local port remote created forwards=""
  preflight "here"
  [[ -n "$FREE" ]] || return 0
  if tunnel_up; then
    die "this script's tunnel ($SOCKET) is up, yet 127.0.0.1:$FREE here doesn't reach OneCLI: close, then open"
  fi
  if ! remote=$(on_mini open "$PORTS"); then
    die "opening OneCLI's ports on $MINI failed (its diagnostic is above); nothing was forwarded here"
  fi
  created=$(python3 -c 'import json, sys; print(" ".join(map(str, json.load(sys.stdin)["created"])))' <<< "$remote")
  for port in $FREE; do
    forwards="$forwards -L 127.0.0.1:$port:127.0.0.1:$port"
  done
  mkdir -p "$(dirname "$SOCKET")"
  # After -f forks, OpenSSH (8.4 on) puts the master's stdin, stdout and stderr on /dev/null: a caller
  # reading this script through a pipe isn't held open by the tunnel. ExitOnForwardFailure reports first.
  # shellcheck disable=SC2086 # forwards holds whole "-L spec" words
  if ! "$SSH" -f -N -M -S "$SOCKET" -o ControlPersist=no -o ExitOnForwardFailure=yes -o ServerAliveInterval=30 \
    $forwards "$MINI"; then
    if [[ -n "$created" ]]; then
      on_mini close "$created" >&2
    fi
    die "couldn't forward$forwards through $MINI; undid the Mini forwards this run made"
  fi
  CREATED="$FREE"
  log "forwarded$forwards through $MINI (control socket $SOCKET)"
  if ! verify; then
    "$SSH" -S "$SOCKET" -O exit "$MINI"
    if [[ -n "$created" ]]; then
      on_mini close "$created" >&2
    fi
    die "OneCLI doesn't answer through the tunnel (web: /, API: /auth/get-session); undid this run's forwards"
  fi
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

if [[ "$ACTION" == close ]]; then
  "${where}_close"
  printf '{"removed": %s, "left": %s, "where": "%s"}\n' "$(json_list "$REMOVED")" "$(json_list "$LEFT")" "$where"
  exit 0
fi

"${where}_open"
verify || die "127.0.0.1 doesn't reach OneCLI on every port of $PORTS (web: /, API: /auth/get-session)"
log "the web and its login API both answer"
printf '{"url": "http://localhost:%d/", "where": "%s", "ports": %s, "created": %s}\n' \
  "$WEB" "$where" "$(json_list "$PORTS")" "$(json_list "$CREATED")"
