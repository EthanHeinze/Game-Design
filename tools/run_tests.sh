#!/usr/bin/env bash
# Runs every test, side by side. Usage: GODOT=/path/to/godot tools/run_tests.sh
# A part fails if it exits badly or prints a script error, because Godot can carry on after one and
# still exit as if all were well. Each part gets its own save folder, so your saves are never touched.
# Full output goes to build/test-logs/.
set -uo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
LOGS="$PWD/build/test-logs"
rm -rf "$LOGS" && mkdir -p "$LOGS"
SAVES="$(mktemp -d)"
trap 'rm -rf "$SAVES"' EXIT
BAD='SCRIPT ERROR|Parse Error|Failed to load script'

part() { # name, script, arguments...
	local name="$1" script="$2" code=0
	shift 2
	mkdir -p "$SAVES/$name"
	XDG_DATA_HOME="$SAVES/$name" "$GODOT" --headless --path . -s "$script" -- "$@" \
		> "$LOGS/$name.txt" 2>&1 || code=$?
	if [ "$code" -eq 0 ] && ! grep -qE "$BAD" "$LOGS/$name.txt"; then
		echo "passed  $name"
	else
		echo "FAILED  $name (exit code $code)"
		return 1
	fi
}

if ! "$GODOT" --headless --path . --import > "$LOGS/import.txt" 2>&1 || grep -qE "$BAD" "$LOGS/import.txt"; then
	echo "FAILED  import"
	tail -n 60 "$LOGS/import.txt"
	exit 1
fi

names=() pids=()
start() { part "$@" & pids+=($!); names+=("$1"); }
start rules tests/run_tests.gd rules
for i in 0 1 2 3; do start "sim-$i" tests/run_tests.gd sim "$i"; done
start playthrough tests/playthrough.gd

failed=()
for i in "${!pids[@]}"; do wait "${pids[$i]}" || failed+=("${names[$i]}"); done
for name in ${failed[@]+"${failed[@]}"}; do
	echo; echo "=== $name ==="
	grep -E "FAIL|ERROR|$BAD" "$LOGS/$name.txt" | head -n 40
	tail -n 40 "$LOGS/$name.txt"
done
[ "${#failed[@]}" -eq 0 ] && echo "ALL PARTS PASSED"
