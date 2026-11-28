# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Урок 11: массивы, структуры, SIB-адресация и распад массива до указателя в C99.

NASM := nasm
LD := ld
CC := gcc
GDB := gdb
OUT := build
CFLAGS := -std=c99 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Werror -pedantic
CFLAGS += -g -O0
GDBFLAGS := -q --nx -batch -ex 'set debuginfod enabled off' \
	-ex 'set pagination off'

.PHONY: build test leaks clean

build: $(OUT)/max_array $(OUT)/lea_math $(OUT)/array_decay $(OUT)/array_decay_O2.s

$(OUT)/%.o: %.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(OUT)/%: $(OUT)/%.o
	$(LD) -o $@ $<

$(OUT)/array_decay: array_decay.c
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -o $@ $<

$(OUT)/array_decay_O2.s: array_decay.c
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -O2 -S -masm=intel -o $@ $<

test: build
	@set -eu; \
		code=0; ./$(OUT)/max_array || code=$$?; test "$$code" -eq 42; \
		code=0; ./$(OUT)/lea_math || code=$$?; test "$$code" -eq 60; \
		$(GDB) $(GDBFLAGS) -ex 'break asm_max_array.scan_probe' -ex run \
			-ex 'print/d $$edx' $(OUT)/max_array \
			| grep -q '$$1 = 17'; \
		$(GDB) $(GDBFLAGS) -ex 'break after_index' -ex 'break after_scale' \
			-ex run -ex 'print/d $$rax - $$rbx' -ex continue \
			-ex 'print/d $$rsi - $$rbx' $(OUT)/lea_math \
			| grep -q '$$1 = 20'; \
		$(GDB) $(GDBFLAGS) -ex 'break after_index' -ex 'break after_scale' \
			-ex run -ex 'print/d $$rax - $$rbx' -ex continue \
			-ex 'print/d $$rsi - $$rbx' $(OUT)/lea_math \
			| grep -q '$$2 = 24'; \
		./$(OUT)/array_decay | grep -q '^sizeof buf = 4000$$'; \
		./$(OUT)/array_decay | grep -q '^sizeof &buf = 8$$'; \
		./$(OUT)/array_decay | grep -q '^sum_array = 499500$$'; \
		$(GDB) $(GDBFLAGS) -ex 'ptype sum_array' -ex 'ptype sum_pointer' \
			$(OUT)/array_decay | grep -q 'int (int32_t \*, size_t)'; \
		echo "11-addressing-arrays: SIB, lea and array decay OK"

leaks:
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -O1 -fsanitize=address,undefined -fno-omit-frame-pointer \
		-o $(OUT)/array_decay_asan array_decay.c
	@set -eu; \
		./$(OUT)/array_decay_asan | grep -q '^sum_pointer = 499500$$'; \
		echo "11-addressing-arrays: ASan/UBSan clean"

clean:
	rm -rf $(OUT)
