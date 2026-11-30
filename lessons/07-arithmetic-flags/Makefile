# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Lesson 07: arithmetic, bit operations, and the ZF/SF/CF/OF flags.

NASM := nasm
LD := ld
GDB := gdb
OUT := build
BINS := $(OUT)/flags_lab $(OUT)/inc_cf $(OUT)/imm_trap $(OUT)/bitpack
GDBFLAGS := -q --nx -batch -ex 'set debuginfod enabled off' \
	-ex 'set pagination off'

.PHONY: build test leaks clean

build: $(BINS)

$(OUT)/%.o: %.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(OUT)/%: $(OUT)/%.o
	$(LD) -o $@ $<

test: build
	@set -eu; \
		./$(OUT)/flags_lab; \
		code=0; ./$(OUT)/inc_cf || code=$$?; test "$$code" -eq 1; \
		code=0; ./$(OUT)/imm_trap || code=$$?; test "$$code" -eq 16; \
		code=0; ./$(OUT)/bitpack || code=$$?; test "$$code" -eq 167; \
		for pair in after_u32_wrap=0x257 after_s32_overflow=0xa96 \
			after_u64_wrap=0x257 after_u8_wrap=0xa47 \
			after_sub_zero=0x246 after_sub_borrow=0x297 \
			after_cmp_equal=0x246 after_test_zero=0x246; do \
			label=$${pair%%=*}; want=$${pair#*=}; \
			$(GDB) $(GDBFLAGS) -ex "break $$label" -ex run \
				-ex 'info registers eflags' $(OUT)/flags_lab \
				| grep -q "$$want"; \
		done; \
		$(GDB) $(GDBFLAGS) -ex 'break after_inc' -ex run \
			-ex 'info registers eflags' $(OUT)/inc_cf | grep -q '0x256'; \
		$(GDB) $(GDBFLAGS) -ex 'break after_add' -ex run \
			-ex 'info registers eflags' $(OUT)/inc_cf | grep -q '0x257'; \
		$(GDB) $(GDBFLAGS) -ex 'break after_shl4' -ex run \
			-ex 'info registers eax' $(OUT)/imm_trap | grep -q '0x10 '; \
		$(GDB) $(GDBFLAGS) -ex 'break after_shl32' -ex run \
			-ex 'info registers ecx' $(OUT)/imm_trap | grep -q '0x1 '; \
		$(GDB) $(GDBFLAGS) -ex 'break after_shl64' -ex run \
			-ex 'info registers rdx' $(OUT)/imm_trap | grep -q '0x100000000'; \
		$(GDB) $(GDBFLAGS) -ex 'break after_unpack' -ex run \
			-ex 'info registers eax edx' $(OUT)/bitpack \
			| grep -q 'edx *0x7 '; \
		echo "07-arithmetic-flags: flag and shift invariants OK"

leaks:
	@echo "07-arithmetic-flags: no C99 stands, nothing to sanitize"

clean:
	rm -rf $(OUT)
