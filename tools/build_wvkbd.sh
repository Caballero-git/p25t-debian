#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-only
# build_wvkbd.sh - build wvkbd-p25t, the tablet's on-screen keyboard:
# wvkbd 0.15 with two P25T layers (a full US keyboard in 5 rows and an Fn
# layer) and one-shot Ctrl/Alt/Super. Built on this PC for arm64, in a
# throwaway Debian 13 arm64 system run through qemu (as build_debian.sh
# does), so that no compiler or -dev package goes onto the card.
#
#     bash <WORK>/p25t-debian/tools/build_wvkbd.sh
#
# Run it as your normal user; it asks for sudo for the arm64 part only.
# Source, pinned, downloaded into build/src/ on the first run:
#   wvkbd  github.com/jjsullivan5196/wvkbd, tag v0.15 (commit 2f72b176),
#          shallow clone, about 1 MB
# From this repository (wvkbd/):
#   0001-p25t-layers.patch         adds the layers to layout.mobintl.h
#   0002-one-shot-modifiers.patch  Ctrl, Alt, Super act on the next key only
#   p25t-layers.h                  the two layers, "p25t" and "p25tfn"
# Output, in build/wvkbd/:
#   wvkbd-p25t, wvkbd-p25t.sha256  the program (stripped), for /usr/local/bin/;
#                                  build_debian.sh puts it on sway cards
#   build-log.txt                  the arm64 system's install and the build
# The tablet needs only the libraries Debian's own wvkbd uses (wayland,
# xkbcommon, pango, cairo), which a sway card has.
#
# Needs: mmdebstrap arch-test qemu-user-static binfmt-support
# debian-archive-keyring gpg curl git (as build_debian.sh, plus git).
# 5-15 minutes: the arm64 system (about 150 MB downloaded each run) is
# installed under emulation, then thrown away.
set -euo pipefail
# Debian keeps /usr/sbin and /sbin out of a normal user's PATH (Ubuntu and
# Mint put them in): update-binfmts lives there.
PATH="$PATH:/usr/sbin:/sbin"

REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
W="$REPO/wvkbd"
SRC="$REPO/build/src/wvkbd"
OUT="$REPO/build/wvkbd"
LOG="$OUT/build-log.txt"
URL=https://github.com/jjsullivan5196/wvkbd.git
TAG=v0.15
COMMIT=2f72b176cbdbf55f101330758104d652dd371a0c
SUITE=trixie
MIRROR=http://deb.debian.org/debian
# what the build needs inside the arm64 system (no Recommends)
BUILD_PKGS=gcc,make,libc6-dev,pkg-config,libwayland-dev,libwayland-bin,libxkbcommon-dev,libpango1.0-dev,libcairo2-dev
die() { echo; echo "STOPPED: $*" >&2; exit 1; }
say() { echo; echo "=== $*"; }

say "1/4 Checks"
[ "$(id -u)" -ne 0 ] || die "run it as your normal user (it asks for sudo itself)"
[ "$(uname -m)" = x86_64 ] || die "this script expects an x86-64 PC"
missing=""
for t in mmdebstrap arch-test gpg curl git update-binfmts; do command -v "$t" > /dev/null || missing="$missing $t"; done
[ -f /usr/share/keyrings/debian-archive-keyring.gpg ] || missing="$missing debian-archive-keyring"
[ -z "$missing" ] || die "missing:$missing
  sudo apt install mmdebstrap arch-test qemu-user-static binfmt-support debian-archive-keyring gpg curl git"
[ -e /proc/sys/fs/binfmt_misc/qemu-aarch64 ] || die "arm64 emulation (binfmt qemu-aarch64) is not active - is qemu-user-static installed?"
for f in 0001-p25t-layers.patch 0002-one-shot-modifiers.patch p25t-layers.h; do
    [ -f "$W/$f" ] || die "$W/$f missing"
done
mkdir -p "$REPO/build/src" "$OUT"
FREE_KB=$(df -Pk "$OUT" | awk 'NR == 2 {print $4}')
[ "$FREE_KB" -gt 2000000 ] || die "need at least 2 GB free in $OUT"
echo "OK"

say "2/4 Source"
if [ ! -d "$SRC/.git" ]; then
    echo "downloading wvkbd $TAG (shallow clone) ..."
    git -c advice.detachedHead=false clone -q --depth 1 --branch "$TAG" "$URL" "$SRC"
