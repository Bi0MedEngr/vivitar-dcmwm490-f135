# SPDX-License-Identifier: MIT
# usage: make_ramfel.py your_flash_dump.bin ramfel.bin
"""Stock boot0 -> SD card version: sets up RAM from its own header, skips all flash access, then enters USB recovery (FEL)."""
import struct,sys,hashlib
d=bytearray(open(sys.argv[1],'rb').read()[:0xc000]); B=0x20000
if hashlib.sha256(d).hexdigest()!='7d6b9bc68595f8af732e8ecf1a6b0ee69bd28a7ce56a2a8375046f9c18607808':
    sys.exit('Different boot0 build: the patch addresses do not apply. Find the new ones first (docs/ram-and-fel.md).')
def jal(at,to,rd):
    o=to-at; assert -(1<<20)<=o<(1<<20) and o%2==0
    return ((o>>20&1)<<31)|((o>>1&0x3ff)<<21)|((o>>11&1)<<20)|((o>>12&0xff)<<12)|(rd<<7)|0x6f
for at,old,new in ((0x28b3e,jal(0x28b3e,0x20e3a,1),0x13),
                   (0x28b42,jal(0x28b42,0x20e2c,1),jal(0x28b42,0x20e22,1)),
                   (0x28b7c,jal(0x28b7c,0x20ddc,1),jal(0x28b7c,0x28ac0,0))):
    assert struct.unpack_from('<I',d,at-B)[0]==old,hex(at)
    struct.pack_into('<I',d,at-B,new)
struct.pack_into('<I',d,12,0x5F0A6C39)
struct.pack_into('<I',d,12,sum(struct.unpack(f'<{len(d)//4}I',d))&0xffffffff)
open(sys.argv[2],'wb').write(d)
