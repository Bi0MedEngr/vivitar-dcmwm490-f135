#!/bin/bash
# RAM check over USB recovery mode. Writes only to RAM.
X=${XFEL:-xfel}; T=$(mktemp -d); run(){ perl -e 'alarm 25; exec @ARGV' "$X" "$@"; }
run version || exit 1
A="0x40000000 0x41000000 0x42000000 0x43f80000 0x44000000 0x46000000 0x47f80000"
for a in $A; do head -c 262144 /dev/urandom > $T/$a.bin; run write $a $T/$a.bin >/dev/null || echo "write $a failed"; done
bad=0
for a in $A; do run read $a 262144 $T/$a.out >/dev/null; if cmp -s $T/$a.bin $T/$a.out; then echo "ok   $a"; else echo "BAD  $a"; bad=1; fi; done
[ $bad = 0 ] && echo "RAM PASS: 7 blocks across 128 MB hold different data at once" || echo "RAM FAIL"
rm -rf $T
