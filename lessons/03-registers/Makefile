# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Lesson 03: general-purpose registers, the rax windows, and the REX prefix.

NASM := nasm
LD := ld
GDB := gdb
OUT := build
OBJ := $(OUT)/regs_lab.o
BIN := $(OUT)/regs_lab
OBJ_PREDICT := $(OUT)/regs_predict.o
BIN_PREDICT := $(OUT)/regs_predict

.PHONY: build test leaks clean

build: $(BIN) $(BIN_PREDICT)

$(OBJ): regs_lab.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(BIN): $(OBJ)
	$(LD) -o $@ $<

$(OBJ_PREDICT): regs_predict.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(BIN_PREDICT): $(OBJ_PREDICT)
	$(LD) -o $@ $<

test: $(BIN) $(BIN_PREDICT)
	@./$(BIN)
	@./$(BIN_PREDICT)
	@if $(NASM) -f elf64 -o $(OUT)/rex_bad.o rex_bad.asm 2>$(OUT)/rex-error.txt; then \
		echo "expected NASM to reject mov r8b, ah"; \
		exit 1; \
	fi
	@grep -q "high byte register" $(OUT)/rex-error.txt
	@objdump -d -M intel $(BIN) | grep -q "mov    eax,0x2a"
	@objdump -d -M intel $(BIN_PREDICT) | grep -q "mov    eax,0x1234"
	@$(GDB) -q --nx -batch $(BIN_PREDICT) \
		-ex 'set debuginfod enabled off' \
		-ex 'set pagination off' -ex 'break _start' -ex 'run' \
		-ex 'stepi' -ex 'stepi' -ex 'stepi' -ex 'stepi' -ex 'stepi' \
		-ex 'p/x $$rax' | grep -q '0xa1b2f00f'
	@echo "regs_lab: zero-extension and REX rejection OK"

leaks:
	@echo "03-registers: no C99 stands, nothing to sanitize"

clean:
	rm -rf $(OUT)
