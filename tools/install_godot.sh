#!/usr/bin/env bash
# Downloads Godot (and, with "templates", what it needs to export the game) from Godot's own releases
# and checks every download against a known checksum. For Linux; used by the builds on GitHub.
# Usage: tools/install_godot.sh FOLDER [templates]   Then run FOLDER/godot.
# To move to a new Godot version, change VERSION and take both checksums from its SHA512-SUMS.txt.
set -euo pipefail
VERSION=4.6.2
EDITOR_SHA=b6e4d5a716085e9649905be2afe77f723f97853544fb33392ce3d32594c730a95d9eb4d1042ed51508904c9e1d996bd36b7c7a2bf4f93f5b1885e98d81b792e7
TEMPLATES_SHA=ce6a91e8d86df3183452c5e40d75fa0faf94268257b1d3dc1e4538caa277ca7c0fd3d113f8104a5515c3af84d49c5cefc77d7d1e7847ba422413d5466feb49fd
DIR="${1:?say which folder to install into}"
URL="https://github.com/godotengine/godot/releases/download/$VERSION-stable"
mkdir -p "$DIR"
DIR="$(cd "$DIR" && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

fetch() { # file name, checksum
	curl -fsSL --retry 3 -o "$TMP/$1" "$URL/$1"
	echo "$2  $TMP/$1" | sha512sum -c --quiet
}

if [ ! -x "$DIR/godot" ]; then
	fetch "Godot_v$VERSION-stable_linux.x86_64.zip" "$EDITOR_SHA"
	unzip -q "$TMP/Godot_v$VERSION-stable_linux.x86_64.zip" -d "$TMP"
	mv "$TMP/Godot_v$VERSION-stable_linux.x86_64" "$DIR/godot"
fi
# "Self-contained": Godot keeps its templates and settings beside itself, not in your home folder.
touch "$DIR/._sc_"

TEMPLATES="$DIR/editor_data/export_templates/$VERSION.stable"
if [ "${2:-}" = templates ] && [ ! -f "$TEMPLATES/version.txt" ]; then
	fetch "Godot_v$VERSION-stable_export_templates.tpz" "$TEMPLATES_SHA"
	mkdir -p "$TEMPLATES"
	# The full set is 2 GB. Keep only the ones that export_presets.cfg uses.
	unzip -qoj "$TMP/Godot_v$VERSION-stable_export_templates.tpz" \
		templates/web_nothreads_release.zip templates/windows_release_x86_64.exe \
		templates/linux_release.x86_64 templates/version.txt -d "$TEMPLATES"
fi
"$DIR/godot" --version
