#!/usr/bin/env bash
# Tests for skills/onecli-web/scripts/onecli-web.sh
#
# Run: bash tests/test-onecli-web.sh
#
# The script's SSH, CURL, LSOF and LIMACTL overrides point at stubs that keep
# the ports' state in files: forward-<port> holds the pid of the ssh that
# forwards it (4242 the Mini's Lima master, 5151 this script's own master
# elsewhere), held-<port> the "command pid" of a listener that isn't one of
# them. A fake HOME with the VM's Lima ssh config makes a run the Mini's;
# without it, a run is another machine's. No Mini, VM or network needed. Tests
# assert outcomes: exit code, stdout, the diagnostic, and which forwards exist
# afterwards.

set -euo pipefail

SCRIPT="$(cd "$(dirname "$0")" && pwd)/../skills/onecli-web/scripts/onecli-web.sh"
WORK=$(mktemp -d "${TMPDIR:-/tmp}/onecli-web.XXXXXXXX")
trap 'rm -rf "$WORK"' EXIT

PASS=0
FAIL=0

check() {
  if [[ "$2" == "$3" ]]; then
    echo "  PASS: $1"
    PASS=$((PASS + 1))
  else
    echo "  FAIL: $1: expected [$3], got [$2]"
    FAIL=$((FAIL + 1))
  fi
}

contains() {
  if [[ "$2" == *"$3"* ]]; then
    echo "  PASS: $1"
    PASS=$((PASS + 1))
  else
    echo "  FAIL: $1: [$3] not in [$2]"
    FAIL=$((FAIL + 1))
  fi
}

lacks() {
  if [[ "$2" != *"$3"* ]]; then
    echo "  PASS: $1"
    PASS=$((PASS + 1))
  else
    echo "  FAIL: $1: [$3] in [$2]"
    FAIL=$((FAIL + 1))
  fi
}

STATE="$WORK/state"
BIN="$WORK/bin"
mkdir -p "$BIN"

cat > "$BIN/curl" <<'EOF'
#!/usr/bin/env bash
if [[ -n "${CURL_BROKEN:-}" ]]; then exit 2; fi
if [[ -n "${CURL_DOWN:-}" ]]; then printf 000; exit 7; fi
url="${*: -1}"
port="${url#http://127.0.0.1:}"
port="${port%%/*}"
if [[ -e "$STATE/forward-$port" ]]; then printf 200; exit 0; fi
printf 000
exit 7
EOF

cat > "$BIN/lsof" <<'EOF'
#!/usr/bin/env bash
if [[ -n "${LSOF_WARN:-}" ]]; then
  printf '%s\n' "lsof: WARNING: can't stat() smbfs file system /Volumes/.timemachine/nas/time-machine" \
    "      Output information may be incomplete." '      assuming "dev=36000719" from mount table' >&2
fi
if [[ -n "${LSOF_BROKEN:-}" ]]; then echo "lsof: can't read kernel memory" >&2; exit 1; fi
for arg in "$@"; do
  case "$arg" in -iTCP:*) port=${arg#-iTCP:} ;; esac
done
if [[ -e "$STATE/forward-$port" ]]; then
  printf 'COMMAND PID USER\nssh %s owner\n' "$(cat "$STATE/forward-$port")"
  exit 0
fi
if [[ -e "$STATE/held-$port" ]]; then
  printf 'COMMAND PID USER\n%s owner\n' "$(cat "$STATE/held-$port")"
  exit 0
fi
exit 1
EOF

cat > "$BIN/ssh" <<'EOF'
#!/usr/bin/env bash
echo "$*" >> "$STATE/ssh.log"
args=("$@")
op="" sock="" master=0 lima=0 ports=""
for ((i = 0; i < ${#args[@]}; i++)); do
  case "${args[i]}" in
    -O) op="${args[i + 1]}" ;;
    -S) sock="${args[i + 1]}" ;;
    -M) master=1 ;;
    -F) lima=1 ;;
    -L)
      spec="${args[i + 1]#127.0.0.1:}"
      ports="$ports ${spec%%:*}"
      ;;
  esac
