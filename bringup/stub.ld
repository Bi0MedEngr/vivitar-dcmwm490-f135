ENTRY(_start)
SECTIONS { . = 0x23d00; .text : { *(.text .text.*) } }
