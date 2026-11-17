# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Lesson 08: conditional jumps, signed vs unsigned compare, for/while lowering.

NASM := nasm
LD := ld
GDB := gdb
OUT := build
BINS := $(OUT)/sum_loop $(OUT)/cmp_jg_ja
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
		code=0; ./$(OUT)/sum_loop || code=$$?; test "$$code" -eq 100; \
		code=0; ./$(OUT)/cmp_jg_ja || code=$$?; test "$$code" -eq 2; \
		$(GDB) $(GDBFLAGS) -ex 'break after_for' -ex run \
			-ex 'info registers eax' $(OUT)/sum_loop \
			| grep -q '0x2d '; \
		$(GDB) $(GDBFLAGS) -ex 'break after_while' -ex run \
			-ex 'info registers eax' $(OUT)/sum_loop \
			| grep -q '0x64 '; \
		$(GDB) $(GDBFLAGS) -ex 'break signed_end' -ex run \
			-ex 'info registers r8' $(OUT)/cmp_jg_ja \
			| grep -q '0x0 '; \
		$(GDB) $(GDBFLAGS) -ex 'break unsigned_taken' -ex run \
			-ex 'info registers r8 eflags' $(OUT)/cmp_jg_ja \
			| grep -q '0x282'; \
		objdump -d -M intel $(OUT)/sum_loop \
			| grep -qE '\beb [0-9a-f]{2}[[:space:]]+jmp'; \
		objdump -d -M intel $(OUT)/cmp_jg_ja \
			| grep -qE '\b7f 02[[:space:]]+jg'; \
		objdump -d -M intel $(OUT)/cmp_jg_ja \
			| grep -qE '\b77 02[[:space:]]+ja'; \
		! $(NASM) -f elf64 -o $(OUT)/far_jmp_bad.o far_jmp_bad.asm \
			2>$(OUT)/far-jmp.err; \
		grep -q 'short jump is out of range' $(OUT)/far-jmp.err; \
		echo "08-control-flow: loop invariants, rip jumps and jcc polarity OK"

leaks:
	@echo "08-control-flow: no C99 stands, nothing to sanitize"

clean:
	rm -rf $(OUT)
