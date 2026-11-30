# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Lesson 09: virtual memory basics, rsp, push/pop, the guard page and the red zone.

NASM := nasm
LD := ld
CC := gcc
GDB := gdb
OUT := build
CFLAGS := -std=c99 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -pedantic
CFLAGS += -g -O0 -fno-optimize-sibling-calls -Wno-infinite-recursion
GDBFLAGS := -q --nx -batch -ex 'set debuginfod enabled off' \
	-ex 'set pagination off'

.PHONY: build test leaks clean

build: $(OUT)/stack_lab $(OUT)/stack_guard_bad $(OUT)/red_zone_bad

$(OUT)/%.o: %.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(OUT)/%: $(OUT)/%.o
	$(LD) -o $@ $<

$(OUT)/stack_guard_bad: stack_guard_bad.c
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -o $@ $<

test: build
	@set -eu; \
		./$(OUT)/stack_lab; \
		$(GDB) $(GDBFLAGS) -ex 'break at_pushed' -ex run \
			-ex 'print/d $$rsp == $$r15 - 16' \
			-ex 'x/2gx $$rsp' $(OUT)/stack_lab \
			| grep -q '0x2222222222222222.*0x1111111111111111'; \
		$(GDB) $(GDBFLAGS) -ex 'break at_popped' -ex run \
			-ex 'print/d $$rsp == $$r15' \
			-ex 'info registers rdx rcx' $(OUT)/stack_lab \
			| grep -q 'rdx *0x2222222222222222'; \
		$(GDB) $(GDBFLAGS) -ex 'break at_red_zone' -ex run \
			-ex 'x/2gx $$rsp-128' $(OUT)/stack_lab \
			| grep -q '0xcccc0000dddd2222.*0xeeee0000ffff3333'; \
		code=0; (ulimit -c 0; ulimit -s 8192; \
			./$(OUT)/stack_guard_bad) 2>$(OUT)/guard.err || code=$$?; \
		test "$$code" -eq 139; \
		grep -q 'depth = 0' $(OUT)/guard.err; \
		grep -q 'depth = 112' $(OUT)/guard.err; \
		code=0; ./$(OUT)/red_zone_bad || code=$$?; test "$$code" -eq 1; \
		$(GDB) $(GDBFLAGS) -ex 'break after_call' -ex run \
			-ex 'x/gx $$rsp-8' $(OUT)/red_zone_bad \
			| grep -q '0x4010'; \
		$(GDB) $(GDBFLAGS) -ex 'break after_reload' -ex run \
			-ex 'info registers rbx' $(OUT)/red_zone_bad \
			| grep -q 'rbx *0x4010'; \
		echo "09-stack: rsp arithmetic, red zone and guard page OK"

leaks:
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -fsanitize=address,undefined -fno-omit-frame-pointer \
		-o $(OUT)/stack_guard_bad_asan stack_guard_bad.c
	@set +e; (ulimit -c 0; ulimit -s 8192; \
		ASAN_OPTIONS=detect_leaks=1 UBSAN_OPTIONS=halt_on_error=1 \
		./$(OUT)/stack_guard_bad_asan) 2>$(OUT)/asan.err; \
		grep -q 'stack-overflow' $(OUT)/asan.err
	@echo "09-stack: ASan reports the stack overflow"

clean:
	rm -rf $(OUT)
