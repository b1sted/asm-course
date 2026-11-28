# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Урок 05: остановить процессор в GDB, выполнить одну инструкцию и исследовать память.

NASM := nasm
LD := ld
GDB := gdb
OUT := build
OBJ := $(OUT)/hello_broken.o
BIN := $(OUT)/hello_broken

.PHONY: build test leaks clean

build: $(BIN)

$(OBJ): hello_broken.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(BIN): $(OBJ)
	$(LD) -o $@ $<

test: $(BIN)
	@set -eu; \
		./$(BIN) > $(OUT)/broken.out; \
		test "$$(wc -c < $(OUT)/broken.out)" -eq 16; \
		test "$$(cat $(OUT)/broken.out)" = "hello from gdb!!"; \
		$(GDB) -q --nx -batch $(BIN) \
			-ex 'set debuginfod enabled off' -ex 'set pagination off' \
			-ex 'break _start' -ex 'run' \
			-ex 'stepi' -ex 'stepi' -ex 'stepi' -ex 'stepi' \
			-ex 'info registers rip rdx' | grep -q '0x401016'; \
		$(GDB) -q --nx -batch $(BIN) \
			-ex 'set debuginfod enabled off' -ex 'set pagination off' \
			-ex 'break _start' -ex 'run' \
			-ex 'stepi' -ex 'stepi' -ex 'stepi' -ex 'stepi' \
			-ex 'info registers rdx' | grep -q '0x10'; \
		$(GDB) -q --nx -batch $(BIN) \
			-ex 'set debuginfod enabled off' \
			-ex 'x/17xb &message' | grep -q '0x68'; \
		$(GDB) -q --nx -batch $(BIN) \
			-ex 'set debuginfod enabled off' \
			-ex 'x/17xb &message' | grep -q '0x0a'; \
		echo "05-gdb-basics: breakpoint and dump invariants OK"

leaks:
	@echo "05-gdb-basics: no C99 stands, nothing to sanitize"

clean:
	rm -rf $(OUT)
