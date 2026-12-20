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
#          then forwards the same two ports from the Mini to its own localhost.
#   open:  forwards each port that doesn't answer yet, refuses a port something
#          else holds, then checks that the web answers and that the login's
#          session endpoint answers. Idempotent.
#   close: removes the forwards it made, here and on the Mini. A port held by a
#          process that isn't ssh is reported, never killed.
#   Environment overrides:
#     ONECLI_MINI    ssh alias of the Mini (default: mini)
#     ONECLI_VM      Lima VM that runs OneCLI (default: mini-services)
#     ONECLI_BRIDGE  address OneCLI publishes its ports on in the VM
#                    (default: 172.17.0.1, the compose's ONECLI_BIND_HOST)
#     SSH CURL LSOF LIMACTL  binaries; tests replace them with stubs
#   Output: progress on stderr. stdout is one JSON object:
#     open:  {"url": "http://localhost:10254/", "where": "mini"|"local", "ports": [10254, 10256]}
#     close: {"closed": [10254, 10256], "where": "mini"|"local"}
#   Exit:  0 on success; 1 with a diagnostic on stderr otherwise; 2 on usage.

set -euo pipefail

MINI="${ONECLI_MINI:-mini}"
VM="${ONECLI_VM:-mini-services}"
BRIDGE="${ONECLI_BRIDGE:-172.17.0.1}"
SSH="${SSH:-ssh}"
CURL="${CURL:-curl}"
LSOF="${LSOF:-lsof}"
LIMACTL="${LIMACTL:-limactl}"
# The ports the web's build names (ONECLI_EXTERNAL_URL and API_URL): others won't do.
WEB=10254
API=10256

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

LIMA_CONFIG="$HOME/.lima/$VM/ssh.config"

# The HTTP status of a local URL, or 000 when nothing answers. Any other curl failure stops the script.
status() {
  local code rc=0
  code=$("$CURL" -s -o /dev/null -m 5 -w '%{http_code}' "$1") || rc=$?
  case "$rc" in
    0) printf '%s' "$code" ;;
    7 | 28 | 52 | 56) printf '000' ;; # refused, timed out, empty reply, reset: nothing listens there
    *) die "curl failed on $1 (exit $rc)" ;;
  esac
}

answers() {
  case "$1" in
    "$WEB") [[ "$(status "http://127.0.0.1:$WEB/")" == 200 ]] ;;
    "$API") [[ "$(status "http://127.0.0.1:$API/auth/get-session")" == 200 ]] ;;
  esac
}

listener() {
  "$LSOF" -nP -iTCP:"$1" -sTCP:LISTEN
}

# On the Mini: forwards through the VM's Lima ssh master, which outlives this script.
# Run from another machine, this script arrives on stdin: the commands that could read it get /dev/null.
mini_open() {
  log "checking the $VM VM"
  "$LIMACTL" shell --start=false "$VM" -- true < /dev/null
  local port held
  for port in "$WEB" "$API"; do
    if answers "$port"; then
      log "127.0.0.1:$port already reaches OneCLI on the Mini"
      continue
    fi
    if held=$(listener "$port"); then
      die "127.0.0.1:$port on the Mini is held by something that isn't OneCLI:
$held"
    fi
    "$SSH" -F "$LIMA_CONFIG" -O forward -L "127.0.0.1:$port:$BRIDGE:$port" "lima-$VM" < /dev/null
    log "forwarded 127.0.0.1:$port on the Mini to $BRIDGE:$port in $VM"
  done
}

mini_close() {
  local port held
  for port in "$WEB" "$API"; do
    if ! listener "$port" > /dev/null; then
      log "127.0.0.1:$port isn't forwarded on the Mini"
      continue
    fi
    "$SSH" -F "$LIMA_CONFIG" -O cancel -L "127.0.0.1:$port:$BRIDGE:$port" "lima-$VM" < /dev/null
    if held=$(listener "$port"); then
      die "127.0.0.1:$port on the Mini is still held, not by this forward:
$held"
    fi
    log "removed the Mini's 127.0.0.1:$port forward"
  done
}

# Anywhere else: the same script runs on the Mini, then ssh forwards the ports here.
on_mini() {
  # Its stdout too goes to stderr: only this machine's URL belongs on stdout.
  "$SSH" "$MINI" "ONECLI_VM=$VM ONECLI_BRIDGE=$BRIDGE bash -s -- $1" < "${BASH_SOURCE[0]}" >&2
}

local_open() {
  on_mini open
  local port held forwards=()
  for port in "$WEB" "$API"; do
    if answers "$port"; then
      log "127.0.0.1:$port already reaches OneCLI here"
      continue
    fi
    if held=$(listener "$port"); then
      die "127.0.0.1:$port here is held by something that isn't OneCLI:
$held"
    fi
    forwards+=(-L "127.0.0.1:$port:127.0.0.1:$port")
  done
  if [[ ${#forwards[@]} -gt 0 ]]; then
    # After -f forks, OpenSSH (8.4 on) puts the child's stdin, stdout and stderr on /dev/null: a caller reading
    # this script through a pipe isn't held open by the forward. ExitOnForwardFailure reports before the fork.
    "$SSH" -f -N -o ExitOnForwardFailure=yes -o ServerAliveInterval=30 "${forwards[@]}" "$MINI"
    log "forwarded ${forwards[*]} through $MINI"
  fi
}

local_close() {
  local port found name pid pids=()
  for port in "$WEB" "$API"; do
    if ! found=$(listener "$port"); then
      log "127.0.0.1:$port isn't forwarded here"
      continue
    fi
    # lsof's COMMAND and PID columns, below its header.
    while read -r name pid; do
      [[ "$name" == ssh ]] || die "127.0.0.1:$port here is held by $name (pid $pid), not an ssh forward: left alone"
      pids+=("$pid")
    done < <(awk 'NR > 1 { print $1, $2 }' <<< "$found")
  done
  # One ssh usually holds both ports: stop each process once.
  for pid in $(printf '%s\n' "${pids[@]+"${pids[@]}"}" | sort -u); do
    kill "$pid"
    log "stopped the ssh forward here (pid $pid)"
  done
  on_mini close
}

if [[ -f "$LIMA_CONFIG" ]]; then
  where=mini
else
  where=local
fi

if [[ "$ACTION" == close ]]; then
  "${where}_close"
  printf '{"closed": [%d, %d], "where": "%s"}\n' "$WEB" "$API" "$where"
  exit 0
fi

"${where}_open"
for port in "$WEB" "$API"; do
  answers "$port" || die "127.0.0.1:$port doesn't reach OneCLI after forwarding (web: /, API: /auth/get-session)"
done
log "the web and its login API both answer"
printf '{"url": "http://localhost:%d/", "where": "%s", "ports": [%d, %d]}\n' "$WEB" "$where" "$WEB" "$API"