fi
[ "$(git -C "$SRC" rev-parse HEAD)" = "$COMMIT" ] || die "$SRC is not at $TAG ($COMMIT)"
[ -z "$(git -C "$SRC" status --porcelain --untracked-files=no)" ] || die "$SRC has changed files (git -C $SRC status)"
echo "wvkbd: $TAG, ${COMMIT:0:12}, unchanged"
# the patched copy that goes into the arm64 system
STAGE=$(mktemp -d "$REPO/build/wvkbd-stage.XXXXXX")
trap 'rm -rf "$STAGE"' EXIT
chmod 755 "$STAGE"
git -C "$SRC" archive --format=tar HEAD | tar -C "$STAGE" -xf -
# git apply outside a repository: the stage folder lies inside this
# repository's build/, so stop git from finding this repository above it
( cd "$STAGE" && GIT_CEILING_DIRECTORIES="$REPO/build" \
    git apply "$W/0001-p25t-layers.patch" "$W/0002-one-shot-modifiers.patch" ) \
    || die "the patches do not apply to wvkbd $TAG"
cp "$W/p25t-layers.h" "$STAGE/"
echo "patched"

say "3/4 Building in a Debian $SUITE arm64 system (sudo; 5-15 minutes)"
KEYS=$(mktemp -d)
trap 'rm -rf "$STAGE" "$KEYS"' EXIT
# apt 3 (Debian 13) checks the signatures as the user _apt, which cannot
# enter mktemp's private (700) folder: "no keyring is specified".
chmod 755 "$KEYS"
cp /usr/share/keyrings/debian-archive-keyring.gpg "$KEYS/"
# a PC with an older keyring (Ubuntu, Mint) may lack the Debian 13 keys
for k in archive-key-13 archive-key-13-security release-13; do
    if curl -fsS -m 30 "https://ftp-master.debian.org/keys/$k.asc" -o "$KEYS/$k.asc"; then
        gpg --dearmor < "$KEYS/$k.asc" > "$KEYS/$k.gpg"
    else
        echo "could not download $k (continuing with the installed keyring)"
    fi
    rm -f "$KEYS/$k.asc"
done
rm -f "$OUT/wvkbd-p25t" "$OUT/wvkbd-p25t.sha256"
# The arm64 system lives in a temporary folder under build/ (target
# /dev/null: mmdebstrap keeps nothing). The hooks copy the source in,
# build it, strip its debugging information (995 KB -> 890 KB: most of
# the program is wvkbd's layouts and key maps), check that the layers are
# there and copy the program out.
# LC_ALL: the PC's own language settings would follow into the arm64
# system, where they are not generated (perl and apt would warn).
sudo env LC_ALL=C.UTF-8 TMPDIR="$REPO/build" mmdebstrap \
    --architectures=arm64 --variant=apt --keyring="$KEYS" \
    --aptopt='Apt::Install-Recommends "false"' \
    --include="$BUILD_PKGS" \
    --customize-hook="cp -a '$STAGE' \"\$1/root/wvkbd\"" \
    --customize-hook="chroot \"\$1\" make -C /root/wvkbd wvkbd-mobintl" \
    --customize-hook="chroot \"\$1\" strip /root/wvkbd/wvkbd-mobintl" \
    --customize-hook="chroot \"\$1\" /root/wvkbd/wvkbd-mobintl --list-layers | grep -qx p25t" \
    --customize-hook="cp \"\$1/root/wvkbd/wvkbd-mobintl\" '$OUT/wvkbd-p25t'" \
    "$SUITE" /dev/null "deb $MIRROR $SUITE main" \
    > "$LOG" 2>&1 || { tail -25 "$LOG"; die "the build failed, full log $LOG"; }
sudo chown "$(id -u):$(id -g)" "$OUT/wvkbd-p25t" "$LOG"
[ -s "$OUT/wvkbd-p25t" ] || die "no program came out, see $LOG"

say "4/4 Result"
chmod 755 "$OUT/wvkbd-p25t"
( cd "$OUT" && sha256sum wvkbd-p25t > wvkbd-p25t.sha256 )
file "$OUT/wvkbd-p25t" 2> /dev/null | grep -q 'ARM aarch64' || echo "note: 'file' does not report an arm64 program"
echo "built: $OUT/wvkbd-p25t ($(du -k "$OUT/wvkbd-p25t" | cut -f1) KB)"
echo "sha256: $(cut -d' ' -f1 "$OUT/wvkbd-p25t.sha256")"
echo
echo "onto the tablet (host p25t), then on the tablet:"
echo "    scp $OUT/wvkbd-p25t p25t:"
echo "    sudo install -m 755 ~/wvkbd-p25t /usr/local/bin/"
