#!/bin/bash
# SPDX-License-Identifier: MIT
# After ram_up.sh passes: load a picture and start the panel. usage: lcd_test.sh [image.raw]
cd "$(dirname "$0")"; x(){ perl -e 'alarm 25; exec @ARGV' "${XFEL:-xfel}" "$@"; }; die(){ echo "STOP: $1"; exit 1; }
IMG=${1:-testcard.raw}; [ -s lcd_de21x.bin ] && [ -s "$IMG" ] || die "missing files"; x version || die "not connected"
T=$(mktemp -d); trap 'rm -rf $T' EXIT
t=$(date +%s); x write 0x43c00000 "$IMG" >/dev/null || die "picture"; echo "picture sent in $(( $(date +%s)-t )) s"
x write 0x40800000 lcd_de21x.bin >/dev/null || die "load"; n=$(wc -c < lcd_de21x.bin); x read 0x40800000 $n $T/v >/dev/null; cmp -s $T/v lcd_de21x.bin || die "program did not load correctly"
x exec 0x40800000 || die "exec"; sleep 0.5; x version >/dev/null || die "no answer after"

echo "channels $(x read32 0x40900000) count $(x read32 0x40900004) status $(x read32 0x05000104)"
for a in 10 14 18 1c 28 100 108; do printf "top %s=%s  " $a $(x read32 $(printf '0x%x' $((0x05000000+0x$a)))); done; echo
for c in 0 1 2 3 4 5; do o=$((0x05101000+c*0x20000)); echo "ch$c ctl $(x read32 $(printf '0x%x' $o)) size $(x read32 $(printf '0x%x' $((o+4))))"; done
for a in 00 08 80 8c 90; do printf "bld %s=%s  " $a $(x read32 0x051c10$a); done; echo; echo DONE
