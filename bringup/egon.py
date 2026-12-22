# SPDX-License-Identifier: MIT
"""Pad a raw program to 16 KiB and fill in the eGON.BT0 length and checksum. usage: egon.py in.raw out.bin"""
import sys,struct
d=bytearray(open(sys.argv[1],'rb').read()); d+=b'\0'*(-len(d)%0x4000)
assert d[4:12]==b'eGON.BT0'
struct.pack_into('<I',d,16,len(d)); struct.pack_into('<I',d,12,0x5F0A6C39)
struct.pack_into('<I',d,12,sum(struct.unpack(f'<{len(d)//4}I',d))&0xffffffff)
open(sys.argv[2],'wb').write(d)