done
last="${args[${#args[@]} - 1]}"
if [[ "$op" == check && -n "${SSH_CHECK_BROKEN:-}" ]]; then
  echo "ssh: Could not resolve hostname: nodename nor servname provided" >&2
  exit 255
fi
if [[ "$last" == *"bash -s -- "* ]]; then # the remote run: the script arrives on stdin
  cat > "$STATE/remote-script"
  if [[ "$last" == *"-- open" ]]; then
    if [[ -n "${REMOTE_FAIL:-}" ]]; then
      echo "onecli-web: COULDN'T undo the Mini's 127.0.0.1:10254 forward (ssh -O cancel exit 255): it is still open" >&2
      exit 1
    fi
    if [[ -n "${REMOTE_ANSWER+set}" ]]; then printf '%s\n' "$REMOTE_ANSWER"; exit 0; fi
    echo "{\"url\": \"http://localhost:10254/\", \"where\": \"mini\", \"ports\": [10254, 10256], \"created\": [${REMOTE_CREATED-10254, 10256}]}"
  else
    if [[ -n "${REMOTE_CLOSE_FAIL:-}" ]]; then echo "onecli-web: close failed" >&2; exit "$REMOTE_CLOSE_FAIL"; fi
    echo '{"removed": [], "left": [], "where": "mini"}'
  fi
  exit 0
fi
if [[ "$lima" -eq 1 ]]; then
  case "$op" in
    check)
      if [[ -e "$STATE/lima-master" ]]; then echo "Master running (pid=4242)" >&2; exit 0; fi
      echo "Control socket connect(...): No such file or directory" >&2
      exit 255
      ;;
    forward)
      for p in $ports; do
        if [[ "$p" == "${LIMA_FORWARD_FAIL:-}" ]]; then echo "mux_client_forward: forwarding request failed" >&2; exit 255; fi
        echo 4242 > "$STATE/forward-$p"
      done
      exit 0
      ;;
    cancel)
      for p in $ports; do
        if [[ "$p" == "${LIMA_CANCEL_FAIL:-}" ]]; then echo "mux_client_forward: cancel failed" >&2; exit 255; fi
        rm -f "$STATE/forward-$p"
      done
      exit 0
      ;;
  esac
fi
if [[ -n "$sock" ]]; then
  if [[ "$master" -eq 1 ]]; then
    if [[ -n "${MASTER_FAIL:-}" ]]; then echo "bind [127.0.0.1]:10254: Address already in use" >&2; exit 255; fi
    printf '%s\n' $ports > "$sock"
    for p in $ports; do echo 5151 > "$STATE/forward-$p"; done
    exit 0
  fi
  case "$op" in
    check)
      if [[ -e "$sock" && -z "${MASTER_DEAD:-}" ]]; then echo "Master running (pid=5151)" >&2; exit 0; fi
      echo "Control socket connect(...): Connection refused" >&2
      exit 255
      ;;
    exit)
      if [[ -n "${SSH_EXIT_FAIL:-}" ]]; then echo "Control socket connect(...): Permission denied" >&2; exit 255; fi
      while read -r p; do rm -f "$STATE/forward-$p"; done < "$sock"
      rm -f "$sock"
      echo "Exit request sent." >&2
      exit 0
      ;;
  esac
fi
echo "unexpected ssh call: $*" >&2
exit 99
EOF

cat > "$BIN/limactl" <<'EOF'
#!/usr/bin/env bash
echo "$*" >> "$STATE/limactl.log"
touch "$STATE/lima-master"
EOF
# Fake listeners change only when the SSH stub changes their files. Advance polling
# immediately when close waits for a listener owned by another process.
printf '#!/bin/sh\nexit 0\n' > "$BIN/sleep"
chmod +x "$BIN"/*

SOCK="$WORK/home/.ssh/onecli-web.sock"

reset() {
  rm -rf "${STATE:?}" "${WORK:?}/home"
  mkdir -p "$STATE" "$WORK/home"
  : > "$STATE/ssh.log"
}

as_mini() {
  mkdir -p "$WORK/home/.lima/mini-services"
  touch "$WORK/home/.lima/mini-services/ssh.config"
}

# run [VAR=value...] -- ACTION: the script with the stubs, plus any extra environment.
run() {
  local extra=()
  while [[ "$1" != -- ]]; do
    extra+=("$1")
    shift
  done
  shift
  RC=0
  OUT=$(env ${extra[@]+"${extra[@]}"} PATH="$BIN:$PATH" HOME="$WORK/home" STATE="$STATE" SSH="$BIN/ssh" CURL="$BIN/curl" \
    LSOF="$BIN/lsof" LIMACTL="$BIN/limactl" "$SCRIPT" "$@" 2> "$WORK/stderr") || RC=$?
  ERR=$(cat "$WORK/stderr")
}

forwards() {
  local path
  for path in "$STATE"/forward-*; do
    if [[ -f "$path" ]]; then printf '%s ' "${path##*/}"; fi
  done
}

