#!/bin/bash
# SPDX-License-Identifier: MIT
# After ram_up.sh passes: load a picture and start the panel. usage: lcd_test.sh [image.raw]
cd "$(dirname "$0")"; x(){ perl -e 'alarm 25; exec @ARGV' "${XFEL:-xfel}" "$@"; }; die(){ echo "STOP: $1"; exit 1; }
IMG=${1:-testcard.raw}; [ -s lcd_de21x.bin ] && [ -s "$IMG" ] || die "missing files"; x version || die "not connected"
T=$(mktemp -d); trap 'rm -rf $T' EXIT
t=$(date +%s); x write 0x43c00000 "$IMG" >/dev/null || die "picture"; echo "picture sent in $(( $(date +%s)-t )) s"
x write 0x40800000 lcd_de21x.bin >/dev/null || die "load"; n=$(wc -c < lcd_de21x.bin); x read 0x40800000 $n $T/v >/dev/null; cmp -s $T/v lcd_de21x.bin || die "program did not load correctly"
x exec 0x40800000 || die "exec"; sleep 0.5; x version >/dev/null || die "no answer after"

line(){ local v; v=$(x read32 0x05000104 | tr -d '\r\n'); echo $(( (v >> 16) & 0x1fff )); }
L=""; for i in 1 2 3 4 5 6; do L="$L $(line)"; done
echo "mixer line counter:$L"
[ "$(echo $L | tr ' ' '\n' | sort -u | wc -l)" -gt 1 ] && echo "MIXER RUNNING: look for the test card" || echo "MIXER STALLED: expect a blank screen"
