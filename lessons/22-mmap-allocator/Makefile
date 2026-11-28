# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Урок 22: арена на основе mmap, ленивые страницы и стоимость страничного сбоя.

NASM := nasm
CC := gcc
OBJDUMP := objdump
OUT := build
CFLAGS := -std=c99 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Werror -pedantic
CFLAGS += -g -O2
SANITIZE := -fsanitize=address,undefined -fno-omit-frame-pointer

.PHONY: build test leaks clean

build: $(OUT)/arena_test $(OUT)/mmap_file $(OUT)/arena.dis

$(OUT)/%.o: %.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(OUT)/arena_test: arena_test.c $(OUT)/arena.o
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -o $@ $^

$(OUT)/mmap_file: $(OUT)/mmap_file.o
	@mkdir -p $(OUT)
	ld -o $@ $^

$(OUT)/arena.dis: $(OUT)/arena.o
	$(OBJDUMP) -d -M intel $< > $@

$(OUT)/sample.txt:
	@mkdir -p $(OUT)
	printf 'mmap reads pages, not bytes\n' > $@

test: build $(OUT)/sample.txt
	@set -eu; \
		./$(OUT)/arena_test >$(OUT)/arena.out; \
		grep -q '^arena: ok$$' $(OUT)/arena.out; \
		grep -q '^alloc: 1000 blocks ok' $(OUT)/arena.out; \
		grep -q '^mapping: [0-9a-f]*-[0-9a-f]* rw-p ' $(OUT)/arena.out; \
		./$(OUT)/mmap_file >$(OUT)/mmap.out; \
		cmp $(OUT)/mmap.out $(OUT)/sample.txt; \
		grep -q 'syscall' $(OUT)/arena.dis; \
		echo "22-mmap-allocator: arena and file mapping OK"

leaks:
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) $(SANITIZE) -o $(OUT)/arena_test_asan arena_test.c \
		$(OUT)/arena.o
	@set -eu; \
		./$(OUT)/arena_test_asan | grep -q '^arena: ok$$'; \
		echo "22-mmap-allocator: ASan/UBSan clean"

clean:
	rm -rf $(OUT)
