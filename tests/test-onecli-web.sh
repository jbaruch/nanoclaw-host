#!/usr/bin/env bash
# Tests for skills/onecli-web/scripts/onecli-web.sh
#
# Run: bash tests/test-onecli-web.sh
#
# The script's SSH, CURL, LSOF and LIMACTL overrides point at stubs that keep
# the ports' state in files: forward-<port> is a forward this script made,
# held-<port> a listener that isn't OneCLI. A fake HOME with the VM's Lima ssh
# config makes a run the Mini's; without it, a run is another machine's. No
# Mini, VM or network needed. Tests assert outcomes: exit code, stdout, the
# diagnostic, and which forwards exist afterwards.

set -euo pipefail

SCRIPT="$(cd "$(dirname "$0")" && pwd)/../skills/onecli-web/scripts/onecli-web.sh"
WORK=$(mktemp -d)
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

STATE="$WORK/state"
BIN="$WORK/bin"
mkdir -p "$BIN"

cat > "$BIN/curl" <<'EOF'
#!/usr/bin/env bash
url="${*: -1}"
port="${url#http://127.0.0.1:}"
port="${port%%/*}"
if [[ -e "$STATE/forward-$port" ]]; then printf 200; exit 0; fi
printf 000
exit 7
EOF

cat > "$BIN/lsof" <<'EOF'
#!/usr/bin/env bash
port="$(printf '%s\n' "$@" | sed -n 's/^-iTCP://p')"
if [[ -e "$STATE/forward-$port" ]]; then
  printf 'COMMAND PID USER\nssh 4242 owner\n'
  exit 0
fi
if [[ -e "$STATE/held-$port" ]]; then
  printf 'COMMAND PID USER\npython3 4343 owner\n'
  exit 0
fi
exit 1
EOF

cat > "$BIN/ssh" <<'EOF'
#!/usr/bin/env bash
echo "$*" >> "$STATE/ssh.log"
args=("$@")
mode=""
for ((i = 0; i < ${#args[@]}; i++)); do
  case "${args[i]}" in
    -O) mode="${args[i + 1]}" ;;
    -f) mode="background" ;;
    -L)
      port="${args[i + 1]#127.0.0.1:}"
      port="${port%%:*}"
      case "$mode" in
        forward | background) touch "$STATE/forward-$port" ;;
        cancel) rm -f "$STATE/forward-$port" ;;
      esac
      ;;
  esac
done
# The remote run: the script arrives on stdin.
if [[ "${*: -1}" == *"bash -s -- "* ]]; then cat > "$STATE/remote-script"; fi
exit 0
EOF

