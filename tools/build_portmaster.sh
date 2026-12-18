#!/usr/bin/env bash
# Reproducible Allwinner H700 PortMaster Packaging Script for Misi Wawasan 2035.
# Exports a real, self-contained game.pck via Godot 4.4 --export-pack and bundles
# Misi Wawasan 2035.sh + port.json + game.pck into builds/portmaster/Misi_Wawasan_2035_PortMaster.zip.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
GAME_DIR="$ROOT/game"
PKG_SRC="$ROOT/packaging/portmaster"
OUT_DIR="$ROOT/builds/portmaster"
STAGE="$OUT_DIR/stage"
GODOT_BIN="${GODOT_BIN:-/home/fragkicul/.local/bin/godot44}"

rm -rf "$STAGE"
mkdir -p "$STAGE/misiwawasan2035"

cp "$PKG_SRC/Misi Wawasan 2035.sh" "$STAGE/"
chmod +x "$STAGE/Misi Wawasan 2035.sh"
cp "$PKG_SRC/misiwawasan2035/port.json" "$STAGE/misiwawasan2035/"
cp "$PKG_SRC/misiwawasan2035/misiwawasan2035.gptk" "$STAGE/misiwawasan2035/"
[ -f "$PKG_SRC/misiwawasan2035/cover.png" ] && cp "$PKG_SRC/misiwawasan2035/cover.png" "$STAGE/misiwawasan2035/"
[ -f "$PKG_SRC/misiwawasan2035/screenshot.png" ] && cp "$PKG_SRC/misiwawasan2035/screenshot.png" "$STAGE/misiwawasan2035/"
[ -f "$PKG_SRC/misiwawasan2035/README.txt" ] && cp "$PKG_SRC/misiwawasan2035/README.txt" "$STAGE/misiwawasan2035/"
[ -f "$PKG_SRC/misiwawasan2035/gameinfo.xml" ] && cp "$PKG_SRC/misiwawasan2035/gameinfo.xml" "$STAGE/misiwawasan2035/"
[ -f "$ROOT/LICENSE" ] && cp "$ROOT/LICENSE" "$STAGE/misiwawasan2035/LICENSE.txt"

echo "[1/3] Exporting self-contained game.pck via Godot 4.4..."
"$GODOT_BIN" --headless --path "$GAME_DIR" \
  --export-pack "Linux ARM64 (Allwinner H700 / PortMaster)" \
  "$STAGE/misiwawasan2035/game.pck"

if [ ! -f "$STAGE/misiwawasan2035/game.pck" ]; then
  echo "ERROR: game.pck was not created!"
  exit 1
fi

echo "[2/3] Creating ready-to-drop PortMaster zip archive..."
mkdir -p "$OUT_DIR"
ZIP_PATH="$OUT_DIR/Misi_Wawasan_2035_PortMaster.zip"
rm -f "$ZIP_PATH"
(cd "$STAGE" && ZIP_OUT="$ZIP_PATH" python3 -c "
import os, zipfile, pathlib
root = pathlib.Path('.')
with zipfile.ZipFile(os.environ['ZIP_OUT'], 'w', zipfile.ZIP_DEFLATED) as zf:
    for p in sorted(root.rglob('*')):
        if p.is_file():
            zf.write(p, p.as_posix())
")

echo "[3/3] PortMaster Package Ready:"
ls -lh "$STAGE/misiwawasan2035/game.pck" "$ZIP_PATH"
du -sh "$GAME_DIR/assets"