echo "usage"
reset
run --
check "no action exits 2" "$RC" 2
run -- start
check "an unknown action exits 2" "$RC" 2

echo "open on the Mini forwards both ports from the VM"
reset
as_mini
run -- open
check "exit" "$RC" 0
check "stdout" "$OUT" '{"url": "http://localhost:10254/", "where": "mini", "ports": [10254, 10256], "created": [10254, 10256]}'
check "both forwards exist" "$(forwards)" "forward-10254 forward-10256 "
contains "it forwards to the VM's bridge" "$(cat "$STATE/ssh.log")" "-O forward -L 127.0.0.1:10256:172.17.0.1:10256 lima-mini-services"
contains "it checks the VM first" "$(cat "$STATE/limactl.log")" "shell --start=false mini-services -- true"

echo "open on the Mini again changes nothing"
: > "$STATE/ssh.log"
run -- open
check "exit" "$RC" 0
check "nothing created" "$OUT" '{"url": "http://localhost:10254/", "where": "mini", "ports": [10254, 10256], "created": []}'
check "no ssh call" "$(cat "$STATE/ssh.log")" ""

echo "open on the Mini changes nothing when one port is held by something else"
reset
as_mini
echo "python3 4343" > "$STATE/held-10256"
run -- open
check "exit" "$RC" 1
contains "the diagnostic names the port" "$ERR" "127.0.0.1:10256 on the Mini is held by something that isn't OneCLI"
contains "and the holder" "$ERR" "python3 4343"
check "no forward was made" "$(forwards)" ""

echo "a curl failure that isn't 'nothing listens' stops open before any forward"
reset
as_mini
run CURL_BROKEN=1 -- open
check "exit" "$RC" 1
contains "the diagnostic names curl's exit" "$ERR" "curl failed on http://127.0.0.1:10254/ (exit 2)"
check "no forward was made" "$(forwards)" ""

echo "an lsof failure is not a free port"
reset
as_mini
run LSOF_BROKEN=1 -- open
check "open exits 1" "$RC" 1
contains "with lsof's own message" "$ERR" "lsof failed on port 10254 (exit 1): lsof: can't read kernel memory"
check "no forward was made" "$(forwards)" ""
echo 4242 > "$STATE/forward-10254"
touch "$STATE/lima-master"
run LSOF_BROKEN=1 -- close
check "close exits 1" "$RC" 1
check "and claims nothing on stdout" "$OUT" ""
check "the forward is still there" "$(forwards)" "forward-10254 "

echo "lsof's warnings about a file system it can't stat are shown once and don't stop the run"
reset
as_mini
run LSOF_WARN=1 -- open
check "open exits 0" "$RC" 0
check "and forwards both ports" "$OUT" '{"url": "http://localhost:10254/", "where": "mini", "ports": [10254, 10256], "created": [10254, 10256]}'
contains "the warning is shown" "$ERR" "lsof warns about something other than TCP ports, so its answers still count:
lsof: WARNING: can't stat() smbfs file system /Volumes/.timemachine/nas/time-machine"
check "once" "$(grep -c 'lsof warns about' <<< "$ERR")" 1
run LSOF_WARN=1 -- close
check "close exits 0" "$RC" 0
check "and removes both forwards" "$OUT" '{"removed": [10254, 10256], "left": [], "where": "mini"}'
check "nothing is left" "$(forwards)" ""

