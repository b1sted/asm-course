# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Урок 18: System V AMD64 ABI, функции с переменным числом аргументов и сборки с усиленной защитой.

NASM := nasm
CC := gcc
GDB := gdb
READELF := readelf
OBJDUMP := objdump
OUT := build
CFLAGS := -std=c99 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Werror -pedantic
CFLAGS += -g -O0
HARDEN := -fPIE -fstack-protector-strong
GDBFLAGS := -q --nx -batch -ex 'set debuginfod enabled off' \
	-ex 'set pagination off'

.PHONY: build test leaks clean

build: $(OUT)/sum8_test $(OUT)/abi_misalign $(OUT)/bad_printf \
	$(OUT)/sum8_test.pie.txt

$(OUT)/%.o: %.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(OUT)/sum8_test: sum8_test.c $(OUT)/sum8.o
	$(CC) $(CFLAGS) $(HARDEN) -pie -o $@ $^

$(OUT)/abi_misalign: $(OUT)/abi_misalign.o
	$(CC) -nostartfiles -pie -o $@ $<

$(OUT)/bad_printf: $(OUT)/bad_printf.o
	$(CC) -nostartfiles -pie -o $@ $<

$(OUT)/sum8_test.pie.txt: $(OUT)/sum8_test
	$(READELF) -W -h $< >$@

test: build
	@set -eu; \
		./$(OUT)/sum8_test >$(OUT)/sum8.out; \
		grep -q '^1\.\.8: got 36, want 36$$' $(OUT)/sum8.out; \
		grep -q '^stack-heavy: got 2199023255552, want 2199023255552$$' \
			$(OUT)/sum8.out; \
		grep -q '^asm_sum8: ok$$' $(OUT)/sum8.out; \
		grep -q 'Type:.*DYN' $(OUT)/sum8_test.pie.txt; \
		$(OBJDUMP) -d -M intel $(OUT)/sum8_test | grep -q 'fs:0x28'; \
		$(OBJDUMP) -d -M intel $(OUT)/sum8_test | grep -q '__stack_chk_fail'; \
		./$(OUT)/bad_printf >$(OUT)/bad_printf.out; \
		grep -q '^value = 0\.00$$' $(OUT)/bad_printf.out; \
		code=0; ./$(OUT)/abi_misalign || code=$$?; test "$$code" -eq 139; \
		$(GDB) $(GDBFLAGS) -ex run -ex 'x/i $$rip' -ex 'bt 3' \
			$(OUT)/abi_misalign >$(OUT)/abi_misalign.gdb 2>&1; \
		grep -q 'movaps' $(OUT)/abi_misalign.gdb; \
		grep -q 'SIGSEGV' $(OUT)/abi_misalign.gdb; \
		grep -q 'in _start () at abi_misalign.asm' $(OUT)/abi_misalign.gdb; \
		echo "18-system-v-abi: registers, stack args, alignment and canary OK"

leaks:
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) $(HARDEN) -O1 -fsanitize=address,undefined \
		-fno-omit-frame-pointer -o $(OUT)/sum8_test_asan sum8_test.c $(OUT)/sum8.o
	@set -eu; \
		./$(OUT)/sum8_test_asan | grep -q '^asm_sum8: ok$$'; \
		echo "18-system-v-abi: ASan/UBSan clean"

clean:
	rm -rf $(OUT)
