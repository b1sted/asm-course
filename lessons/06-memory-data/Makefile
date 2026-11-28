# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Урок 06: чтение .rodata, .data и .bss и проверка порядка байтов в памяти.

NASM := nasm
LD := ld
GDB := gdb
OUT := build
BINS := $(OUT)/mem_layout $(OUT)/data_10m $(OUT)/bss_10m

.PHONY: build test leaks clean

# Объектные файлы, создаваемые шаблонными правилами, — промежуточные:
# они сохраняются, чтобы `readelf -SW` работал после `make build`. `make clean`
# по-прежнему удаляет весь каталог build.
.PRECIOUS: $(OUT)/%.o

build: $(BINS)

$(OUT)/%.o: %.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(OUT)/%: $(OUT)/%.o
	$(LD) -o $@ $<

test: build
	@set -eu; \
		./$(OUT)/mem_layout > $(OUT)/mem_layout.out; \
		test "$$(cat $(OUT)/mem_layout.out)" = \
			"value32 = 0x11223344, value64 = 0x1122334455667788"; \
		test "$$(stat -c '%s' $(OUT)/data_10m)" -gt 10485760; \
		test "$$(stat -c '%s' $(OUT)/bss_10m)" -lt 1048576; \
		readelf -SW $(OUT)/data_10m | grep -q '\.data .*PROGBITS.*a00000'; \
		readelf -SW $(OUT)/bss_10m | grep -q '\.bss .*NOBITS.*a00000'; \
		$(GDB) -q --nx -batch $(OUT)/mem_layout \
			-ex 'set debuginfod enabled off' -ex 'set pagination off' \
			-ex 'break _start' -ex 'run' \
			-ex 'x/4xb &value32' | grep -q '0x44.*0x33.*0x22.*0x11'; \
		$(GDB) -q --nx -batch $(OUT)/mem_layout \
			-ex 'set debuginfod enabled off' -ex 'set pagination off' \
			-ex 'break _start' -ex 'run' \
			-ex 'x/8xb &value64' | grep -q '0x88.*0x77.*0x66.*0x55.*0x44.*0x33.*0x22.*0x11'; \
		$(GDB) -q --nx -batch $(OUT)/mem_layout \
			-ex 'set debuginfod enabled off' -ex 'set pagination off' \
			-ex 'break _start' -ex 'run' \
			-ex 'x/4xb &scratch' | grep -q '0x00.*0x00.*0x00.*0x00'; \
		$(GDB) -q --nx -batch $(OUT)/mem_layout \
			-ex 'set debuginfod enabled off' -ex 'set pagination off' \
			-ex 'break after_mem_rw' -ex 'run' \
			-ex 'x/4xb &scratch' | grep -q '0x45.*0x33.*0x22.*0x11'; \
		$(GDB) -q --nx -batch $(OUT)/mem_layout \
			-ex 'set debuginfod enabled off' -ex 'set pagination off' \
			-ex 'break after_mem_rw' -ex 'run' \
			-ex 'print/x $$eax' | grep -q '0x11223345'; \
		$(NASM) -f elf64 -g -F dwarf -o $(OUT)/bad_db.o bad_db.asm \
			2>$(OUT)/bad-db.err; \
		grep -q 'byte.*exceeds bounds' $(OUT)/bad-db.err; \
		objdump -s -j .data $(OUT)/bad_db.o | grep -q '^ 0000 44'; \
		$(NASM) -f elf64 -g -F dwarf -o $(OUT)/bad_bss.o bad_bss.asm \
			2>$(OUT)/bad-bss.err; \
		grep -q 'attempt to initialize memory in BSS' $(OUT)/bad-bss.err; \
		readelf -SW $(OUT)/bad_bss.o | grep -q '\.bss *NOBITS.*000001'; \
		$(NASM) -f elf64 -g -F dwarf -o $(OUT)/bad_partial.o bad_partial.asm; \
		$(LD) -o $(OUT)/bad_partial $(OUT)/bad_partial.o; \
		$(GDB) -q --nx -batch $(OUT)/bad_partial \
			-ex 'set debuginfod enabled off' -ex 'set pagination off' \
			-ex 'break _start' -ex 'run' -ex 'x/4xb &value32' -ex stepi \
			-ex 'x/4xb &value32' | grep -q '0x01.*0x33.*0x22.*0x11'; \
		echo "06-memory-data: section sizes, little-endian and traps OK"

leaks:
	@echo "06-memory-data: no C99 stands, nothing to sanitize"

clean:
	rm -rf $(OUT)
