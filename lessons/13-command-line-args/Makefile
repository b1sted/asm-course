# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Lesson 13: process start stack, argc, argv and envp.

NASM := nasm
LD := ld
GDB := gdb
OUT := build
GDBFLAGS := -q --nx -batch -ex 'set debuginfod enabled off' \
	-ex 'set pagination off'

.PHONY: build test leaks clean

build: $(OUT)/args_inspect $(OUT)/ret_bad

$(OUT)/%.o: %.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(OUT)/%: $(OUT)/%.o
	$(LD) -o $@ $<

test: build
	@set -eu; \
		code=0; ./$(OUT)/args_inspect alpha beta >$(OUT)/args_on.out || code=$$?; \
		grep -q '^alpha$$' $(OUT)/args_on.out; \
		test "$$code" -eq 3; \
		code=0; ./$(OUT)/args_inspect >$(OUT)/args_off.out || code=$$?; \
		grep -q '^(no args)$$' $(OUT)/args_off.out; \
		test "$$code" -eq 1; \
		$(GDB) $(GDBFLAGS) -ex 'break _start' -ex 'run alpha beta' \
			-ex 'print/d *(long*)$$rsp' -ex 'x/s *(char**)($$rsp+16)' \
			$(OUT)/args_inspect | grep -q '$$1 = 3'; \
		$(GDB) $(GDBFLAGS) -ex 'break _start' -ex 'run alpha beta' \
			-ex 'x/s *(char**)($$rsp+16)' $(OUT)/args_inspect \
			| grep -Eq '0x[0-9a-f]+:[[:space:]]+"alpha"'; \
		$(GDB) $(GDBFLAGS) -ex 'unset environment' \
			-ex 'set environment FOO=bar' -ex 'break envp_ready' \
			-ex 'run alpha beta' -ex 'print/d *(long*)($$r10-8)' \
			-ex 'x/s *(char**)$$r10' $(OUT)/args_inspect \
			| grep -q '"FOO=bar"'; \
		code=0; ./$(OUT)/ret_bad || code=$$?; \
		test "$$code" -eq 139; \
		$(GDB) $(GDBFLAGS) -ex run $(OUT)/ret_bad \
			| grep -q 'SIGSEGV'; \
		echo "13-command-line-args: argc, argv, envp and ret crash OK"

leaks:
	@echo "13-command-line-args: no C99 stand, nothing to sanitize"

clean:
	rm -rf $(OUT)
