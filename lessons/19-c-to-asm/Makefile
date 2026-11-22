# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Lesson 19: read gcc -O0/-O2 output and mix C99 with hand-written assembly.

NASM := nasm
CC := gcc
OBJDUMP := objdump
OUT := build
CFLAGS := -std=c99 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Werror -pedantic
CFLAGS += -g -O0
INTEL := -masm=intel
CLEAN_S := -fno-asynchronous-unwind-tables -g0

.PHONY: build test leaks clean

build: $(OUT)/mixed $(OUT)/calc_O0.s $(OUT)/calc_O2.s $(OUT)/calc_Os.s \
	$(OUT)/calc_O0.o $(OUT)/calc_O2.o

$(OUT)/%.o: %.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(OUT)/mixed: main.c calc.c $(OUT)/funcs.o
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -o $@ $^

$(OUT)/calc_O0.s: calc.c
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -S $(INTEL) $(CLEAN_S) -o $@ $<

$(OUT)/calc_O2.s: calc.c
	$(CC) $(CFLAGS) -O2 -S $(INTEL) $(CLEAN_S) -o $@ $<

$(OUT)/calc_Os.s: calc.c
	$(CC) $(CFLAGS) -Os -S $(INTEL) $(CLEAN_S) -o $@ $<

$(OUT)/calc_O0.o: calc.c
	$(CC) $(CFLAGS) -c -o $@ $<

$(OUT)/calc_O2.o: calc.c
	$(CC) $(CFLAGS) -O2 -c -o $@ $<

test: build
	@set -eu; \
		./$(OUT)/mixed >$(OUT)/mixed.out; \
		grep -q '^clamp(-5, 0, 10) = 0$$' $(OUT)/mixed.out; \
		grep -q '^clamp(15, 0, 10) = 10$$' $(OUT)/mixed.out; \
		grep -q '^sum asm: 36$$' $(OUT)/mixed.out; \
		grep -q '^sum c:   36$$' $(OUT)/mixed.out; \
		grep -q '^sum asm: -6$$' $(OUT)/mixed.out; \
		grep -q '^copy: ok$$' $(OUT)/mixed.out; \
		grep -q '^mixed: ok$$' $(OUT)/mixed.out; \
		grep -q 'cdqe' $(OUT)/calc_O0.s; \
		grep -q 'movsxd.*DWORD PTR' $(OUT)/calc_O2.s; \
		grep -q 'call.*"memcpy"@PLT' $(OUT)/calc_O0.s; \
		grep -q 'jmp.*"memcpy"@PLT' $(OUT)/calc_O2.s; \
		grep -q 'rep movsb' $(OUT)/calc_Os.s; \
		$(OBJDUMP) -d -M intel $(OUT)/calc_O2.o | grep -q 'movsxd'; \
		echo "19-c-to-asm: gcc -O0/-O2 output and C99/asm mix OK"

leaks:
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -O1 -fsanitize=address,undefined -fno-omit-frame-pointer \
		-o $(OUT)/mixed_asan main.c calc.c $(OUT)/funcs.o
	@set -eu; \
		./$(OUT)/mixed_asan | grep -q '^mixed: ok$$'; \
		echo "19-c-to-asm: ASan/UBSan clean"

clean:
	rm -rf $(OUT)
