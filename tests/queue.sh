#!/bin/bash
# Exercise the Bash queue with a temporary HOME and a silent stand-in for afplay.
set -eu
cd "$(dirname "$0")/.."
test_home=$(mktemp -d)
[[ -n "$test_home" && -d "$test_home" ]]
export HOME="$test_home"
export CODEX_VOICE_TRACE=1
base="$HOME/.codex/voice-reminder"
run="$base/run"
mkdir -p "$run"
trap 'rm -f "$run"/{speaker,chat.*,turn.*,worker.*} "$base"/{trace-*.log,remind.sh,arcade.txt,player} "$HOME"/events; rmdir "$run" "$base" "$HOME/.codex" "$HOME"' EXIT
tr -d '\r' < README.md | awk '/^## remind.sh/{p=1; next} /^```bash/{next} /^```$/{if(p)exit} p' |
  sed -e 's/^next=60$/next=0/' -e 's@then render "$tail";@then echo silent > "$tmp/out.wav";@' \
  -e 's@/usr/bin/afplay@/bin/bash "$dir/../player"@g' > "$base/remind.sh"
bash -n "$base/remind.sh"
grep -q 'next=0' "$base/remind.sh"
grep -q 'silent >' "$base/remind.sh"
printf '1\n2\n3\n4\n5\n' > "$base/arcade.txt"
cat > "$base/player" <<'PLAYER'
echo "start $CODEX_THREAD_ID" >> "$HOME/events"
sleep 0.6
echo "finish $CODEX_THREAD_ID" >> "$HOME/events"
PLAYER
# Block everyone initially to force a collision.
echo $$ > "$run/speaker"
echo 99999999 > "$run/turn.0000000000.1"
for name in A B C Cancel; do
  CODEX_THREAD_ID="$name" /bin/bash "$base/remind.sh" Worker Test Ready Check OK test &
done
for ((i=0;i<100;i++)); do
  if [[ $(grep -h ' queued$' "$base"/trace-*.log 2>/dev/null | wc -l) -eq 4 ]]; then break; fi
  sleep 0.1
done
(( i < 100 ))
CODEX_THREAD_ID=Cancel /bin/bash "$base/remind.sh" Stop
unlink "$run/speaker"
for ((i=0;i<120;i++)); do
  if [[ $(grep -h ' completed$' "$base"/trace-*.log 2>/dev/null | wc -l) -eq 3 ]]; then break; fi
  sleep 0.1
done
for name in A B C; do CODEX_THREAD_ID="$name" /bin/bash "$base/remind.sh" Stop; done
wait
cat "$HOME/events"
awk '$1=="start" {if(busy || seen[$2]++) bad=1; busy=$2}
     $1=="finish" {if(busy!=$2) bad=1; busy=""}
     END {exit (NR!=6 || bad || busy || !seen["A"] || !seen["B"] || !seen["C"])}' "$HOME/events"
[[ ! -e "$run/speaker" && -z "$(ls -A "$run")" ]]
echo 'PASS: three plays, no overlap, cancelled worker skipped, stale ticket cleared'
