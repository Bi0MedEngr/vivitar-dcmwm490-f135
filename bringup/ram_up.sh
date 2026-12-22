#!/bin/bash
# SPDX-License-Identifier: MIT
# With the screen in FEL (booted from the ramfel.bin card): set up RAM again, then test it.
cd "$(dirname "$0")"; x(){ perl -e 'alarm 15; exec @ARGV' "${XFEL:-xfel}" "$@"; }; die(){ echo "STOP: $1"; exit 1; }
[ -s stub.bin ] || die "missing stub"; x version || die "not connected"
T=$(mktemp -d); trap 'rm -rf $T' EXIT
x read 0x20000 49152 $T/s >/dev/null || die "read"
python3 - $T/s ramfel.bin <<'P' || die "flash-code area is in use, not touching it"
import sys
a,b=(open(f,'rb').read() for f in sys.argv[1:]); r=[];
for i in range(0,len(b),64):
    if a[i:i+64]!=b[i:i+64]:
        if r and r[-1][1]==i: r[-1][1]=i+64
        else: r.append([i,i+64])
print('changed since load:',[f'{x+0x20000:#x}-{y+0x20000:#x}' for x,y in r])
sys.exit(any(x<0x4600 and y>0x3d00 for x,y in r))
P
echo "pll $(x read32 0x02001010) src $(x read32 0x02001800)"
n=$(wc -c < stub.bin); x write 0x23d00 stub.bin >/dev/null || die "load"
x read 0x23d00 $n $T/v >/dev/null; cmp -s $T/v stub.bin || die "stub did not load"
show(){ echo "$1: stage $(x read32 0x23d08) size $(x read32 0x23d0c) bad $(x read32 0x23d10) first $(x read32 0x23d14) read $(x read32 0x23d18)"; }
x exec 0x23d00 || die "exec probe"; sleep 0.5; show "RAM as it is  "
x exec 0x23d04 || die "exec reinit"; sleep 1.5; show "after re-setup"
echo "pll $(x read32 0x02001010) src $(x read32 0x02001800)"; ./ramtest.sh
