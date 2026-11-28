# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Урок 02: чтение и исследование бинарника с помощью file, size, readelf, nm, objdump, xxd.

NASM := nasm
CC := gcc
OUT := build
OBJ_C := $(OUT)/probe.o
OBJ_ASM := $(OUT)/probe_asm.o
BIN := $(OUT)/probe

CFLAGS := -std=c99 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Werror -pedantic
CFLAGS += -g -O0 -no-pie

.PHONY: build test leaks clean

build: $(BIN)

$(OBJ_C): probe.c
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -c -o $@ $<

$(OBJ_ASM): probe.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(BIN): $(OBJ_C) $(OBJ_ASM)
	$(CC) -no-pie -o $@ $(OBJ_C) $(OBJ_ASM)

test: $(BIN)
	@./$(BIN)
	@file $(BIN) | grep -q 'ELF 64-bit LSB executable'
	@size -A $(BIN) | grep -q '^\.text'
	@readelf -SW $(BIN) | grep -q '\.rodata'
	@readelf -lW $(BIN) | grep -q 'GNU_STACK'
	@nm $(OBJ_C) | grep -q ' U asm_marker'
	@nm -n $(OBJ_ASM) | grep -q ' T asm_marker'
	@nm -n $(OBJ_ASM) | grep -q ' r marker'
	@readelf -rW $(OBJ_ASM) | grep -q 'R_X86_64_PC32'
	@readelf -rW $(OBJ_ASM) | grep -q '\.rodata - 4'
	@objdump -d -M intel --no-show-raw-insn $(BIN) | grep -q 'lea    rax,\[rip'
	@xxd -g 1 -l 4 $(BIN) | grep -q '7f 45 4c 46'
	@bash -O expand_aliases -c 'source aliases.sh; eval "elf -S $(OBJ_C)"' \
		| grep -q 'Section Headers'
	@echo "02-terminal-tools: ELF inspection and aliases OK"

leaks:
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -fsanitize=address,undefined -fno-omit-frame-pointer \
		-o $(OUT)/probe_asan probe.c $(OBJ_ASM)
	@ASAN_OPTIONS=detect_leaks=1 UBSAN_OPTIONS=halt_on_error=1 $(OUT)/probe_asan
	@echo "02-terminal-tools: ASan/UBSan OK"

clean:
	rm -rf $(OUT)
