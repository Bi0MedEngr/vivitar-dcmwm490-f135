#!/bin/bash
# usage: write_card.sh diskN expected_bytes image   (writes image at 8 KiB, before the first partition)
set -euo pipefail
D=$1; WANT=$2; IMG=$3; P=/usr/sbin/diskutil
info=$($P info "$D")
echo "$info" | grep -q "($WANT Bytes)" || { echo "refused: size is not $WANT"; exit 1; }
echo "$info" | grep -Eq 'Device Location: +External' || { echo "refused: not external"; exit 1; }
echo "$info" | grep -Eq 'Removable Media: +Removable' || { echo "refused: not removable"; exit 1; }
off=$($P info "${D}s1" | sed -n 's/.*Partition Offset: *\([0-9]*\) Bytes.*/\1/p')
n=$(stat -f %z "$IMG"); [ -n "$off" ] && [ "$off" -ge $((8192+n)) ] || { echo "refused: first partition starts at '$off'"; exit 1; }
$P unmountDisk "$D"
dd if="/dev/r$D" of=/tmp/viv_gap_before.bin bs=8192 skip=1 count=$((n/8192)) 2>/dev/null
echo "replacing earlier contents of the unused gap"
dd if="$IMG" of="/dev/r$D" bs=8192 seek=1 2>&1; sync
dd if="/dev/r$D" bs=8192 skip=1 count=$((n/8192)) 2>/dev/null | cmp - "$IMG" && echo "verified on card"
rm -f /tmp/viv_gap_before.bin
$P eject "$D"