echo "a warning next to an lsof failure is still a failure"
reset
as_mini
run LSOF_WARN=1 LSOF_BROKEN=1 -- open
check "open exits 1" "$RC" 1
contains "with all of lsof's words" "$ERR" "lsof failed on port 10254 (exit 1): lsof: WARNING: can't stat()"
contains "the error included" "$ERR" "lsof: can't read kernel memory"
check "no forward was made" "$(forwards)" ""

echo "close on the Mini removes the Lima master's forwards and leaves another listener alone"
reset
as_mini
touch "$STATE/lima-master"
echo 4242 > "$STATE/forward-10254"
echo "ssh 7777" > "$STATE/held-10256"
run -- close
check "exit" "$RC" 0
check "stdout" "$OUT" '{"removed": [10254], "left": [10256], "where": "mini"}'
check "the forward is gone" "$(forwards)" ""
check "the other listener survives" "$(cat "$STATE/held-10256")" "ssh 7777"
lacks "nothing cancels the other listener's port" "$(cat "$STATE/ssh.log")" "-O cancel -L 127.0.0.1:10256"

echo "open elsewhere runs itself on the Mini, then forwards both ports through its own ssh master"
reset
run -- open
check "exit" "$RC" 0
check "stdout is this machine's answer alone" "$OUT" '{"url": "http://localhost:10254/", "where": "local", "ports": [10254, 10256], "created": [10254, 10256]}'
contains "the Mini run gets PATH and the settings" "$(head -1 "$STATE/ssh.log")" "mini PATH=/opt/homebrew/bin:/usr/local/bin:\$PATH ONECLI_VM=mini-services ONECLI_BRIDGE=172.17.0.1 ONECLI_PORTS='10254 10256' bash -s -- open"
check "the Mini run gets this script" "$(cmp -s "$STATE/remote-script" "$SCRIPT" && echo same)" "same"
contains "one ssh master with this script's socket forwards both ports" "$(tail -1 "$STATE/ssh.log")" "-f -N -M -S $SOCK -o ControlPersist=no -o ExitOnForwardFailure=yes -o ServerAliveInterval=30 -L 127.0.0.1:10254:127.0.0.1:10254 -L 127.0.0.1:10256:127.0.0.1:10256 mini"

echo "open elsewhere stops before touching the Mini when a port here is held"
reset
echo "node 6060" > "$STATE/held-10256"
run -- open
check "exit" "$RC" 1
contains "the diagnostic names the port" "$ERR" "127.0.0.1:10256 here is held by something that isn't OneCLI"
check "no ssh call" "$(cat "$STATE/ssh.log")" ""

echo "open elsewhere undoes the Mini's new forwards when the local tunnel fails"
reset
run MASTER_FAIL=1 -- open
check "exit" "$RC" 1
contains "local tunnel diagnostic includes ssh exit" "$ERR" "through mini (ssh exit 255)"
contains "it closes on the Mini only what this run created" "$(tail -1 "$STATE/ssh.log")" "ONECLI_PORTS='10254 10256' bash -s -- close"
check "no forward here" "$(forwards)" ""

echo "open elsewhere leaves the Mini's earlier forwards when the local tunnel fails"
reset
run MASTER_FAIL=1 REMOTE_CREATED= -- open
check "exit" "$RC" 1
lacks "no close on the Mini" "$(cat "$STATE/ssh.log")" "bash -s -- close"

echo "close elsewhere stops this script's tunnel only"
reset
mkdir -p "$(dirname "$SOCK")"
echo 10254 > "$SOCK"
echo 5151 > "$STATE/forward-10254"
echo "ssh 7777" > "$STATE/held-10256"
run -- close
check "exit" "$RC" 0
check "stdout" "$OUT" '{"removed": [10254], "left": [10256], "where": "local"}'
contains "it exits the master behind its socket" "$(cat "$STATE/ssh.log")" "-S $SOCK -O exit mini"
check "another ssh listener survives" "$(cat "$STATE/held-10256")" "ssh 7777"
check "the socket is gone" "$([[ -e "$SOCK" ]] && echo present || echo gone)" "gone"
contains "and it closes on the Mini" "$(tail -1 "$STATE/ssh.log")" "bash -s -- close"

