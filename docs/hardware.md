# Hardware

Board silkscreen: **F15_V11_0626**. Photos: [overview](../photos/F15_V11_0626_overview.jpg), [flash and SoC](../photos/F15_V11_0626_flash_and_soc.jpg), [radios](../photos/F15_V11_0626_radios.jpg).

| Part | Marking | Notes |
|---|---|---|
| SoC | Allwinner F135 MX-XXX R8203BA 2141J | 24 MHz crystal |
| RAM | Winbond W631GG6KB-15 | DDR3, 1 Gbit x16 = 128 MB, run at 600 MHz |
| Flash | HCT 25FQ128GSSIG (last letters partly covered) | SPI NOR, 16 MB, wide SOIC-8. 3.3 V measured. JEDEC `68 4018`. Pin 1 is at the dot, beside the white triangle |
| Wi-Fi | AIC8800D40L | 40 MHz crystal, own antenna |
| Bluetooth audio | Bluetrum "AB" PDaA15E2F | 26 MHz crystal, own antenna |

## Pins and settings

Read from the stock `melis-config`. The backlight, LCD pins and LCD timing are confirmed on the panel; the rest are not tested yet.

| Function | Pins | Settings |
|---|---|---|
| LCD | PD0-PD21 | Parallel RGB, 1024x600, 51 MHz, ht 1344, hbp 160, hspw 24, vt 635, vbp 23, vspw 0, red/blue swap 1 |
| Backlight | PA0 | PWM1, 50 kHz. Plain GPIO high also works |
| VCOM | PD22 | PWM7, 10 kHz, 40% |
| Touch | PB4/PB5 (TWI1), INT PD21, reset PD20 | GT911-type, `0x5d`. INT and reset are also listed as LCD pins, so check this |
| microSD | PF0-PF5 (SDC0), detect PA1 | |
| Wi-Fi | PG0-PG5 (SDC1) | SDIO |
| UART0 | PF2 TX, PF4 RX | Shared with the microSD slot, so not usable while a card is in use |
| UART2 | PE6/PE7 | Use unknown |
| UART4 | PB2/PB3 | Use unknown |

## Stock flash layout

| Offset | Content |
|---|---|
| `0x000000` | boot0 (`eGON.BT0`, `0xc000` bytes) |
| `0x00c200` | GPT |
| `0x010000`, `0x020000` | env, env-redund |
| `0x030000` | bootA: compressed Melis kernel, `melis-config` at +`0x1f3000`, OpenSBI |
| `0x270000` | ROOTFS (MINFS) |
| `0xfa0000` | UDISK (FAT16), holds phone pairing data |

OS version seen: `1.0.18.2607312158`.

## Radios as shipped

- The Wi-Fi is off until CarPlay connects. It then starts a hotspot named `DIRECT-MDcarlink_xxxx` on 5 GHz (channel 149, WPA2).
- The stock driver also contains the code to join a network as a client. We found no evidence that the menus offer it.
- BLE `LE-Remoter`: battery service, `FF10` (`FFF1`) and `FF12` (`FF13` write, `FF14` notify, `FF15` read/write).
