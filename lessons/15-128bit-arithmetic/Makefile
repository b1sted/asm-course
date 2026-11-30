# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Lesson 15: 128-bit arithmetic, mul/div through RDX:RAX and the #DE exception.

NASM := nasm
LD := ld
CC := gcc
GDB := gdb
OUT := build
CFLAGS := -std=c99 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Werror -pedantic
CFLAGS += -g -O0
GDBFLAGS := -q --nx -batch -ex 'set debuginfod enabled off' \
	-ex 'set pagination off'

.PHONY: build test leaks clean

build: $(OUT)/div64 $(OUT)/divbug

$(OUT)/%.o: %.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(OUT)/div64: div64.c $(OUT)/mul128.o
	$(CC) $(CFLAGS) -o $@ div64.c $(OUT)/mul128.o

$(OUT)/divbug: $(OUT)/divbug.o
	$(LD) -o $@ $<

test: build
	@set -eu; \
		./$(OUT)/div64 >$(OUT)/div64.out; \
		grep -q '^mul max\*2: hi = 0x1, lo = 0xfffffffffffffffe$$' \
			$(OUT)/div64.out; \
		grep -q '^mul max\*max: hi = 0xfffffffffffffffe, lo = 0x1$$' \
			$(OUT)/div64.out; \
		grep -q '^divmod 2^64 / 10: q = 1844674407370955161, rem = 6$$' \
			$(OUT)/div64.out; \
		grep -q '^div64: 10 checks OK$$' $(OUT)/div64.out; \
		code=0; ./$(OUT)/divbug ok || code=$$?; test "$$code" -eq 14; \
		code=0; ./$(OUT)/divbug dirty || code=$$?; test "$$code" -eq 136; \
		code=0; ./$(OUT)/divbug min || code=$$?; test "$$code" -eq 136; \
		$(GDB) $(GDBFLAGS) -ex 'set args dirty' -ex run \
			-ex 'print (unsigned long)$$rdx' -ex 'x/i $$rip' \
			$(OUT)/divbug | grep -q 'SIGFPE'; \
		$(GDB) $(GDBFLAGS) -ex 'set args min' -ex run \
			-ex 'print/d $$rax' -ex 'print/d $$rcx' -ex 'x/i $$rip' \
			$(OUT)/divbug | grep -q 'SIGFPE'; \
		$(GDB) $(GDBFLAGS) -ex 'break asm_mul_u64' -ex run -ex nexti \
			-ex nexti -ex nexti -ex 'print/x $$rdx' -ex 'print/x $$rax' \
			$(OUT)/div64 | grep -q '$$1 = 0x1'; \
		echo "15-128bit-arithmetic: RDX:RAX, mul/div and #DE OK"

leaks:
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -O1 -fsanitize=address,undefined -fno-omit-frame-pointer \
		-o $(OUT)/div64_asan div64.c $(OUT)/mul128.o
	@set -eu; \
		./$(OUT)/div64_asan | grep -q '^div64: 10 checks OK'; \
		echo "15-128bit-arithmetic: ASan/UBSan clean"

clean:
	rm -rf $(OUT)
