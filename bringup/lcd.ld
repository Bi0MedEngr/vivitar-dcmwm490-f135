ENTRY(_start)
SECTIONS { . = 0x40800000; .text : { *(.text._start) *(.text .text.* .rodata .rodata.*) } }