echo "close elsewhere removes a stale socket and kills nothing"
reset
mkdir -p "$(dirname "$SOCK")"
echo 10254 > "$SOCK"
run MASTER_DEAD=1 -- close
check "exit" "$RC" 0
contains "it says the socket was stale" "$ERR" "removed this script's stale control socket"
lacks "no exit request" "$(cat "$STATE/ssh.log")" "-O exit"

echo "open forwards both ports or none"
for ports in 10254 10256; do
  reset
  as_mini
  run "ONECLI_PORTS=$ports" -- open
  check "ONECLI_PORTS=$ports open exits 1" "$RC" 1
  contains "and says the login needs both" "$ERR" "since the login needs both"
  check "nothing ran" "$(cat "$STATE/ssh.log")" ""
  check "no forward was made" "$(forwards)" ""
done

echo "open on the Mini undoes its forwards when OneCLI doesn't answer through them"
reset
as_mini
run CURL_DOWN=1 -- open
check "exit" "$RC" 1
contains "it forwarded first" "$(cat "$STATE/ssh.log")" "-O forward -L 127.0.0.1:10256"
contains "then cancelled" "$(cat "$STATE/ssh.log")" "-O cancel -L 127.0.0.1:10256"
check "no forward is left" "$(forwards)" ""

echo "a failing ssh -O check is not a missing master"
reset
as_mini
touch "$STATE/lima-master"
echo 4242 > "$STATE/forward-10254"
run SSH_CHECK_BROKEN=1 -- close
check "close on the Mini exits 1" "$RC" 1
contains "with ssh's own words" "$ERR" "ssh.config failed (exit 255): ssh: Could not resolve hostname"
check "and claims nothing on stdout" "$OUT" ""
check "the forward is still there" "$(forwards)" "forward-10254 "
reset
mkdir -p "$(dirname "$SOCK")"
echo 10254 > "$SOCK"
echo 5151 > "$STATE/forward-10254"
run SSH_CHECK_BROKEN=1 -- close
check "close elsewhere exits 1" "$RC" 1
check "the socket is kept" "$([[ -e "$SOCK" ]] && echo present || echo gone)" "present"
check "the tunnel is still there" "$(forwards)" "forward-10254 "

echo "open elsewhere checks its own prerequisites before the Mini changes"
reset
touch "$WORK/home/not-a-dir"
run "ONECLI_SOCKET=$WORK/home/not-a-dir/onecli-web.sock" -- open
check "exit" "$RC" 1
check "no ssh call" "$(cat "$STATE/ssh.log")" ""

echo "open elsewhere undoes both sides when OneCLI doesn't answer through the tunnel"
reset
run CURL_DOWN=1 -- open
check "exit" "$RC" 1
contains "it exits its own master" "$(cat "$STATE/ssh.log")" "-S $SOCK -O exit mini"
contains "and closes what the Mini created" "$(tail -1 "$STATE/ssh.log")" "ONECLI_PORTS='10254 10256' bash -s -- close"
check "no forward here" "$(forwards)" ""

echo "open elsewhere refuses any Mini answer but its open line, and undoes every Mini port"
for answer in "Last login: today" \
  'noise "created": [999]' \
  '{"url": "http://localhost:10254/", "where": "mini", "ports": [10254, 10256], "created": [999]}' \
  '{"url": "http://localhost:10254/", "where": "mini", "ports": [10254, 10256], "created": [10254]} trailing'; do
  reset
  run "REMOTE_ANSWER=$answer" -- open
  check "[$answer] exits 1" "$RC" 1
  contains "it says so" "$ERR" "the Mini's open answered with something other than its open line"
  contains "and closes both ports on the Mini" "$(tail -1 "$STATE/ssh.log")" "ONECLI_PORTS='10254 10256' bash -s -- close"
  lacks "no tunnel here" "$(cat "$STATE/ssh.log")" " -M "
done

echo "open elsewhere takes the Mini's created list as given"
reset
run 'REMOTE_ANSWER={"url": "http://localhost:10254/", "where": "mini", "ports": [10254, 10256], "created": [10256]}' MASTER_FAIL=1 -- open
check "exit" "$RC" 1
contains "it closes only 10256 on the Mini" "$(tail -1 "$STATE/ssh.log")" "ONECLI_PORTS='10256' bash -s -- close"

