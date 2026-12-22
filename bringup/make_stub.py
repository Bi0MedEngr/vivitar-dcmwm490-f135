# SPDX-License-Identifier: MIT
"""Copy the RAM settings (32 words at 0x38 of boot0) into the stub. usage: make_stub.py stub.raw ramfel.bin stub.bin"""
import sys
b=bytearray(open(sys.argv[1],'rb').read()); r=open(sys.argv[2],'rb').read()
assert b[40:168]==bytes(128) and 0x23d00+len(b)<0x24600
b[40:168]=r[0x38:0xb8]; open(sys.argv[3],'wb').write(b)
