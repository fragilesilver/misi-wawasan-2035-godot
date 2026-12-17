#!/bin/bash

# PortMaster preamble — Misi Wawasan 2035 (Allwinner H700 / muOS / ARM64 Linux)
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
godot_runtime="godot_4.4"
godot_executable="godot44.$DEVICE_ARCH"
pck_filename="game.pck"
gptk_filename="misiwawasan2035.gptk"

# Logging
> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

# Portable save directory
CONFDIR="$GAMEDIR/conf/"
$ESUDO mkdir -p "${CONFDIR}"

# Mount Weston runtime (auto-fetches via harbourmaster if missing)
weston_dir=/tmp/weston
$ESUDO mkdir -p "${weston_dir}"
weston_runtime="weston_pkg_0.2"
if [ ! -f "$controlfolder/libs/${weston_runtime}.squashfs" ]; then
  if [ ! -f "$controlfolder/harbourmaster" ]; then
    pm_message "This port requires the latest PortMaster to run, please go to https://portmaster.games/ for more info."
    sleep 5
    exit 1
  fi
  pm_message "Downloading Weston runtime (${weston_runtime}.squashfs)..."
  $ESUDO "$controlfolder/harbourmaster" --quiet --no-check runtime_check "${weston_runtime}.squashfs"
fi
if [[ "$PM_CAN_MOUNT" != "N" ]]; then
  $ESUDO umount "${weston_dir}" 2>/dev/null || true
fi
$ESUDO mount "$controlfolder/libs/${weston_runtime}.squashfs" "${weston_dir}"

# Mount Godot 4.4 runtime (auto-fetches via harbourmaster if missing)
godot_dir=/tmp/godot
$ESUDO mkdir -p "${godot_dir}"
if [ ! -f "$controlfolder/libs/${godot_runtime}.squashfs" ]; then
  if [ ! -f "$controlfolder/harbourmaster" ]; then
    pm_message "This port requires the latest PortMaster to run, please go to https://portmaster.games/ for more info."
    sleep 5
    exit 1
  fi
  pm_message "Downloading Godot 4.4 runtime (${godot_runtime}.squashfs)..."
  $ESUDO "$controlfolder/harbourmaster" --quiet --no-check runtime_check "${godot_runtime}.squashfs"
fi
if [[ "$PM_CAN_MOUNT" != "N" ]]; then
  $ESUDO umount "${godot_dir}" 2>/dev/null || true
fi
$ESUDO mount "$controlfolder/libs/${godot_runtime}.squashfs" "${godot_dir}"

cd "$GAMEDIR"
$GPTOKEYB "$godot_executable" -c "$GAMEDIR/$gptk_filename" &
pm_platform_helper "$godot_dir/$godot_executable"

# muOS-Keys exposes volumedown:b0,volumeup:b1 in SDL2, shifting all button indices +2.
# Godot 4's Linux evdev backend ignores KEY_VOLUMEDOWN/KEY_VOLUMEUP, so shift :bN down by 2.
godot_controllerconfig="$sdl_controllerconfig"
case "$godot_controllerconfig" in
  *volumedown:b0*volumeup:b1*)
    godot_controllerconfig=$(printf '%s' "$godot_controllerconfig" | awk -F',' 'BEGIN{OFS=","}{
      out=""
      for(i=1;i<=NF;i++){
        if($i=="volumedown:b0" || $i=="volumeup:b1") continue
        if($i ~ /:b[0-9]+$/){
          split($i, p, ":b")
          n = p[2] - 2
          if(n >= 0) $i = p[1] ":b" n
        }
        out = (out=="" ? $i : out "," $i)
      }
      print out
    }')
    ;;
esac

# Start Westonpack + Godot 4.4 (LD_PRELOAD= prevents crusty/libEGL conflict on Mali-G31)
$ESUDO env "$weston_dir/westonwrap.sh" headless noop kiosk crusty_x11egl \
  LD_PRELOAD= GODOT_SILENCE_ROOT_WARNING=1 XDG_DATA_HOME="$CONFDIR" SDL_GAMECONTROLLERCONFIG="$godot_controllerconfig" \
  "$godot_dir/$godot_executable" \
  --resolution "${DISPLAY_WIDTH}x${DISPLAY_HEIGHT}" -f \
  --rendering-driver opengl3_es --audio-driver ALSA --main-pack "$GAMEDIR/$pck_filename"

# Clean up
$ESUDO "$weston_dir/westonwrap.sh" cleanup
if [[ "$PM_CAN_MOUNT" != "N" ]]; then
  $ESUDO umount "${weston_dir}" 2>/dev/null || true
  $ESUDO umount "${godot_dir}" 2>/dev/null || true
fi

pm_finish
