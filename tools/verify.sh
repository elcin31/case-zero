#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export XDG_DATA_HOME="$PWD/.godot/test-home"
mkdir -p "$XDG_DATA_HOME"
run_case_test() {
    local output
    output="$(timeout 90 godot "$@" 2>&1)" || { echo "$output"; exit 1; }
    echo "$output"
    if grep -Eq 'SCRIPT ERROR|ERROR:|FAILED |failures:? \[[^]]' <<<"$output"; then exit 1; fi
}
for script in campaign extended routes playthrough; do
    run_case_test --headless -s "tests/$script.gd"
done
if [[ -n "${DISPLAY:-}" ]]; then
    for shape in 1280x720 1600x720 1024x768; do
        run_case_test --audio-driver Dummy --resolution "$shape" -s tests/mobile.gd
    done
    run_case_test --audio-driver Dummy -s tests/render.gd
else
    run_case_test --headless -s tests/mobile.gd
fi
