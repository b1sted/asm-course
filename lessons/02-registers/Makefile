# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

NASM := nasm
LD := ld
OUT := build
OBJ := $(OUT)/regs_lab.o
BIN := $(OUT)/regs_lab

.PHONY: build test leaks clean

build: $(BIN)

$(OBJ): regs_lab.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(BIN): $(OBJ)
	$(LD) -o $@ $<

test: $(BIN)
	@./$(BIN)
	@if $(NASM) -f elf64 -o $(OUT)/rex_bad.o rex_bad.asm 2>$(OUT)/rex-error.txt; then \
		echo "expected NASM to reject mov r8b, ah"; \
		exit 1; \
	fi
	@grep -q "high byte register" $(OUT)/rex-error.txt
	@objdump -d -M intel $(BIN) | grep -q "mov    eax,0x2a"
	@echo "regs_lab: zero-extension and REX rejection OK"

leaks:
	@echo "02-registers: no C99 stands, nothing to sanitize"

clean:
	rm -rf $(OUT)
