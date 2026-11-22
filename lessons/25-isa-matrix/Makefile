# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Lesson 25: CPUID, XCR0 and the x86-64-v1..v4 ISA matrix.

NASM := nasm
CC := gcc
OUT := build
CFLAGS := -std=c99 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Werror -pedantic
CFLAGS += -g -O2
SANITIZE := -fsanitize=address,undefined -fno-omit-frame-pointer
SRC := ../../scripts/cpu_features.c

.PHONY: build test leaks clean

build: $(OUT)/cpu_features

$(OUT)/%.o: %.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(OUT)/cpu_features: $(SRC) $(OUT)/cpuid_probe.o
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -o $@ $(SRC) $(OUT)/cpuid_probe.o

test: build
	@set -eu; \
		./$(OUT)/cpu_features >$(OUT)/cpu_features.out; \
		grep -q '^sse2: yes$$' $(OUT)/cpu_features.out; \
		grep -Eq '^level: x86-64-v[1-4]$$' $(OUT)/cpu_features.out; \
		grep -q '^cpu_features: ok$$' $(OUT)/cpu_features.out; \
		echo "25-isa-matrix: CPUID and XCR0 invariants OK"

leaks:
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) $(SANITIZE) -o $(OUT)/cpu_features_asan \
		$(SRC) $(OUT)/cpuid_probe.o
	@set -eu; \
		./$(OUT)/cpu_features_asan | grep -q '^cpu_features: ok$$'; \
		echo "25-isa-matrix: ASan/UBSan clean"

clean:
	rm -rf $(OUT)
