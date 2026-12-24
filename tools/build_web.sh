#!/usr/bin/env bash
# Exports the Web build and makes it fit hosts with a per-file size cap:
# the ~37 MB wasm and the .pck are shipped gzipped + base64 as .txt files (some hosts only
# serve a fixed set of extensions) and inflated in the browser.
# Usage: GODOT=/path/to/godot tools/build_web.sh   (needs the 4.6 web export templates)
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
OUT=build/web
rm -rf "$OUT" && mkdir -p "$OUT"
"$GODOT" --headless --path . --export-release "Web" "$OUT/index.html"
# In parts, each a whole number of base64 groups, so that no file is over the cap however big the game gets.
for f in index.wasm index.pck; do
  gzip -9 -c "$OUT/$f" | base64 -w 0 | split -b 20000000 -d -a 1 --additional-suffix=.txt - "$OUT/$f.gz.b64."
  rm "$OUT/$f"
done
python3 tools/patch_web_html.py "$OUT/index.html"
ls -la "$OUT"
