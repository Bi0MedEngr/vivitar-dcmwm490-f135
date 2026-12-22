/* SPDX-License-Identifier: BSD-2-Clause */
/*
 * Bare-metal picture test, 1024x600 RGB panel, Allwinner F135/H135 (sun251iw1).
 * Runs from USB recovery mode (FEL) once RAM is up. Shows the ARGB8888 image at FB.
 * TCON/PWM/pin sequence adapted from hz-b500-splash.c (BSD-2-Clause) in
 * github.com/Gamadril/hz-b500-buildroot, with this board's panel values.
 * Mixer register layout (display engine 2.1) from Allwinner's lowlevel_v21x driver.
 * STATUS: panel timing confirmed with the TCON color bars. Mixer part NOT yet confirmed.
 */
typedef unsigned int u32; typedef unsigned long u64;
static u32 rd(u64 a){ return *(volatile u32*)a; }
static void wr(u64 a,u32 v){ *(volatile u32*)a=v; __asm__ volatile("fence"); }
static void up(u64 a,u32 m,u32 v){ wr(a,(rd(a)&~m)|v); }
static void us(u32 n){ u64 t0,t; __asm__ volatile("rdtime %0":"=r"(t0)); for(u32 i=0;i<n*40;i++){ __asm__ volatile("rdtime %0":"=r"(t)); if(t-t0>=n*24ul) break; } }
#define CCU 0x02001000UL
#define PIO 0x02000000UL
#define PWM 0x02000c00UL
#define DE  0x05000000UL
#define TOP 0x05460000UL
#define TC  0x05461000UL
#define FB  0x43c00000UL
#define BGR 0x10001u
#define X 1024u
#define Y 600u
#define HT 1344u
#define HBP 160u
#define HSPW 24u
#define VT 635u
#define VI_CHANNELS 1u
#define VBP 23u
#define MHZ 51u
__attribute__((section(".text._start"))) int _start(void){
  u32 i, size=((Y-1)<<16)|(X-1);
  up(PIO+0x10,1,0); up(PIO+0x00,0xf,1);                 /* PA0 backlight off */
  wr(CCU+0x40,(7u<<29)|((MHZ-1)<<8));
  for(i=0;i<1000 && !(rd(CCU+0x40)&(1u<<28));i++) us(10);
  if(i==1000) return 1;
  up(CCU+0x40,1u<<27,1u<<27);
  wr(CCU+0xb60,1u<<31); up(CCU+0xabc,BGR,BGR); up(CCU+0xb7c,BGR,BGR); up(CCU+0x7ac,BGR,BGR); us(10);
  up(TOP,(1u<<8)|(1u<<15),0);
  wr(TC+0x00,0); wr(TC+0x04,0); wr(TC+0x8c,0x0fffffff);
  wr(TC+0x40,(1u<<23)|(30u<<4)); wr(TC+0x44,6);
  wr(TC+0x48,((X-1)<<16)|(Y-1)); wr(TC+0x4c,((HT-1)<<16)|(HBP-1)); wr(TC+0x50,((VT*2)<<16)|(VBP-1));
  wr(TC+0x54,(HSPW-1)<<16);
  wr(TC+0x58,0); wr(TC+0x88,0); wr(TC+0x84,0); wr(TC+0x100,0); wr(TC+0x180,0); wr(TC+0x1f0,((MHZ*15)<<16)|3);
  for(i=0x14;i<=0x28;i+=4) wr(TC+i,0x11111111);
  wr(TC+0x2c,0x01010000); wr(TC+0x30,0x15151111); wr(TC+0x34,0x57575555); wr(TC+0x38,0x7f7f7777); wr(TC+0x10,1u<<31);
  wr(PIO+0x90,0x22222222); wr(PIO+0x94,0x22222222); up(PIO+0x98,0xffffff,0x222222);
  wr(PIO+0xa4,0x22222222); wr(PIO+0xa8,0x22222222); up(PIO+0xac,0xffffff,0x222222);
  wr(PIO+0xb4,0); up(PIO+0xb8,0xfff,0);
  wr(TC+0x00,1u<<31); wr(TC+0x8c,0); wr(TC+0x44,(0xfu<<28)|6); up(TC+0x40,1u<<31,1u<<31);
  wr(CCU+0x600,(1u<<31)|(1u<<24)|3); up(CCU+0x60c,1u<<16,0); up(CCU+0x60c,BGR,BGR); us(10);
  /* Mixer DE 2.1 (version 0x0211): layout from Allwinner's de21x driver */
  up(DE+0x10,1,1); up(DE+0x14,1,1); wr(DE+0x18,1); us(10);          /* core 0 reset, clock, memory clock */
  up(DE+0x28,3,0);                                                  /* mixer 0 -> LCD */
  up(DE+0x100,1,1); up(DE+0x1c,1,1); wr(DE+0x108,size);
  u32 found=0;
  for(u32 c=0;c<6;c++){                                             /* which channels exist? */
    u64 o=DE+0x101000+c*0x20000ul; wr(o+4,size); if(rd(o+4)==size) found|=1u<<c; wr(o+4,0); }
  for(u32 c=0;c<6;c++) if(found&(1u<<c)){
    u64 o=DE+0x101000+c*0x20000ul;
    for(i=0;i<0xf0;i+=4) wr(o+i,0);
    if(c<VI_CHANNELS){ wr(o+4,size); wr(o+0xc,X*4); wr(o+0x18,FB); wr(o+0xe8,size); wr(o,0xff008003); }
    else { wr(o+4,size); wr(o+0xc,X*4); wr(o+0x10,FB); wr(o+0x88,size); wr(o,0xff000003); }
    wr(o+0x3000,0);                                                 /* scaler off */
  }
  u64 B=DE+0x1c1000; u32 n=0,en=1,rt=0;
  for(u32 c=0;c<6;c++) if(found&(1u<<c)){ en|=1u<<(8+n); rt|=n<<(4*n); wr(B+0x10*n+4,0xff00a000); wr(B+0x10*n+8,size); wr(B+0x10*n+0xc,0); n++; }
  wr(B+0x80,rt); wr(B+0x84,0); wr(B+0x88,0xff00a000); wr(B+0x8c,size);
  for(i=0;i<5;i++) wr(B+0x90+4*i,0x03010301);
  wr(B+0xb0,0); wr(B+0xfc,0); wr(B,en);
  wr(0x40900000,found); wr(0x40900004,n);
  up(TOP+0x1c,3,0); up(TC+0x40,7,0);
  /* PWM7 on PD22 = panel VCOM: 10 kHz, 40% as in the stock settings */
  up(PWM+0x80,1u<<7,0); up(PWM+0x2c,(3u<<7)|0xf,0); up(PWM+0x40,1u<<7,1u<<7);
  wr(PWM+0x1e0,1u<<8); wr(PWM+0x1e4,(2399u<<16)|960u);
  up(PIO+0x98,0xfu<<24,5u<<24); up(PIO+0xac,0xfu<<24,0); up(PWM+0x80,1u<<7,1u<<7);
  us(50000);
  up(PIO+0x10,1,1);                                     /* backlight on */
  return 0;
}
