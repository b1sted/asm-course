# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Lesson 14: strings and numbers — strlen, itoa and the signed-char trap.

NASM := nasm
CC := gcc
GDB := gdb
OUT := build
CFLAGS := -std=c99 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Werror -pedantic
CFLAGS += -g -O0
GDBFLAGS := -q --nx -batch -ex 'set debuginfod enabled off' \
	-ex 'set pagination off'

.PHONY: build test leaks clean

build: $(OUT)/strnum $(OUT)/ub_signed_char_bad

$(OUT)/%.o: %.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(OUT)/strnum: main.c $(OUT)/strlen.o $(OUT)/itoa.o $(OUT)/atoi.o
	$(CC) $(CFLAGS) -o $@ main.c $(OUT)/strlen.o $(OUT)/itoa.o $(OUT)/atoi.o

$(OUT)/ub_signed_char_bad: ub_signed_char_bad.c
	@mkdir -p $(OUT)
	$(CC) -std=gnu99 -O2 -g -o $@ $<

test: build
	@set -eu; \
		./$(OUT)/strnum >$(OUT)/strnum.out; \
		grep -q '^strlen: 4 samples OK, "hello" = 5$$' $(OUT)/strnum.out; \
		grep -q '^itoa: 7 values OK, INT64_MIN = -9223372036854775808$$' \
			$(OUT)/strnum.out; \
		grep -q '^atoi: 5 strings OK, "-1234567890" = -1234567890$$' $(OUT)/strnum.out; \
		code=0; ./$(OUT)/ub_signed_char_bad >$(OUT)/ub.out || code=$$?; \
		test "$$code" -eq 139; \
		grep -q '^key\[0\] = -61, value = -126, slot = -14$$' $(OUT)/ub.out; \
		$(GDB) $(GDBFLAGS) -ex run \
			-ex 'print value' -ex 'print slot' $(OUT)/ub_signed_char_bad \
			| grep -q '$$2 = -14'; \
		$(GDB) $(GDBFLAGS) -ex run $(OUT)/ub_signed_char_bad \
			| grep -q 'SIGSEGV'; \
		echo "14-strings-numbers: strlen, itoa and negative index OK"

leaks:
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -O1 -fsanitize=address,undefined -fno-omit-frame-pointer \
		-o $(OUT)/strnum_asan main.c $(OUT)/strlen.o $(OUT)/itoa.o $(OUT)/atoi.o
	@set -eu; \
		./$(OUT)/strnum_asan | grep -q '^itoa: 7 values OK'; \
		echo "14-strings-numbers: ASan/UBSan clean"

clean:
	rm -rf $(OUT)
