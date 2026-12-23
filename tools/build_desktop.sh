#!/usr/bin/env bash
# Exports the Windows and Linux builds, each a single file that needs no install.
# Usage: GODOT=/path/to/godot tools/build_desktop.sh   (needs the 4.6 export templates)
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
rm -rf build/windows build/linux && mkdir -p build/windows build/linux
touch build/.gdignore  # or Godot packs the web build's pictures into these
"$GODOT" --headless --path . --export-release "Windows" "build/windows/The Hollowing.exe"
"$GODOT" --headless --path . --export-release "Linux" build/linux/the-hollowing.x86_64
# Godot can fail an export and still exit as if all were well, so make sure that both are there.
test -s "build/windows/The Hollowing.exe"
test -s build/linux/the-hollowing.x86_64
ls -la build/windows build/linux
