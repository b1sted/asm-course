# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Урок 12: граница системных вызовов, затирание rcx/r11 и файловые дескрипторы VFS.

NASM := nasm
LD := ld
CC := gcc
GDB := gdb
STRACE := strace
OUT := build
CFLAGS := -std=c99 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Werror -pedantic
CFLAGS += -g -O0
GDBFLAGS := -q --nx -batch -ex 'set debuginfod enabled off' \
	-ex 'set pagination off'

.PHONY: build test leaks clean

build: $(OUT)/rcx_clobber $(OUT)/vfs_demo

$(OUT)/%.o: %.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(OUT)/%: $(OUT)/%.o
	$(LD) -o $@ $<

$(OUT)/vfs_demo: vfs_demo.c
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -o $@ $<

test: build
	@set -eu; \
		code=0; ./$(OUT)/rcx_clobber >$(OUT)/rcx_clobber.out || code=$$?; \
		test "$$code" -eq 12; \
		grep -q '^syscall clobbers rcx and r11$$' $(OUT)/rcx_clobber.out; \
		$(GDB) $(GDBFLAGS) -ex 'break after_syscall' -ex run \
			-ex 'print/d $$rcx == $$rip' \
			-ex 'print/d $$r11 == (unsigned int)$$eflags' $(OUT)/rcx_clobber \
			| grep -q '$$1 = 1'; \
		$(GDB) $(GDBFLAGS) -ex 'break after_syscall' -ex run \
			-ex 'print/d $$rcx == $$rip' \
			-ex 'print/d $$r11 == (unsigned int)$$eflags' $(OUT)/rcx_clobber \
			| grep -q '$$2 = 1'; \
		$(GDB) $(GDBFLAGS) -ex 'break raw_errno' -ex run \
			-ex 'print/d $$rax' $(OUT)/rcx_clobber | grep -q '$$1 = -2'; \
		./$(OUT)/vfs_demo >$(OUT)/vfs_demo.out; \
		grep -q '^open O_RDONLY fd = [0-9][0-9]*$$' $(OUT)/vfs_demo.out; \
		grep -q '^read first 4 = 4 bytes: VFS-$$' $(OUT)/vfs_demo.out; \
		grep -q '^lseek SEEK_SET 6 = 6$$' $(OUT)/vfs_demo.out; \
		grep -q '^read tail 4 = 2 bytes: B\.$$' $(OUT)/vfs_demo.out; \
		grep -q '^errno after missing open = 2 ' $(OUT)/vfs_demo.out; \
		$(STRACE) -f -o $(OUT)/vfs_demo.strace \
			-e trace=openat,read,write,lseek,close,unlink ./$(OUT)/vfs_demo \
			>/dev/null; \
		grep -Eq 'openat\(AT_FDCWD, "build/vfs_demo\.dat", O_WRONLY\|O_CREAT\|O_TRUNC' \
			$(OUT)/vfs_demo.strace; \
		grep -Eq 'write\([0-9]+, "VFS-LAB\.", 8\)[[:space:]]+= 8' \
			$(OUT)/vfs_demo.strace; \
		grep -Eq 'lseek\([0-9]+, 6, SEEK_SET\)[[:space:]]+= 6' \
			$(OUT)/vfs_demo.strace; \
		grep -Eq 'read\([0-9]+, "B\.", 4\)[[:space:]]+= 2' \
			$(OUT)/vfs_demo.strace; \
		grep -Eq 'openat\(AT_FDCWD, "build/vfs_demo\.missing", O_RDONLY\) = -1 ENOENT' \
			$(OUT)/vfs_demo.strace; \
		echo "12-syscalls-and-vfs: syscall clobber and VFS OK"

leaks:
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -O1 -fsanitize=address,undefined -fno-omit-frame-pointer \
		-o $(OUT)/vfs_demo_asan vfs_demo.c
	@set -eu; \
		./$(OUT)/vfs_demo_asan | grep -q '^read tail 4 = 2 bytes: B\.$$'; \
		echo "12-syscalls-and-vfs: ASan/UBSan clean"

clean:
	rm -rf $(OUT)
