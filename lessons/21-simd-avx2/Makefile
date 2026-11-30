# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Lesson 21: AVX2 kernels, VEX encoding and the vzeroupper rule.

NASM := nasm
CC := gcc
OBJDUMP := objdump
OUT := build
CFLAGS := -std=c99 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Werror -pedantic
CFLAGS += -g -O2
SANITIZE := -fsanitize=address,undefined -fno-omit-frame-pointer

.PHONY: build test leaks clean

build: $(OUT)/avx_test $(OUT)/avx_kernels.dis

$(OUT)/%.o: %.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(OUT)/avx_test: avx_test.c $(OUT)/avx_kernels.o
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -o $@ $^

$(OUT)/avx_kernels.dis: $(OUT)/avx_kernels.o
	$(OBJDUMP) -d -M intel $< > $@

test: build
	@set -eu; \
		./$(OUT)/avx_test >$(OUT)/avx.out; \
		grep -q '^avx2: yes$$' $(OUT)/avx.out; \
		grep -q '^fma: yes$$' $(OUT)/avx.out; \
		grep -q '^sum8: 84 (ref 84)$$' $(OUT)/avx.out; \
		grep -q '^find(0x5A): first 33$$' $(OUT)/avx.out; \
		grep -q '^find tail: 997$$' $(OUT)/avx.out; \
		grep -q '^find(0xFF): -1$$' $(OUT)/avx.out; \
		grep -q '^find(len=0): -1$$' $(OUT)/avx.out; \
		grep -q '^avx: ok$$' $(OUT)/avx.out; \
		grep -q 'vzeroupper' $(OUT)/avx_kernels.dis; \
		grep -q 'c5.*vmovdqu' $(OUT)/avx_kernels.dis; \
		grep -q 'c4.*vextracti128' $(OUT)/avx_kernels.dis; \
		echo "21-simd-avx2: AVX2 sum/find kernels OK"

leaks:
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) $(SANITIZE) -o $(OUT)/avx_test_asan avx_test.c \
		$(OUT)/avx_kernels.o
	@set -eu; \
		./$(OUT)/avx_test_asan | grep -q '^avx: ok$$'; \
		echo "21-simd-avx2: ASan/UBSan clean"

clean:
	rm -rf $(OUT)
