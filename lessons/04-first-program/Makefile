# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Lesson 04: _start, the write and exit system calls, and an explicit buffer length.

NASM := nasm
LD := ld
OUT := build
OBJ := $(OUT)/hello_contract.o
BIN := $(OUT)/hello_contract
OBJ_SHORT := $(OUT)/hello_short.o
BIN_SHORT := $(OUT)/hello_short

.PHONY: build test leaks clean

build: $(BIN) $(BIN_SHORT)

$(OBJ): hello_contract.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(BIN): $(OBJ)
	$(LD) -o $@ $<

$(OBJ_SHORT): hello_short.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(BIN_SHORT): $(OBJ_SHORT)
	$(LD) -o $@ $<

test: $(BIN) $(BIN_SHORT)
	@set -eu; \
		status=0; \
		./$(BIN) > $(OUT)/contract.out || status=$$?; \
		test $$status -eq 14; \
		printf 'hello, kernel\n' > $(OUT)/contract.expected; \
		cmp -s $(OUT)/contract.out $(OUT)/contract.expected; \
		status=0; \
		./$(BIN_SHORT) > $(OUT)/short.out || status=$$?; \
		test $$status -eq 5; \
		test "$$(cat $(OUT)/short.out)" = "hello"; \
		status=0; \
		strace -e write,exit ./$(BIN) > /dev/null 2> $(OUT)/contract.strace \
			|| status=$$?; \
		test $$status -eq 14; \
		grep -q 'write(1, "hello, kernel\\n", 14)' $(OUT)/contract.strace; \
		grep -q 'exit(14)' $(OUT)/contract.strace; \
		objcopy -O binary --only-section=.rodata $(BIN) $(OUT)/rodata.bin; \
		test "$$(xxd -p $(OUT)/rodata.bin)" = "68656c6c6f2c206b65726e656c0a"; \
		echo "04-first-program: write/exit contract OK"

leaks:
	@echo "04-first-program: no C99 stands, nothing to sanitize"

clean:
	rm -rf $(OUT)
