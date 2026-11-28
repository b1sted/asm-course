# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Урок 08: условные переходы, знаковое и беззнаковое сравнение, циклы for/while на низком уровне.

NASM := nasm
LD := ld
GDB := gdb
PERF := perf
OUT := build
BINS := $(OUT)/sum_loop $(OUT)/cmp_jg_ja $(OUT)/loop_bench $(OUT)/dec_bench
GDBFLAGS := -q --nx -batch -ex 'set debuginfod enabled off' \
	-ex 'set pagination off'
PERF_EVENTS := cycles:u,instructions:u,ex_ret_ops:u,ex_ret_fused_instr:u,branches:u

.PHONY: build bench test leaks clean

build: $(BINS)

$(OUT)/%.o: %.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(OUT)/%: $(OUT)/%.o
	$(LD) -o $@ $<

bench: build
	$(PERF) stat -r 10 -e $(PERF_EVENTS) ./$(OUT)/loop_bench
	$(PERF) stat -r 10 -e $(PERF_EVENTS) ./$(OUT)/dec_bench

test: build
	@set -eu; \
		code=0; ./$(OUT)/sum_loop || code=$$?; test "$$code" -eq 100; \
		code=0; ./$(OUT)/cmp_jg_ja || code=$$?; test "$$code" -eq 2; \
		code=0; ./$(OUT)/loop_bench || code=$$?; test "$$code" -eq 0; \
		code=0; ./$(OUT)/dec_bench || code=$$?; test "$$code" -eq 0; \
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
		objdump -d -M intel $(OUT)/loop_bench \
			| grep -qE '\be2 fe[[:space:]]+loop'; \
		objdump -d -M intel $(OUT)/dec_bench \
			| grep -qE '\bff c9[[:space:]]+dec[[:space:]]+ecx'; \
		objdump -d -M intel $(OUT)/dec_bench \
			| grep -qE '\b75 fc[[:space:]]+jne'; \
		! $(NASM) -f elf64 -o $(OUT)/far_jmp_bad.o far_jmp_bad.asm \
			2>$(OUT)/far-jmp.err; \
		grep -q 'short jump is out of range' $(OUT)/far-jmp.err; \
		echo "08-control-flow: loop invariants, rip jumps and jcc polarity OK"

leaks:
	@echo "08-control-flow: no C99 stands, nothing to sanitize"

clean:
	rm -rf $(OUT)
