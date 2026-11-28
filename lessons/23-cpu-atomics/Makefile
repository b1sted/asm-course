# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Урок 23: атомарность на уровне шины, спинлок, futex и потоково-локальное хранилище (TLS).

NASM := nasm
CC := gcc
OBJDUMP := objdump
OUT := build
CFLAGS := -std=c99 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Werror -pedantic
CFLAGS += -g -O2 -pthread
SANITIZE := -fsanitize=address,undefined -fno-omit-frame-pointer

.PHONY: build test leaks clean

build: $(OUT)/atomics_test $(OUT)/atomics.dis

$(OUT)/%.o: %.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(OUT)/atomics_test: atomics_test.c $(OUT)/atomics.o $(OUT)/tls_demo.o
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -o $@ $^

$(OUT)/atomics.dis: $(OUT)/atomics.o
	$(OBJDUMP) -d -M intel $< > $@

test: build
	@set -eu; \
		./$(OUT)/atomics_test >$(OUT)/atomics.out; \
		grep -q '^atomics: ok$$' $(OUT)/atomics.out; \
		grep -q '^race: locked 400000$$' $(OUT)/atomics.out; \
		grep -q '^trylock: busy=0 free=1$$' $(OUT)/atomics.out; \
		grep -q '^futex: 4000$$' $(OUT)/atomics.out; \
		grep -q '^tls: per-thread 1000, main 0$$' $(OUT)/atomics.out; \
		grep -q 'lock cmpxchg' $(OUT)/atomics.dis; \
		readelf -sW $(OUT)/tls_demo.o | grep -q 'TLS.*tls_counter'; \
		readelf -rW $(OUT)/tls_demo.o | grep -q 'R_X86_64_GOTTPOFF.*tls_counter'; \
		echo "23-cpu-atomics: spin/futex/TLS OK"

leaks:
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) $(SANITIZE) -o $(OUT)/atomics_test_asan atomics_test.c \
		$(OUT)/atomics.o $(OUT)/tls_demo.o
	@set -eu; \
		./$(OUT)/atomics_test_asan | grep -q '^atomics: ok$$'; \
		echo "23-cpu-atomics: ASan/UBSan clean"

clean:
	rm -rf $(OUT)