echo "a failed rollback step doesn't skip the next"
reset
run CURL_DOWN=1 SSH_EXIT_FAIL=1 -- open
check "elsewhere: exit" "$RC" 1
contains "it names the tunnel it couldn't stop, with ssh's exit" "$ERR" "ssh -O exit exit 255): its ports here are still open"
contains "and ssh's own words" "$ERR" "Control socket connect(...): Permission denied"
contains "and still closes on the Mini" "$(tail -1 "$STATE/ssh.log")" "ONECLI_PORTS='10254 10256' bash -s -- close"
reset
as_mini
run CURL_DOWN=1 LIMA_CANCEL_FAIL=10254 -- open
check "on the Mini: exit" "$RC" 1
contains "it names the port it couldn't undo, with ssh's exit" "$ERR" "COULDN'T undo the Mini's 127.0.0.1:10254 forward (ssh -O cancel exit 255)"
contains "and ssh's own words" "$ERR" "mux_client_forward: cancel failed"
check "and still undoes the other" "$(forwards)" "forward-10254 "

echo "a failed Mini close during rollback keeps its exit"
reset
run CURL_DOWN=1 REMOTE_CLOSE_FAIL=3 -- open
check "exit" "$RC" 1
contains "it names the close's exit" "$ERR" "COULDN'T undo this run's forwards on the Mini (10254 10256; its close exit 3)"

echo "failed Mini forward names ssh exit"
reset
as_mini
run LIMA_FORWARD_FAIL=10256 -- open
check "on the Mini: exit" "$RC" 1
contains "on the Mini" "$ERR" "couldn't forward 127.0.0.1:10256 on the Mini to 172.17.0.1:10256 in mini-services (ssh -O forward exit 255)"
check "and the earlier forward is undone" "$(forwards)" ""
echo "a Mini open whose own rollback failed is not reported as undone"
reset
run REMOTE_FAIL=1 -- open
check "exit" "$RC" 1
contains "remote open diagnostic includes exit" "$ERR" "opening OneCLI's ports on mini failed (exit 1; its diagnostic is above). Run close"
check "no forward here" "$(forwards)" ""
contains "the Mini's rollback failure comes through" "$ERR" "COULDN'T undo the Mini's 127.0.0.1:10254 forward (ssh -O cancel exit 255): it is still open"
lacks "nothing claims the forwards were undone" "$ERR" "undid"
contains "it points at close" "$ERR" "Run close: it removes whatever of this script's is left"

echo "open rejects closed output descriptors before contacting the Mini"
launch=(env HOME="$WORK/home" STATE="$STATE" SSH="$BIN/ssh" CURL="$BIN/curl" LSOF="$BIN/lsof" LIMACTL="$BIN/limactl"
  /bin/bash)
# Close inside Bash so a launcher cannot reopen the streams.
for location in mini local; do
  for closed in stdout stderr both; do
    reset
    if [[ "$location" == mini ]]; then as_mini; fi
    RC=0
    case "$closed" in
      stdout) "${launch[@]}" -c 'source "$1" open >&-' bash "$SCRIPT" 2> "$WORK/message" || RC=$? ;;
      stderr) "${launch[@]}" -c 'source "$1" open 2>&-' bash "$SCRIPT" > "$WORK/message" || RC=$? ;;
      both) "${launch[@]}" -c 'source "$1" open >&- 2>&-' bash "$SCRIPT" || RC=$? ;;
    esac
    if [[ "$closed" == stdout ]]; then
      contains "$location: closed stdout recovery" "$(cat "$WORK/message")" "reconnect stdout and rerun open"
    elif [[ "$closed" == stderr ]]; then
      check "$location: closed stderr stdout bytes" "$(wc -c < "$WORK/message" | tr -d ' ')" 0
    fi
    check "$location: closed $closed exit" "$RC" 1
    check "$location: closed $closed leaves no forwards" "$(forwards)" ""
    check "$location: closed $closed makes no SSH calls" "$(cat "$STATE/ssh.log")" ""
  done
