#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p .godot
export XDG_DATA_HOME="$(mktemp -d "$PWD/.godot/crash.XXXXXXXX")"
godot --headless -s tests/interrupted.gd -- prepare > "$XDG_DATA_HOME/events" 2>&1 &
worker=$!
for _ in $(seq 1 200); do
    if grep -q QA_READY "$XDG_DATA_HOME/events"; then break; fi
    sleep 0.05
done
kill -KILL "$worker"
wait "$worker" 2>/dev/null || true
grep -q QA_READY "$XDG_DATA_HOME/events"
godot --headless -s tests/interrupted.gd
