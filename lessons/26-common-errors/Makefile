# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Lesson 26: reproducible ASM/GDB failures, their signals and exit codes.

NASM := nasm
LD := ld
CC := gcc
OUT := build
CFLAGS := -std=c99 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Werror -pedantic
CFLAGS += -g -O2
SANITIZE := -fsanitize=address,undefined -fno-omit-frame-pointer

# NASM 3 encodes `mov [value], 1` as a byte write; NASM 2 rejects it because
# the operand size is ambiguous. The lesson demonstrates both outcomes.
NASM_MAJOR := $(shell $(NASM) -v 2>/dev/null | sed -E 's/^NASM version ([0-9]+).*/\1/')
NASM_MODERN := $(shell test "$(NASM_MAJOR)" -ge 3 2>/dev/null && echo yes)

BUGS := bug_ret bug_align bug_rcx bug_div

ifeq ($(NASM_MODERN),yes)
BUGS += bug_size
BUG_SIZE_CHECK := grep -q '^build/bug_size: exit 119$$' $(OUT)/triage.out
else
BUG_SIZE_CHECK := rm -f $(OUT)/bug_size $(OUT)/bug_size.o; \
	! $(NASM) -f elf64 -o $(OUT)/bug_size.o bug_size.asm 2>$(OUT)/bug_size.err; \
	grep -q 'operation size not specified' $(OUT)/bug_size.err
endif

.PHONY: build test leaks clean

build: $(addprefix $(OUT)/,$(BUGS)) $(OUT)/bug_triage

$(OUT)/%.o: %.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(OUT)/%: $(OUT)/%.o
	$(LD) -o $@ $<

$(OUT)/bug_triage: bug_triage.c
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -o $@ $<

test: build
	@set -eu; \
		ulimit -c 0; \
		./$(OUT)/bug_triage >$(OUT)/triage.out; \
		grep -q '^build/bug_ret: signal 11$$' $(OUT)/triage.out; \
		grep -q '^build/bug_align: signal 11$$' $(OUT)/triage.out; \
		grep -q '^build/bug_rcx: exit 9$$' $(OUT)/triage.out; \
		grep -q '^build/bug_div: signal 8$$' $(OUT)/triage.out; \
		$(BUG_SIZE_CHECK); \
		grep -q '^triage: ok$$' $(OUT)/triage.out; \
		echo "26-common-errors: signals and exit codes OK"

leaks:
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) $(SANITIZE) -o $(OUT)/bug_triage_asan bug_triage.c
	@set -eu; \
		ulimit -c 0; \
		./$(OUT)/bug_triage_asan | grep -q '^triage: ok$$'; \
		echo "26-common-errors: ASan/UBSan clean"

clean:
	rm -rf $(OUT)
