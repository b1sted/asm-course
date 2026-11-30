# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Lesson 01: building ELF64/ELF32 with nasm and ld, basic flags.

NASM := nasm
LD := ld
OUT := build
OBJ64 := $(OUT)/test.o
OBJ32 := $(OUT)/test32.o
BIN64 := $(OUT)/test
BIN32 := $(OUT)/test32

.PHONY: build test leaks clean

build: $(BIN64) $(BIN32)

$(OBJ64): test.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(BIN64): $(OBJ64)
	$(LD) -z noexecstack -o $@ $<

$(OBJ32): test32.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf32 -g -F dwarf -o $@ $<

$(BIN32): $(OBJ32)
	$(LD) -m elf_i386 -z noexecstack -o $@ $<

test: build
	@test "$$(./$(BIN64))" = "ok"
	@test "$$(./$(BIN32))" = "ok32"
	@if $(LD) -o $(OUT)/test32-broken $(OBJ32) 2>$(OUT)/link-error.txt; then \
		echo "expected the default ld emulation to reject an ELF32 object"; \
		exit 1; \
	fi
	@grep -q "i386:x86-64" $(OUT)/link-error.txt
	@echo "test/test32: link profile OK"

leaks:
	@echo "01-setup: no C99 stands, nothing to sanitize"

clean:
	rm -rf $(OUT)
