#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-only
# touch-test.sh - find out how lisgd sees swipes on the P25T touchscreen
# (repo: tablet/touch-test.sh; copy it to the tablet). Read-only: it only
# listens to the touchscreen for 60 s and prints what it recognises. For
# checking or changing the swipe settings of ~/.config/sway/touch.sh.
#
#     bash touch-test.sh                inside sway, in a foot terminal;
#                                       lisgd -o 0 -w 800 -h 1280
#     bash touch-test.sh <O> [<W> <H>]  the same with lisgd -o <O> (0-3),
#                                       and -w <W> -h <H> if given
#
# Swipe with one finger from each screen edge towards the middle, slowly
# and clearly, one after the other: from the bottom up, from the top down,
# from the left, from the right. Each swipe lisgd recognises prints a line
# "GESTURE: <direction> from edge <edge>". Note which line each real swipe
# gave. Stops by itself after 60 s (or Ctrl+C).
#
# 2026-12-07: lisgd does not follow the screen rotation by itself: it
# sees the touchscreen in the panel's own frame (portrait, 800 x 1280)
# and turns gestures only by -o (0-3 quarter turns). This test runs with
# -o 0 and prints sway's transform, so that two runs in two tablet
# positions show which -o each transform needs (touch.sh uses that;
# 2026-12-07: transform 90, the usual landscape, needs -o 1).
set -u
O=${1:-0}; W=${2:-800}; H=${3:-1280}
DEV=""
for e in /sys/class/input/event*; do
    case "$(cat "$e/device/name" 2>/dev/null)" in
        *silead*|*Silead*|*GSL*) DEV=/dev/input/$(basename "$e"); break ;;
    esac
done
[ -n "$DEV" ] || { echo "no touchscreen found in /sys/class/input"; exit 1; }
[ -r "$DEV" ] || { echo "$DEV not readable - is $(id -un) in the group input? (id)"; exit 1; }
command -v lisgd > /dev/null || { echo "lisgd is not installed: sudo apt install lisgd"; exit 1; }
echo "touchscreen: $DEV ($(cat "/sys/class/input/${DEV##*/}/device/name"))"
echo "sway transform: $(swaymsg -t get_outputs 2>/dev/null | sed -n 's/.*"transform": *"\([^"]*\)".*/\1/p' | head -1)"
echo "lisgd: -o $O -w $W -h $H"
echo "swipe from each edge now (60 s) ..."
G=()
for edge in B T L R; do
    for dir in DU UD LR RL; do
        G+=(-g "1,$dir,$edge,*,R,echo GESTURE: $dir from edge $edge")
    done
done
timeout 60 lisgd -d "$DEV" -w "$W" -h "$H" -o "$O" "${G[@]}"
echo "done"
