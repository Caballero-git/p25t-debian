#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-only
# touch.sh - on-screen keyboard for the P25T touchscreen, under sway.
# Repo: debian/sway/config/sway/touch.sh, installed as ~/.config/sway/touch.sh.
# Started by sway (exec in ~/.config/sway/config); can be run again by
# hand at any time to try other settings: it stops the running copies
# first.
#
#     touch.sh            start the keyboard (hidden) and the gestures
#     touch.sh rotate     restart only the gestures; called by
#                         autorotate.sh after each turn of the screen
#                         (lisgd gets the screen orientation only when
#                         it starts, with -o)
#
#     swipe up from the bottom edge     shows the keyboard
#     swipe down from the top edge      hides it
#
# The keyboard starts hidden; lisgd watches the touchscreen and sends it
# a signal (USR2 show, USR1 hide). It sends its own key map, so it types
# what its keys show whatever sway's keyboard layout is. Accents and n
# with tilde: Cmp, then the letter (Cmp n -> ñ, Cmp e -> é).
#
# wvkbd-p25t (/usr/local/bin; built on the PC by tools/build_wvkbd.sh,
# put on the card by the card build) is used when installed: a full US
# keyboard in 5 rows with an Fn layer (F1-F12, number pad, Home/End,
# PgUp/PgDn, Ins/Del), Ctrl/Alt/Sup acting on the next key only.
# Otherwise Debian's wvkbd-mobintl (package wvkbd), whose key ⌨ goes to
# the next layer. Both need lisgd for the swipes.
# <KEYBOARD> --list-layers prints the layer names usable below.
set -u

# --- settings: change and run this script again --------------------
FONT="Sans 16"
H_PORTRAIT=400            # keyboard height in pixels, portrait (screen 1280 high)
if command -v wvkbd-p25t > /dev/null; then
    KBD=wvkbd-p25t
    H_LANDSCAPE=320       # keyboard height in pixels, landscape (screen 800 high)
    LAYERS=p25t                                 # portrait, first = start
    LANDSCAPE_LAYERS=p25t                       # landscape, first = start
else
    KBD=wvkbd-mobintl
    H_LANDSCAPE=260
    LAYERS=full,special
    LANDSCAPE_LAYERS=landscape,landscapespecial,nav
fi
# ---------------------------------------------------------------------

DEV=""
for e in /sys/class/input/event*; do
    case "$(cat "$e/device/name" 2>/dev/null)" in
        *silead*|*Silead*|*GSL*) DEV=/dev/input/$(basename "$e"); break ;;
    esac
done
[ -n "$DEV" ] || { echo "touch.sh: no touchscreen found"; exit 1; }
for p in "$KBD" lisgd; do
    command -v "$p" > /dev/null || { echo "touch.sh: $p is not installed"; exit 1; }
done

# lisgd sees the touchscreen in the panel's own frame (portrait, 800 x
# 1280) and does not follow sway's rotation: -o turns its gestures by
# quarter turns. sway transform -> -o (2026-12-07: lisgd reports in the
# panel's portrait frame; the usual landscape is that frame turned 90
# degrees counter-clockwise, sway transform 90: there
# tablet/touch-test.sh 1 reports in the user's frame, edges included,
# with -w 800 -h 1280).
lisgd_o() {
    case "$(swaymsg -t get_outputs 2>/dev/null | sed -n 's/.*"transform": *"\([^"]*\)".*/\1/p' | head -1)" in
        90)  echo 1 ;;     # checked 2026-12-07
        180) echo 2 ;;
        270) echo 3 ;;
        *)   echo 0 ;;     # "normal" (portrait as the panel)
    esac
}

gestures() {
    pkill -x lisgd
    sleep 0.2
    setsid -f lisgd -d "$DEV" -w 800 -h 1280 -o "$(lisgd_o)" \
        -g "1,DU,B,*,R,pkill -USR2 -x $KBD" \
        -g "1,UD,T,*,R,pkill -USR1 -x $KBD" > /dev/null 2>&1
}

if [ "${1:-}" = rotate ]; then
    gestures
    exit 0
fi

pkill -x wvkbd-p25t
pkill -x wvkbd-mobintl
sleep 0.3
setsid -f "$KBD" --hidden -H "$H_PORTRAIT" -L "$H_LANDSCAPE" --fn "$FONT" \
    -l "$LAYERS" --landscape-layers "$LANDSCAPE_LAYERS" > /dev/null 2>&1
gestures
echo "touch.sh: keyboard ready (hidden) - swipe up from the bottom edge"
