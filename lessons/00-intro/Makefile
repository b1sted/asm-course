# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Lesson 00: the path from C99 to machine code and the one-cycle myth.

CC := gcc

CFLAGS := -std=c99 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Werror -pedantic
OPT := -O2
OUT := build
BIN := $(OUT)/sum_two
ASM := $(OUT)/sum_two.s

.PHONY: build test leaks clean

build: $(BIN) $(ASM)

$(BIN): sum_two.c
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) $(OPT) -g -no-pie -o $@ $<

$(ASM): sum_two.c
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) $(OPT) -S -masm=intel -fno-asynchronous-unwind-tables \
		-fno-stack-protector -o $@ $<

test: $(BIN)
	@$(BIN)
	@echo "sum_two: exit code OK"

leaks:
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -g -fsanitize=address,undefined -fno-omit-frame-pointer \
		-o $(OUT)/sum_two_asan sum_two.c
	@ASAN_OPTIONS=detect_leaks=1 UBSAN_OPTIONS=halt_on_error=1 $(OUT)/sum_two_asan
	@echo "sum_two: ASan/UBSan OK"

clean:
	rm -rf $(OUT)
