# make DUMP=/path/to/your/16MiB_flash_dump.bin     (blink.bin, lcd_de21x.bin and testcard.raw need no dump)
ZIG ?= zig
OBJCOPY ?= llvm-objcopy
DUMP ?=
CC = $(ZIG) cc -target riscv64-freestanding-none -mcpu=generic_rv64+m+a+c+zicsr+zifencei -nostdlib -Wl,--build-id=none
CF = -mcmodel=medany -Os -ffreestanding -fno-stack-protector -fno-sanitize=all -fno-unwind-tables -fno-asynchronous-unwind-tables

all: blink.bin lcd_de21x.bin testcard.raw $(if $(DUMP),ramfel.bin stub.bin)
blink.elf: blink.c link.ld
	$(CC) $(CF) -Wl,-T,link.ld -o $@ blink.c
blink.raw: blink.elf
	$(OBJCOPY) -O binary $< $@
blink.bin: blink.raw egon.py
	python3 egon.py $< $@
lcd_de21x.elf: lcd_de21x.c lcd.ld
	$(CC) $(CF) -Wl,-T,lcd.ld -o $@ lcd_de21x.c
lcd_de21x.bin: lcd_de21x.elf
	$(OBJCOPY) -O binary --only-section=.text $< $@
stub.elf: stub.S stub.ld
	$(CC) -Wl,-T,stub.ld -o $@ stub.S
stub.raw: stub.elf
	$(OBJCOPY) -O binary --only-section=.text $< $@
ramfel.bin: make_ramfel.py
	@test -n "$(DUMP)" || { echo "set DUMP=your flash dump"; exit 1; }
	python3 make_ramfel.py "$(DUMP)" $@
stub.bin: stub.raw ramfel.bin make_stub.py
	python3 make_stub.py stub.raw ramfel.bin $@
testcard.raw: make_testcard.py
	python3 make_testcard.py $@
clean:
	rm -f *.elf *.raw *.bin
.PHONY: all clean
.PRECIOUS: %.elf %.raw