done
# Linux Bash can use a missing stderr for its script input at startup.
# Close it on the Bash that opens the script. Ubuntu 26.04 env reopens a
# closed fd 2 onto /dev/null before that Bash starts, so the guard would never see it.
reset
RC=0
"${launch[@]}" -c '/bin/bash "$1" open 2>&-' bash "$SCRIPT" > "$WORK/stdout" || RC=$?
check "closed stderr at launch: exit" "$RC" 1
check "closed stderr at launch: stdout bytes" "$(wc -c < "$WORK/stdout" | tr -d ' ')" 0
check "closed stderr at launch: no SSH calls" "$(cat "$STATE/ssh.log")" ""

echo "open whose URL can't be written undoes its forwards"
reset
as_mini
# A launcher can reopen a missing fd 1. Keep it open but read-only.
RC=0
env HOME="$WORK/home" STATE="$STATE" SSH="$BIN/ssh" CURL="$BIN/curl" LSOF="$BIN/lsof" LIMACTL="$BIN/limactl" \
  "$SCRIPT" open 1</dev/null 2> "$WORK/stderr" || RC=$?
check "on the Mini: exit" "$RC" 1
check "no forward is left" "$(forwards)" ""
reset
# Wait for the reader to exit so the URL write always hits a broken pipe.
mkfifo "$WORK/output"
: < "$WORK/output" &
reader=$!
{
  wait "$reader"
  RC=0
  env HOME="$WORK/home" STATE="$STATE" SSH="$BIN/ssh" CURL="$BIN/curl" LSOF="$BIN/lsof" LIMACTL="$BIN/limactl" \
    "$SCRIPT" open >&3 2> "$WORK/stderr" || RC=$?
  check "elsewhere: exit" "$RC" 1
  contains "the URL error explains how to retry" "$(cat "$WORK/stderr")" "keep the stdout reader connected and rerun open"
  contains "rollback reports the tunnel removal" "$(cat "$WORK/stderr")" "undid this run's tunnel"
  contains "it stops its tunnel" "$(cat "$STATE/ssh.log")" "-S $SOCK -O exit mini"
  contains "and closes on the Mini" "$(tail -1 "$STATE/ssh.log")" "ONECLI_PORTS='10254 10256' bash -s -- close"
  check "no forward here" "$(forwards)" ""

  echo "a shared broken pipe cannot interrupt rollback"
  for location in mini local; do
    reset
    if [[ "$location" == mini ]]; then as_mini; fi
    RC=0
    env HOME="$WORK/home" STATE="$STATE" SSH="$BIN/ssh" CURL="$BIN/curl" LSOF="$BIN/lsof" LIMACTL="$BIN/limactl" \
      "$SCRIPT" open >&3 2>&1 || RC=$?
    check "$location: exit with both streams broken" "$RC" 1
    for port in 10254 10256; do
      contains "$location: requested port $port" "$(cat "$STATE/ssh.log")" "-L 127.0.0.1:$port:"
    done
    check "$location: neither port remains forwarded" "$(forwards)" ""
    if [[ "$location" == local ]]; then
      contains "the Mini closes both ports" "$(tail -1 "$STATE/ssh.log")" "ONECLI_PORTS='10254 10256' bash -s -- close"
    fi
  done
  echo "a disconnected stderr fails open even when stdout works"
  reset
  RC=0
  env HOME="$WORK/home" STATE="$STATE" SSH="$BIN/ssh" CURL="$BIN/curl" LSOF="$BIN/lsof" LIMACTL="$BIN/limactl" \
    "$SCRIPT" open > "$WORK/stdout" 2>&3 || RC=$?
  check "diagnostic failure: exit" "$RC" 1
  check "no dashboard is advertised" "$(cat "$WORK/stdout")" ""
  check "the tunnel is gone" "$(forwards)" ""
  contains "the Mini closes both ports after stderr fails" "$(tail -1 "$STATE/ssh.log")" "ONECLI_PORTS='10254 10256' bash -s -- close"
} 3> "$WORK/output"

echo "settings that could reach a shell are refused"
reset
run "ONECLI_VM=x;rm -rf ~" -- open
check "a bad VM name exits 1" "$RC" 1
contains "and says why" "$ERR" "ONECLI_VM must be a Lima instance name"
check "nothing ran" "$(cat "$STATE/ssh.log")" ""

echo
echo "$PASS passed, $FAIL failed"
[[ "$FAIL" -eq 0 ]]
