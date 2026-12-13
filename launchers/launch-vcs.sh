#!/bin/bash
# Starts a game as the 3D cinema (docs/STEAM_FRAME.md). No arguments needed: launch-lcs.sh and launch-vcs.sh are this script,
# the game is in the name. The disc is discs/<game>.iso here or one folder up. Saves, settings and the last run's log are in
# saves/<game> one folder up, so a new package leaves them alone (VCS_DATA_DIR: another folder). Arguments are passed on.
# Full VR instead of the cinema: vr.screen_mode=1 in saves/<game>/vcs.ini (Display > VR headset > Screen mode), or
# VCS_VR_MODE=full for one start.
here=$(dirname "$(readlink -f "$0")")
game=$(basename "$0" .sh)
game=${game#launch-}
case $game in lcs | vcs) ;; *) echo "call it as launch-lcs.sh or launch-vcs.sh" >&2; exit 2 ;; esac
for iso in "$here/discs/$game.iso" "$here/../discs/$game.iso"; do [ -f "$iso" ] && break; done
[ -f "$iso" ] || { echo "no disc: put $game.iso into $here/discs" >&2; exit 2; }

export LD_LIBRARY_PATH="$here/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export VCS_VR=1 PS2X_HW_EYES=1        # both eyes, on a screen in the room
export PS2X_HW_SCALE=0 VCS_ASPECT=169 # the picture at VCS_VR_HEIGHT lines (900), 16:9
export VCS_FPS=60 VCS_EVEN_PACE=0     # one picture a game frame, and no dropping to 30 after a few slow ones
# Both eyes' two layers are drawn faster straight into memory than through the GPU's tiles (12.1 instead of 14.9 ms in Liberty
# City's busiest street)
export TU_DEBUG=${TU_DEBUG:-sysmem}

# Not on the little cores: of the cores this process may use, the ones above the lowest capacity
allowed=$(awk '/^Cpus_allowed_list/ {print $2}' /proc/self/status)
low=$(cat /sys/devices/system/cpu/cpu[0-9]*/cpu_capacity 2>/dev/null | sort -n | head -1)
cores=
for part in ${allowed//,/ }; do
    for ((c = ${part%-*}; c <= ${part#*-}; c++)); do
        cap=$(cat "/sys/devices/system/cpu/cpu$c/cpu_capacity" 2>/dev/null || echo 0)
        [ -n "$low" ] && [ "$cap" -gt "$low" ] && cores=$cores${cores:+,}$c
    done
done
run=()
[ -n "$cores" ] && command -v taskset >/dev/null && run=(taskset -c "$cores")

export VCS_DATA_DIR=${VCS_DATA_DIR:-$(dirname "$here")/saves/$game}
export VCS_SETTINGS_INI=${VCS_SETTINGS_INI:-$VCS_DATA_DIR/vcs.ini} # (beside the program otherwise, and shared by both games)
mkdir -p "$VCS_DATA_DIR" || exit 2
cd "$here" || exit 2
exec "${run[@]}" "$here/$game" "$iso" "$@" > "$VCS_DATA_DIR/vr.log" 2>&1
