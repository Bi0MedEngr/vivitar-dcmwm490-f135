# Display

## Confirmed

- Video PLL `0x02001040`, TCON clock `0x02001b60` and the TCON LCD at `0x05461000` work with the D1/F133 sequence and this panel's timing.
- TCON source select = 1 (`0x05461040` = `0x808001e1`) shows the built-in color bars on the panel. That proves pins, timing and backlight.
- Our own 1024x600 ARGB8888 picture shows on the panel through mixer channel 0, from a cold start, with none of the stock firmware running.

## The mixer is not the D1's

`0x05000000` holds a version, not clock gates:

| Address | Value | Meaning |
|---|---|---|
| `0x05000000` | `0x02110100` | version, 2.1.1 |
| `0x05000004` | `0x20240331` | date |
| `0x05000008` | `0x0000022b` | IP configuration |
| `0x05000028` | `0x00000030` | mixer to TCON routing |

D1/F133 code writes to `0x05100000`-`0x05103000` have no effect until core 0 is released, and the blender is somewhere else. Result: backlight on, blank screen.

## Layout used in `lcd_de21x.c`

From Allwinner's `lowlevel_v21x/de21x` driver. The stock firmware uses the same `0x1C0000` and channel spacing.

| Offset from `0x05000000` | Block |
|---|---|
| `0x10` bit 0 | core 0 reset |
| `0x14` bit 0 | core 0 enable |
| `0x18` bit 0 | memory clock |
| `0x1c` bit 0 | core 0 global clock |
| `0x28` bits 0-1 | mixer 0 to TCON |
| `0x100`, `0x104`, `0x108` | mixer enable, status, size |
| `0x100000 + n * 0x20000` | channel n: layers at +`0x1000`, scaler at +`0x4000` |
| `0x1C0000` | output: blender at +`0x1000`, gamma at +`0x9000` |

Layer and blender registers are the same as in DE2, and plain direct writes work. Channel 0 is a video-type channel: for RGB, set bit 15 of the layer control (`0xff008003` = ARGB8888, alpha 255, on). Its picture address is at +`0x18` and its window size at +`0xe8`.

## Channels

Only channels 0 and 1 hold written values; 2 to 5 read back as 0. **Use channel 0 alone.** With channel 1 also set up as a UI layer on blender pipe 1, the mixer stalls and the panel is blank. The reason is not known, and channel 1 on its own has not been tried.

The register queue (RCQ) that Allwinner's driver uses also works, but isn't needed.

## Is the mixer running?

`0x05000104` bits 16-28 are a line counter. If it changes between reads, the mixer is running. If it stays at 0, it has stalled. `lcd_test.sh` checks this for you.

When you change a program and run it again in the same FEL session, load it at a **new address**. The instruction cache is not flushed, so the old program can run instead.
