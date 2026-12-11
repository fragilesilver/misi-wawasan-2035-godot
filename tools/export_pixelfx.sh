#!/usr/bin/env bash
set -euo pipefail

ROOT="/home/fragkicul/Work/Misi Wawasan"
RENDER="$ROOT/references/pixelfx/tools/render.mjs"
OUT="$ROOT/game/assets/vfx"
mkdir -p "$OUT"

RAMP_EMP='{"palette":["#091826","#124559","#249EA0","#6FFFE9","#D8FFF9","#FFFFFF"]}'
RAMP_GOLD='{"palette":["#2B1C08","#7A4E12","#C98A2B","#E6B84C","#FFF0B3","#FFFFFF"]}'
RAMP_FIRE='{"palette":["#240A0A","#6E1911","#C23B1A","#F27F24","#FFD166","#FFFFFF"]}'
RAMP_HEX='{"palette":["#120824","#331461","#6B2FB3","#A855F7","#6FFFE9","#FFFFFF"]}'
RAMP_SMOKE='{"palette":["#0F172A","#1E293B","#475569","#94A3B8","#CBD5E1","#F8FAFC"]}'

export_fx() {
  local id="$1"
  local opts="$2"
  local fps="${3:-15}"
  node "$RENDER" "$id" --sheet --no-actor --bg none --fps "$fps" --opts "$opts" --out "$OUT"
}

export_fx "scifi/emp-blast"            "$RAMP_EMP"   15
export_fx "scifi/force-field"          "$RAMP_HEX"   15
export_fx "scifi/glitch"               "$RAMP_EMP"   12
export_fx "scifi/energy-core"          "$RAMP_GOLD"  15
export_fx "scifi/jetpack"              "$RAMP_GOLD"  15
export_fx "projectiles/muzzle-smg"     "$RAMP_FIRE"  18
export_fx "projectiles/muzzle-shotgun" "$RAMP_FIRE"  15
export_fx "projectiles/bullet-tracer"  "$RAMP_GOLD"  18
export_fx "projectiles/plasma-shot"    "$RAMP_HEX"   15
export_fx "melee/double-slash"         "$RAMP_GOLD"  18
export_fx "impacts/bullet-impact"      "$RAMP_FIRE"  18
export_fx "explosions/small-explosion" "$RAMP_FIRE"  15
export_fx "explosions/big-explosion"   "$RAMP_FIRE"  15
export_fx "explosions/smoke-bomb"      "$RAMP_SMOKE" 12
export_fx "holy/heal"                  "$RAMP_EMP"   15
export_fx "weather/rain"               "$RAMP_EMP"   12

# Clean preview contact.png files and compact oversized sheets to <= 1024px (H700 Mali-G31 budget)
find "$OUT" -name "contact.png" -delete
node "$ROOT/tools/compact_vfx_sheets.cjs"
echo "pixelfx export & H700 compaction complete -> $OUT"