cat > "$BIN/limactl" <<'EOF'
#!/usr/bin/env bash
echo "$*" >> "$STATE/limactl.log"
EOF
chmod +x "$BIN"/*

reset() {
  rm -rf "${STATE:?}" "${WORK:?}/home"
  mkdir -p "$STATE" "$WORK/home"
}

as_mini() {
  mkdir -p "$WORK/home/.lima/mini-services"
  touch "$WORK/home/.lima/mini-services/ssh.config"
}

run() {
  RC=0
  OUT=$(HOME="$WORK/home" STATE="$STATE" SSH="$BIN/ssh" CURL="$BIN/curl" LSOF="$BIN/lsof" \
    LIMACTL="$BIN/limactl" "$SCRIPT" "$@" 2> "$WORK/stderr") || RC=$?
  ERR=$(cat "$WORK/stderr")
}

forwards() {
  find "$STATE" -name 'forward-*' -exec basename {} \; | sort | tr '\n' ' '
}

echo "usage"
reset
run
check "no action exits 2" "$RC" 2
run start
check "an unknown action exits 2" "$RC" 2

echo "open on the Mini forwards both ports from the VM"
reset
as_mini
run open
check "exit" "$RC" 0
check "stdout names the owner's URL" "$OUT" '{"url": "http://localhost:10254/", "where": "mini", "ports": [10254, 10256]}'
check "both forwards exist" "$(forwards)" "forward-10254 forward-10256 "
contains "it forwards to the VM's bridge" "$(cat "$STATE/ssh.log")" "-O forward -L 127.0.0.1:10256:172.17.0.1:10256 lima-mini-services"
contains "it checks the VM first" "$(cat "$STATE/limactl.log")" "shell --start=false mini-services -- true"

echo "open on the Mini again changes nothing"
: > "$STATE/ssh.log"
run open
check "exit" "$RC" 0
check "no new forward" "$(cat "$STATE/ssh.log")" ""

echo "open on the Mini refuses a port something else holds"
reset
as_mini
touch "$STATE/held-10256"
run open
check "exit" "$RC" 1
contains "the diagnostic names the port" "$ERR" "127.0.0.1:10256 on the Mini is held by something that isn't OneCLI"
contains "and the holder" "$ERR" "python3 4343"
check "only the free port was forwarded" "$(forwards)" "forward-10254 "

echo "open elsewhere runs itself on the Mini, then forwards both ports here"
reset
run open
check "exit" "$RC" 0
check "stdout is this machine's answer alone" "$OUT" '{"url": "http://localhost:10254/", "where": "local", "ports": [10254, 10256]}'
contains "the Mini run gets the settings" "$(head -1 "$STATE/ssh.log")" "mini ONECLI_VM=mini-services ONECLI_BRIDGE=172.17.0.1 bash -s -- open"
check "the Mini run gets this script" "$(cmp -s "$STATE/remote-script" "$SCRIPT" && echo same)" "same"
contains "one ssh forwards both ports" "$(tail -1 "$STATE/ssh.log")" "-L 127.0.0.1:10254:127.0.0.1:10254 -L 127.0.0.1:10256:127.0.0.1:10256 mini"

echo "a curl failure that isn't 'nothing listens' stops the script"
reset
as_mini
cat > "$BIN/curl-broken" <<'STUB'
#!/usr/bin/env bash
exit 2
STUB
chmod +x "$BIN/curl-broken"
RC=0
OUT=$(HOME="$WORK/home" STATE="$STATE" SSH="$BIN/ssh" CURL="$BIN/curl-broken" LSOF="$BIN/lsof" \
  LIMACTL="$BIN/limactl" "$SCRIPT" open 2> "$WORK/stderr") || RC=$?
check "exit" "$RC" 1
contains "the diagnostic names curl's exit" "$(cat "$WORK/stderr")" "curl failed on http://127.0.0.1:10254/ (exit 2)"

echo "settings that could reach a shell are refused"
reset
ONECLI_VM='x;rm -rf ~' run open
check "a bad VM name exits 1" "$RC" 1
contains "and says why" "$ERR" "ONECLI_VM must be a Lima instance name"
if [[ -e "$STATE/ssh.log" ]]; then ran=$(cat "$STATE/ssh.log"); else ran=""; fi
check "nothing ran" "$ran" ""

echo "close on the Mini removes the forwards"
reset
as_mini
touch "$STATE/forward-10254" "$STATE/forward-10256"
run close
check "exit" "$RC" 0
check "no forward left" "$(forwards)" ""
check "stdout says what closed" "$OUT" '{"closed": [10254, 10256], "where": "mini"}'
contains "it cancels on the Lima master" "$(cat "$STATE/ssh.log")" "-O cancel -L 127.0.0.1:10254:172.17.0.1:10254 lima-mini-services"

echo "close elsewhere leaves a listener that isn't ssh alone"
reset
touch "$STATE/held-10254"
run close
check "exit" "$RC" 1
contains "the diagnostic names the holder" "$ERR" "held by"
contains "and says it was left alone" "$ERR" "left alone"

echo
echo "$PASS passed, $FAIL failed"
[[ "$FAIL" -eq 0 ]]
