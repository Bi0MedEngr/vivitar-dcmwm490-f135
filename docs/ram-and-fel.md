# SD boot, FEL and RAM

## SD boot

- The boot ROM looks for `eGON.BT0` at byte 8192 of the card, before the internal flash. No signature is needed.
- Load address `0x20000`. Length is a multiple of `0x4000`. Checksum seed `0x5F0A6C39`. Same format as the D1/F133.

## FEL (USB recovery)

- Jumping to `0x20` in the boot ROM enters FEL. The bus clocks must be put back on 24 MHz first; `blink.c` shows the minimum.
- USB `1f3a:efe8`. `xfel version` prints `ID=0x00192100(H135) ... scratchpad=0x00038a00`.
- Reading `0x05010000` (display write-back block) while it is switched off hangs the bus. Unplug and restart to recover.
- Uploading over all of `0x20000`-`0x2c000`, or executing an address with nothing loaded, also hangs it.

## Getting RAM to work

`make_ramfel.py` patches three instructions in the stock boot0:

| Address | Stock | Patched |
|---|---|---|
| `0x28b3e` | `jal 0x20e3a` (load saved settings from flash) | `nop` |
| `0x28b42` | `jal 0x20e2c` | `jal 0x20e22` (use the settings in the header) |
| `0x28b7c` | `jal 0x20ddc` | `j 0x28ac0` (go to FEL after RAM setup) |

These addresses fit only a boot0 whose first `0xc000` bytes have this SHA-256:
`7d6b9bc68595f8af732e8ecf1a6b0ee69bd28a7ce56a2a8375046f9c18607808`

**The catch:** once in FEL, RAM reads back garbled, with one half of every 32-bit word duplicated. The RAM clock registers no longer hold the values used at setup:

| Register | In FEL | After setting RAM up again |
|---|---|---|
| PLL_DDR `0x02001010` | `0xf8002301` | `0xf8003100` (600 MHz) |
| DRAM clock `0x02001800` | `0xc3000003` | `0xc0000000` |

Restoring just those two registers is not enough. `stub.S` calls the stock RAM setup (`0x20f68`, settings at `0x20038`) a second time from inside FEL. After that it finds 128 MB with no bad words.

## RAM settings (`dram_para`)

32 words at `0x38` of boot0, in the field order xfel uses for DDR3:

| Field | Value | Field | Value |
|---|---|---|---|
| clk | 600 | tpr2 | `0x0008b061` |
| type | 3 (DDR3) | tpr3 | `0xb4787896` |
| zq | `0x007b7bb7` | tpr4 | `0` |
| odt_en | 1 | tpr5 | `0x48484848` |
| para1 | `0x000010d2` | tpr6 | `0x00000048` |
| para2 | `0` | tpr7 | `0x1621121e` |
| mr0 | `0x1c70` | tpr8, tpr9 | `0` |
| mr1 | `0x40` | tpr10 | `0x001d0000` |
| mr2 | `0x18` | tpr11 | `0x00450000` |
| mr3 | `0` | tpr12 | `0x00000022` |
| tpr0 | `0x004a2195` | tpr13 | `0x34040100` |
| tpr1 | `0x02423190` | reserved | 8 x `0` |
