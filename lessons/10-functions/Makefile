# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Lesson 10: call/ret, the rbp frame, the return address, callee-saved registers and tail calls.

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

build: $(OUT)/sum_range $(OUT)/sum_down $(OUT)/tco_demo_O0 $(OUT)/tco_demo_O2

$(OUT)/%.o: %.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(OUT)/%: $(OUT)/%.o
	$(LD) -o $@ $<

$(OUT)/tco_demo_O0: tco_demo.c
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -o $@ $<

$(OUT)/tco_demo_O2: tco_demo.c
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -O2 -o $@ $<

$(OUT)/tco_O0.s: tco_demo.c
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -S -masm=intel -o $@ $<

$(OUT)/tco_O2.s: tco_demo.c
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -O2 -S -masm=intel -o $@ $<

test: build $(OUT)/tco_O0.s $(OUT)/tco_O2.s
	@set -eu; \
		code=0; ./$(OUT)/sum_range || code=$$?; test "$$code" -eq 15; \
		code=0; ./$(OUT)/sum_down || code=$$?; test "$$code" -eq 15; \
		$(GDB) $(GDBFLAGS) -ex 'break frame_probe' -ex run \
			-ex 'x/2gx $$rbp-8' -ex 'info frame' $(OUT)/sum_range \
			| grep -q '0x0000000000000005'; \
		$(GDB) $(GDBFLAGS) \
			-ex 'break tail_iteration' -ex run \
			-ex 'set $$first = $$rsp' -ex continue -ex continue -ex continue \
			-ex 'print/d $$rsp == $$first' $(OUT)/sum_down \
			| grep -q '$$1 = 1'; \
		code=0; (ulimit -c 0; ./$(OUT)/tco_demo_O0) >/dev/null 2>&1 || code=$$?; \
		test "$$code" -eq 139; \
		./$(OUT)/tco_demo_O2 | grep -q '^sum_down(1000000) = 500000500000$$'; \
		grep -q 'call.*sum_down' $(OUT)/tco_O0.s; \
		if grep -q 'call.*sum_down\|jmp.*sum_down' $(OUT)/tco_O2.s; then \
			echo 'O2 kept a call to sum_down'; exit 1; \
		fi; \
		echo "10-functions: call/ret frame and tail call OK"

leaks:
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -O2 -fsanitize=address,undefined -fno-omit-frame-pointer \
		-o $(OUT)/tco_demo_asan tco_demo.c
	@set -eu; \
		./$(OUT)/tco_demo_asan | grep -q '^sum_down(1000000) = 500000500000$$'; \
		echo "10-functions: ASan/UBSan clean"

clean:
	rm -rf $(OUT)
