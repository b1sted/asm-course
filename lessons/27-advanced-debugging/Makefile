# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Урок 27: аппаратные точки останова по данным, размотка DWARF CFI и профилирование через perf.

NASM := nasm
LD := ld
CC := gcc
OUT := build
CFLAGS := -std=c99 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Werror -pedantic
CFLAGS += -g -O0
SANITIZE := -fsanitize=address,undefined -fno-omit-frame-pointer
PERF_EVENTS := cycles:u,instructions:u,branches:u

.PHONY: build test leaks perf clean

build: $(OUT)/hello $(OUT)/watch $(OUT)/cfi_demo

$(OUT)/%.o: %.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(OUT)/%: $(OUT)/%.o
	$(LD) -o $@ $<

$(OUT)/cfi_demo: cfi_demo.c cfi_demo.S
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -no-pie -o $@ cfi_demo.c cfi_demo.S

test: build
	@set -eu; \
		./$(OUT)/hello | grep -qx 'hello, gdb'; \
		./$(OUT)/watch; \
		with=$$(gdb -q --nx -batch -ex run -ex bt --args ./$(OUT)/cfi_demo with 2>&1); \
		echo "$$with" | grep -Fq 'asm_fault'; \
		echo "$$with" | grep -Fq 'asm_with_cfi'; \
		echo "$$with" | grep -Fq 'in main'; \
		without=$$(gdb -q --nx -batch -ex run -ex bt --args ./$(OUT)/cfi_demo without 2>&1); \
		echo "$$without" | grep -Fq 'asm_without_cfi'; \
		echo "$$without" | grep -Eq '^#2  0x[0-9a-f]+ in \?\? \(\)'; \
		readelf -wf $(OUT)/cfi_demo | grep -Fq 'DW_CFA_offset: r3 (rbx) at cfa-16'; \
		readelf -wf $(OUT)/cfi_demo | grep -Fq 'DW_CFA_def_cfa_register: r3 (rbx)'; \
		readelf -SW $(OUT)/cfi_demo | grep -Eq '\.eh_frame[[:space:]]+PROGBITS'; \
		echo "27-advanced-debugging: GDB frames and CFI checks OK"

perf: $(OUT)/watch
	perf stat -r 5 -e $(PERF_EVENTS) ./$(OUT)/watch

leaks: cfi_demo.c cfi_demo.S
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) $(SANITIZE) -no-pie -o $(OUT)/cfi_demo_asan cfi_demo.c cfi_demo.S
	@set -eu; \
		ulimit -c 0; \
		ASAN_OPTIONS=handle_segv=0:detect_leaks=0 \
		UBSAN_OPTIONS=halt_on_error=0:print_stacktrace=0 \
			./$(OUT)/cfi_demo_asan with >/dev/null 2>&1 || \
			test $$? -eq 139; \
		echo "27-advanced-debugging: ASan/UBSan build OK"

clean:
	rm -rf $(OUT)
