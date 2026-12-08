#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-only
# status.sh - the text in the P25T's sway bar.
# Repo: debian/sway/config/sway/status.sh, installed as ~/.config/sway/status.sh and
# started by swaybar (status_command in the sway config).
#
#     status.sh          one line every 2 s, for swaybar
#     status.sh once     print a single line and exit (to test over ssh)
#
# Fields, left to right:
#   kb es | rot lock | bl 32% | vol 70% | wifi <SSID> -55dBm | bat 85% chg | date time
# "kb .." only appears while a keyboard is switched away from its first
# layout, "rot lock" only while the rotation is locked (Super+o).
# A line written to $XDG_RUNTIME_DIR/p25t-status.fifo refreshes at once
# (brightness.sh and autorotate.sh do it).
# Only reads files in /sys and asks sway, iw and amixer: cheap.
set -u
RUN=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}
SSID_MAX=12     # a longer Wi-Fi name shows only its last 12 characters
                # (MYHOME_Router_12345 -> Router_12345): in portrait the bar
                # is short and cuts its left end (the "kb" field) first

# Keyboard layout, shown only while a keyboard is switched away from its
# own first layout (both Shift keys with grp:shifts_toggle): "kb es" when
# a us keyboard types Spanish, "kb us" when an es keyboard types US.
# Each keyboard may have its own layouts (input "<identifier>" rules in
# ~/.config/sway/keyboard); sway switches the keyboards with the same
# layouts together. The on-screen keyboard (wvkbd) sends its own key map
# and never switches. Layout names come from sway: "English (US)" -> us,
# "Spanish" -> es, others -> their first word.
kb() {
    swaymsg -t get_inputs 2>/dev/null | awk -F': ' '
        /"identifier"/ { i = 0; n = "" }
        /"xkb_active_layout_index"/ { i = $2 + 0 }
        /"xkb_active_layout_name"/ { n = $2; gsub(/^"|",?$/, "", n) }
        i > 0 && n != "" {
            if (n == "English (US)") c = "us"; else if (n == "Spanish") c = "es"
            else { c = tolower(n); sub(/[ (].*/, "", c) }
            if (!(c in seen)) { seen[c] = 1; out = out (out == "" ? "" : "/") c }
            i = 0
        }
        END { if (out != "") print "kb " out }'
}

rot() {
    [ -e "$RUN/p25t-autorotate/locked" ] && echo "rot lock"
}

backlight() {
    local d=/sys/class/backlight/backlight b m
    b=$(cat "$d/brightness" 2>/dev/null) || { echo "bl ?"; return; }
    m=$(cat "$d/max_brightness" 2>/dev/null)
    echo "bl $(( b * 100 / ${m:-255} ))%"
}

volume() {
    local a v
    a=$(amixer -c RK817 sget Master 2>/dev/null) || { echo "vol ?"; return; }
    # first channel only (Master can list one value per channel)
    v=$(printf '%s\n' "$a" | grep -o '\[[0-9]*%\]' | head -n1 | tr -d '[]')
    case "$a" in *"[off]"*) echo "vol ${v:-?} off" ;; *) echo "vol ${v:-?}" ;; esac
}

wifi() {
    local a ssid sig
    # iw lives in /usr/sbin, which is not in a normal user's PATH
    a=$(/usr/sbin/iw dev wlan0 link 2>/dev/null)
    case "$a" in
        *"Not connected"*|"") echo "wifi -" ; return ;;
    esac
    ssid=$(printf '%s\n' "$a" | sed -n 's/^[[:space:]]*SSID: //p')
    sig=$(printf '%s\n' "$a" | sed -n 's/^[[:space:]]*signal: \(-*[0-9]*\).*/\1/p')
    [ "${#ssid}" -le "$SSID_MAX" ] || ssid=${ssid: -$SSID_MAX}   # the space before - is needed
    echo "wifi ${ssid:-?} ${sig:-?}dBm"
}

battery() {
    local p cap st on=""
    for p in /sys/class/power_supply/*; do
        [ "$(cat "$p/type" 2>/dev/null)" = Battery ] || continue
        cap=$(cat "$p/capacity" 2>/dev/null)
        st=$(cat "$p/status" 2>/dev/null)
        case "$st" in
            Charging)    on=" chg" ;;
            Full)        on=" full" ;;
            "Not charging") on=" plugged" ;;
        esac
        echo "bat ${cap:-?}%$on"
        return
    done
    echo "bat ?"
}

line() {
    local f out=""
    for f in "$(kb)" "$(rot)" "$(backlight)" "$(volume)" "$(wifi)" "$(battery)" "$(date '+%a %d %b %H:%M')"; do
        [ -n "$f" ] || continue
        out="${out:+$out | }$f"
    done
    printf '%s\n' "$out"
}

if [ "${1:-}" = once ]; then line; exit 0; fi

# Refresh requests arrive as lines on a FIFO (bar_refresh in brightness.sh
# and autorotate.sh); read -t waits for one or for 2 s, whichever is first.
# Opened read-write, so it never blocks and never sees end-of-file.
FIFO="$RUN/p25t-status.fifo"
[ -p "$FIFO" ] || { rm -f "$FIFO"; mkfifo -m 600 "$FIFO"; }
exec 3<> "$FIFO"
while :; do
    line
    read -r -t 2 -u 3 _ || true
done
