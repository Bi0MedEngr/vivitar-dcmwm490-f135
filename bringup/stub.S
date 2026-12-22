# SPDX-License-Identifier: MIT
# Loaded at 0x23d00 over unused SPI flash code of the patched boot0, called from FEL.
# Addresses are for one boot0 build only: see docs/ram-and-fel.md
.option norvc
.global _start
_start:
  j probe                               # +0: CPU-only check of RAM as it is
  j reinit                              # +4: stock RAM setup again, then check
res: .word 0,0,0,0,0,0,0,0              # +8: stage,size,bad,first bad addr,read,-,-,-
params: .space 128                      # +40: clean copy of the RAM settings
.macro SAVE
  addi sp, sp, -192
  sd ra,0(sp); sd s0,8(sp); sd s1,16(sp); sd s2,24(sp); sd s3,32(sp); sd s4,40(sp); sd s5,48(sp); sd s6,56(sp)
  sd s7,64(sp); sd s8,72(sp); sd s9,80(sp); sd s10,88(sp); sd s11,96(sp); sd gp,104(sp); sd tp,112(sp)
  csrr t0, mstatus; sd t0,120(sp)
  csrr t0, mie;     sd t0,128(sp)
  csrr t0, 0x7c0;   sd t0,136(sp)
  csrw mie, zero
  li t0, 0x400000; csrs 0x7c0, t0
  la s2, res
.endm
.macro RESTORE
  ld t0,136(sp); csrw 0x7c0, t0
  ld t0,128(sp); csrw mie, t0
  ld t0,120(sp); csrw mstatus, t0
  ld ra,0(sp); ld s0,8(sp); ld s1,16(sp); ld s2,24(sp); ld s3,32(sp); ld s4,40(sp); ld s5,48(sp); ld s6,56(sp)
  ld s7,64(sp); ld s8,72(sp); ld s9,80(sp); ld s10,88(sp); ld s11,96(sp); ld gp,104(sp); ld tp,112(sp)
  addi sp, sp, 192
  ret
.endm
check:                                  # 1 MB at each of 3 places; s2=res
  li t2, 0
  li t4, 0x40000000; li t5, 0x44000000; li t6, 0x47f00000
  mv a4, t4; mv a5, t5; mv a6, t6
  li t1, 0x100000
2: sw t4,0(t4); sw t5,0(t5); sw t6,0(t6); addi t4,t4,4; addi t5,t5,4; addi t6,t6,4; addi t1,t1,-4; bnez t1,2b
  fence
  li t1, 0x100000
3: lwu t3,0(a4); beq t3,a4,4f; beqz t2,6f
7: addi t2,t2,1
4: lwu t3,0(a5); beq t3,a5,5f; addi t2,t2,1
5: lwu t3,0(a6); beq t3,a6,8f; addi t2,t2,1
8: addi a4,a4,4; addi a5,a5,4; addi a6,a6,4; addi t1,t1,-4; bnez t1,3b
  sw t2, 8(s2)
  ret
6: sw a4,12(s2); sw t3,16(s2); j 7b
probe:
  SAVE
  li t0, 0x11; sw t0,0(s2)
  jal ra, check
  li t0, 0x33; sw t0,0(s2)
  RESTORE
reinit:
  SAVE
  li t0, 0x21; sw t0,0(s2)
  la t0, params; li t1, 0x20038; li t2, 128
1: lw t3,0(t0); sw t3,0(t1); addi t0,t0,4; addi t1,t1,4; addi t2,t2,-4; bnez t2,1b
  li t0, 0x2ba40; li t1, 0x2c53c
1: sw zero,0(t0); addi t0,t0,4; blt t0,t1,1b
  mv s0, sp
  li sp, 0x34000
  li a0, 0; li a1, 0x20038; li t0, 0x20f68
  jalr ra, t0
  mv sp, s0
  sw a0, 4(s2)
  li t0, 0x22; sw t0,0(s2)
  jal ra, check
  li t0, 0x33; sw t0,0(s2)
  RESTORE
