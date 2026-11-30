# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Lesson 24: an x86-64 and System V ABI cheatsheet verified by a C99 testbed.

NASM := nasm
CC := gcc
OBJDUMP := objdump
OUT := build
CFLAGS := -std=c99 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Werror -pedantic
CFLAGS += -g -O2
SANITIZE := -fsanitize=address,undefined -fno-omit-frame-pointer

.PHONY: build test leaks clean

build: $(OUT)/abi_probe_test $(OUT)/abi_probe.dis

$(OUT)/%.o: %.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(OUT)/abi_probe_test: abi_probe_test.c $(OUT)/abi_probe.o $(OUT)/callee_check.o
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -o $@ $^

$(OUT)/abi_probe.dis: $(OUT)/abi_probe.o
	$(OBJDUMP) -d -M intel $< > $@

test: build
	@set -eu; \
		./$(OUT)/abi_probe_test >$(OUT)/abi_probe.out; \
		grep -q '^sum6: 21$$' $(OUT)/abi_probe.out; \
		grep -q '^sib: 30$$' $(OUT)/abi_probe.out; \
		grep -q '^flags_overflow: 2048$$' $(OUT)/abi_probe.out; \
		grep -q '^callee_saved: 17203$$' $(OUT)/abi_probe.out; \
		grep -q '^abi: ok$$' $(OUT)/abi_probe.out; \
		grep -q 'pushf' $(OUT)/abi_probe.dis; \
		grep -q '\*4' $(OUT)/abi_probe.dis; \
		echo "24-cheatsheet: ABI, SIB, flags, callee-saved OK"

leaks:
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) $(SANITIZE) -o $(OUT)/abi_probe_test_asan \
		abi_probe_test.c $(OUT)/abi_probe.o $(OUT)/callee_check.o
	@set -eu; \
		./$(OUT)/abi_probe_test_asan | grep -q '^abi: ok$$'; \
		echo "24-cheatsheet: ASan/UBSan clean"

clean:
	rm -rf $(OUT)
