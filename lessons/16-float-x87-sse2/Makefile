# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Lesson 16: IEEE 754, the x87 register stack and the flat SSE2 register file.

NASM := nasm
LD := ld
CC := gcc
GDB := gdb
OUT := build
CFLAGS := -std=c99 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Werror -pedantic
CFLAGS += -g -O0
ASMFLAGS := -O2 -S -masm=intel
GDBFLAGS := -q --nx -batch -ex 'set debuginfod enabled off' \
	-ex 'set pagination off'

.PHONY: build test leaks clean

build: $(OUT)/float_sse $(OUT)/x87_overflow $(OUT)/float_sse.s

$(OUT)/%.o: %.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(OUT)/float_sse: float_sse.c
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -o $@ float_sse.c

$(OUT)/float_sse.s: float_sse.c
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) $(ASMFLAGS) -o $@ float_sse.c

$(OUT)/x87_overflow: $(OUT)/x87_overflow.o
	$(LD) -o $@ $<

test: build
	@set -eu; \
		./$(OUT)/float_sse >$(OUT)/float_sse.out; \
		grep -q '^0.1 + 0.2 = 0.30000000000000004$$' \
			$(OUT)/float_sse.out; \
		grep -q '^0.3       = 0.29999999999999999$$' \
			$(OUT)/float_sse.out; \
		grep -q '^equal: false$$' $(OUT)/float_sse.out; \
		grep -q '^double 0.1: 0x3fb999999999999a$$' \
			$(OUT)/float_sse.out; \
		grep -q '^float  0.1: 0x3dcccccd$$' $(OUT)/float_sse.out; \
		grep -q '^qnan: 0x7ff8000000000000, qnan == qnan: false$$' \
			$(OUT)/float_sse.out; \
		grep -q 'addsd' $(OUT)/float_sse.s; \
		code=0; ./$(OUT)/x87_overflow || code=$$?; test "$$code" -eq 42; \
		$(GDB) $(GDBFLAGS) -ex 'break after_fld8' -ex run \
			-ex 'info float' -ex nexti -ex 'info float' \
			$(OUT)/x87_overflow >$(OUT)/x87_overflow.gdb; \
		grep -q 'Control Word:.*0x037f' $(OUT)/x87_overflow.gdb; \
		grep -q 'QNaN' $(OUT)/x87_overflow.gdb; \
		echo "16-float-x87-sse2: IEEE 754, x87 stack and SSE2 OK"

leaks:
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -O1 -fsanitize=address,undefined -fno-omit-frame-pointer \
		-o $(OUT)/float_sse_asan float_sse.c
	@set -eu; \
		./$(OUT)/float_sse_asan | grep -q '^equal: false$$'; \
		echo "16-float-x87-sse2: ASan/UBSan clean"

clean:
	rm -rf $(OUT)
