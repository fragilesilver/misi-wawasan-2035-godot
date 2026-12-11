#!/bin/bash
# PortMaster Launch Script — Misi Wawasan 2035 (Allwinner H700 / muOS / ARM64 Linux)
# Native 640x480 · Godot 4.4 Compatibility GLES3 · Gamepad-Native (No Mouse/Touch)

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

source "$controlfolder/control.txt"
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

GAMEDIR="/$directory/ports/misiwawasan2035"
CONFDIR="$GAMEDIR/conf"
mkdir -p "$CONFDIR/godot/app_userdata/Misi Wawasan 2035/saves"

cd "$GAMEDIR"
> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

export XDG_DATA_HOME="$CONFDIR"
export XDG_CONFIG_HOME="$CONFDIR"
export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"

# Mount PortMaster Godot 4.4 + Weston runtime SquashFS if present
weston_dir=/tmp/weston
godot_dir=/tmp/godot44
mkdir -p "$weston_dir" "$godot_dir"

weston_runtime="weston_pkg_0.2.squashfs"
godot_runtime="godot_4.4.1.squashfs"

if [ -f "$controlfolder/libs/${weston_runtime}" ]; then
  $ESUDO mount "$controlfolder/libs/${weston_runtime}" "$weston_dir"
fi
if [ -f "$controlfolder/libs/${godot_runtime}" ]; then
  $ESUDO mount "$controlfolder/libs/${godot_runtime}" "$godot_dir"
fi

$GPTOKEYB "godot4" &
pm_platform_helper "$godot_dir/godot4"

if [ -x "$weston_dir/westonwrap.sh" ] && [ -x "$godot_dir/godot4" ]; then
  $ESUDO env WRAPPED_LIBRARY_PATH="$GAMEDIR/libs" \
    "$weston_dir/westonwrap.sh" headless noop kiosk crusty_glx_gl4es \
    "$godot_dir/godot4" --rendering-driver opengl3 --main-pack "$GAMEDIR/game.pck"
elif [ -x "$GAMEDIR/misiwawasan2035.arm64" ]; then
  "$GAMEDIR/misiwawasan2035.arm64" --rendering-driver opengl3 --main-pack "$GAMEDIR/game.pck"
else
  echo "ERROR: Godot 4.4 PortMaster runtime or misiwawasan2035.arm64 binary not found."
  exit 1
fi

$ESUDO "$weston_dir/westonwrap.sh" cleanup 2>/dev/null || true
$ESUDO umount "$weston_dir" 2>/dev/null || true
$ESUDO umount "$godot_dir" 2>/dev/null || true
pm_finish
