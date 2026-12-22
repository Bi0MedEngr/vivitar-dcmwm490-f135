typedef unsigned int u32; typedef unsigned long u64;
#define R(a) (*(volatile u32 *)(unsigned long)(a))
__asm__(
".option push\n.option norvc\n.section .text._start,\"ax\",@progbits\n.global _start\n_start:\n"
"  jal x0, _reset\n"
"  .ascii \"eGON.BT0\"\n"
"  .word 0x5F0A6C39\n  .word 0x4000\n  .word 0x30\n"
"  .ascii \"3000\"\n  .word 0x20000\n  .word 0x20000\n  .word 0\n  .word 0\n  .ascii \"4.0\\0\"\n"
".section .text._reset,\"ax\",@progbits\n.global _reset\n_reset:\n  li sp, 0x28000\n  tail main\n.option pop\n");

#define PIO      0x02000000   /* port n at n*0x30; PA0 = backlight PWM pin */
#define PA_CFG0  (PIO + 0x00)
#define PA_DAT   (PIO + 0x10)
#define CPU_AXI  0x02001D00
#define AHB_CFG  0x02001510
#define APB1_CFG 0x02001520
#define USB_BGR  0x02001A8C

static u64 now(void) { u64 t; __asm__ volatile("rdtime %0" : "=r"(t)); return t; }

/* 24 MHz timer, with a loop limit so a stopped timer cannot hang us */
static void ms(u32 n) {
    u64 t0 = now();
    for (u32 i = 0; i < n * 4000u; i++)
        if (now() - t0 >= (u64)n * 24000u) break;
}

void main(void) {
    R(CPU_AXI) = 0x0301;
    u32 cfg = R(PA_CFG0);
    R(PA_CFG0) = (cfg & ~0xFu) | 1u;
    for (int i = 0; i < 12; i++) {
        R(PA_DAT) |= 1u;  ms(500);
        R(PA_DAT) &= ~1u; ms(500);
    }
    R(PA_DAT) |= 1u;
    R(AHB_CFG)  &= ~((3u << 24) | (3u << 8) | 3u);
    R(APB1_CFG) &= ~((3u << 24) | (3u << 8) | 3u);
    R(USB_BGR) |= 1u << 16; ms(1);
    R(USB_BGR) |= 1u;       ms(10);
    ((void (*)(void))0x20)();
    for (;;) ;
}
