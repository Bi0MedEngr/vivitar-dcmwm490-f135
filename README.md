# Vivitar DCMWM490 (Allwinner F135 / H135, sun251iw1): running your own code

Notes and small tools for turning the **Vivitar DCMWM490-BLK** wireless CarPlay / Android Auto screen into a general-purpose 1024x600 display. The board is marked **F15_V11_0626**, and the same board or chip may be in other brands' screens.

It boots our unsigned code from a microSD card. **Nothing here writes the screen's internal flash.** Take the card out and it starts normally.

![Main board](photos/F15_V11_0626_overview.jpg)

## Status (2026-12-22)

| Step | State |
|---|---|
| Boots unsigned code from microSD, ahead of the internal flash | **Works** |
| USB recovery mode (FEL) with [xfel](https://github.com/xboot/xfel) | **Works** (`1f3a:efe8`, ID `0x00192100`) |
| 128 MB DDR3 usable from FEL | **Works** (7 test blocks across the whole range) |
| Backlight, panel pins, 1024x600 timing | **Works** (display controller's built-in color bars, seen on the panel) |
| Our own picture through the mixer (display engine 2.1) | **Works**, from a cold start (`lcd_de21x.c`) |
| Linux | Not started on hardware |
| Touch, Wi-Fi, Bluetooth, audio | Not started |

**Help wanted:** see [Open problems](#open-problems). Issues and pull requests are welcome, including "I have this board in a different product".

## Key facts

| | |
|---|---|
| SoC | Marked **Allwinner F135** (`F135 MX-XXX R8203BA 2141J`). Reports as **H135**, ID `0x00192100`. Vendor code calls it **sun251iw1**. RISC-V, listed as one XuanTie C906 core |
| RAM | Winbond W631GG6KB-15, 128 MB DDR3, 16-bit |
| Flash | HCT 25FQ128GSSIG, 16 MB SPI NOR, 3.3 V, answers as Boya 25Q128AS (JEDEC `68 4018`) |
| Wi-Fi | AICSemi **AIC8800D40L** on SDIO |
| Bluetooth audio | Bluetrum "AB" `PDaA15E2F`, seen as BLE `LE-Remoter` |
| Panel | 1024x600 parallel RGB, 150 x 94 mm |
| Touch | GT911-type, I2C address `0x5d` |
| Stock OS | Allwinner **Melis** RTOS (not Linux, not Android), machine `f135-evb` |

It is **not** the F133/D1s (ID `0x00185900`). Much of the register map is the same, but the mixer is a different generation, so D1/F133 display code gives a blank screen.

## Quick start

You need the screen, a spare microSD card, a USB data cable, [xfel](https://github.com/xboot/xfel), `zig`, `llvm-objcopy`, Python 3 with Pillow, and **a dump of your own flash** for the RAM step. This repo contains no vendor firmware.

1. **Back up your flash first.** Board unpowered, 3.3 V programmer (we used a CH341A and clip). Read it twice and compare.
2. **Build:**
   ```
   cd bringup
   make DUMP=/path/to/your_16MiB_dump.bin
   ```
   `make` on its own builds only the parts that need no dump. `make_ramfel.py` stops if your boot0 is a different build from ours.
3. **Prove SD boot.** Write `blink.bin` to the card at byte offset 8192. The backlight blinks 12 times, then the screen appears on USB.
4. **RAM.** Write `ramfel.bin` to the card the same way, start the screen (it stays dark), then run:
   ```
   ./ram_up.sh
   ```
5. **Panel:** shows a test card.
   ```
   ./lcd_test.sh
   ```
   Pass your own picture as raw 1024x600 ARGB8888 (bytes B, G, R, A): `./lcd_test.sh picture.raw`

`write_card.sh` writes the card on macOS and refuses internal disks, a wrong size, or a card whose first partition starts too early. On Linux: `dd if=blink.bin of=/dev/sdX bs=8192 seek=1 conv=fsync`. **Check the device name: `dd` will overwrite whatever you point it at.** The first partition must start at 1 MiB or later.

## Safety

- xfel can also write SPI flash. Don't use its `spinor write` or `spinor erase` commands here.
- `ramfel.bin` is your own boot0 with three instructions changed so it skips the flash. We followed its calls and found no path to the SPI controller, but a few indirect jumps were not traced. Keep a backup.
- **Don't post your flash dump.** It holds your phone's CarPlay pairing data (`default.keychain`) and the unit's addresses, as well as vendor code.

## Documentation

- [docs/hardware.md](docs/hardware.md): chips, pins, panel timing, flash layout
- [docs/ram-and-fel.md](docs/ram-and-fel.md): SD boot, FEL, the RAM fix, RAM settings
- [docs/display.md](docs/display.md): panel, mixer registers, what works and what doesn't

## Open problems

1. **Second mixer channel.** Channel 0 works. Setting up channel 1 as a UI layer as well stalls the mixer. Why?
2. **Linux.** Mainline has the D1/F133. What does sun251iw1 need changed (clocks, pins, display)?
3. **RAM without the vendor boot0**, so no flash dump is needed. The settings are in [docs/ram-and-fel.md](docs/ram-and-fel.md).
4. **Wi-Fi.** AIC8800D40L on SDIO with a Linux driver on this chip.
5. **Serial console.** UART0 shares pins with the microSD slot. Is there another usable one?

## Credits

- [xboot/xfel](https://github.com/xboot/xfel): FEL tool that already knows the H135
- [Gamadril/hz-b500-buildroot](https://github.com/Gamadril/hz-b500-buildroot) and [d1s-melis-tools](https://github.com/Gamadril/d1s-melis-tools): Linux and Melis tools for the similar F133 HZ-B500. Our panel start-up sequence is adapted from its BSD-2-Clause boot splash
- [f-io/LIVI](https://github.com/f-io/LIVI): Linux on an F133-B screen with the same AIC8800D40L
- [radxa/allwinner-bsp](https://github.com/radxa/allwinner-bsp) (`lowlevel_v21x`) and [chainsx/linux-sun55iw6-vendor](https://github.com/chainsx/linux-sun55iw6-vendor) (`ccu-sun251iw1`, `pinctrl-sun251iw1`): Allwinner's published driver source

## License

MIT, except `bringup/lcd_de21x.c`, which is BSD-2-Clause. See [LICENSE](LICENSE).

Not affiliated with Vivitar, Allwinner, Apple or Google. Product names are used only to identify the hardware. Work on hardware you own, at your own risk.

<sub>Search terms: Vivitar DCMWM490, DCMWM490-BLK, F15_V11_0626, F15 V11 0626, Allwinner F135, Allwinner H135, sun251iw1, sun251i, 0x00192100, f135-evb, C906 RISC-V, Melis RTOS, FEL 1f3a:efe8, eGON.BT0, HCT 25FQ128GSSIG, Boya 25Q128AS, W631GG6KB, AIC8800D40L, Bluetrum AB, LE-Remoter, MDcarlink, wireless CarPlay screen hack, Android Auto portable screen firmware, custom firmware, Linux.</sub>
