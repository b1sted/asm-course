# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Lesson 20: instruction cost in the pipeline, branch prediction and division by a constant.

NASM := nasm
CC := gcc
OBJDUMP := objdump
OUT := build
CFLAGS := -std=c99 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Werror -pedantic
CFLAGS += -g -O2
SANITIZE := -fsanitize=address,undefined -fno-omit-frame-pointer

.PHONY: build test leaks clean

build: $(OUT)/bench $(OUT)/div10_test $(OUT)/bmi_test $(OUT)/div10.dis

$(OUT)/%.o: %.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(OUT)/bench: bench.c $(OUT)/maxel.o
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -o $@ $^

$(OUT)/div10_test: div10_test.c $(OUT)/div10.o
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -o $@ $^

$(OUT)/bmi_test: bmi_test.c $(OUT)/bmi_demo.o
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -o $@ $^

$(OUT)/div10.dis: $(OUT)/div10.o
	$(OBJDUMP) -d -M intel $< > $@

test: build
	@set -eu; \
		./$(OUT)/bench >$(OUT)/bench.out; \
		grep -q '^max: ok$$' $(OUT)/bench.out; \
		./$(OUT)/div10_test >$(OUT)/div10.out; \
		grep -q '^div10(123456789) = 12345678$$' $(OUT)/div10.out; \
		grep -q '^magic:  ' $(OUT)/div10.out; \
		grep -q '^div:    ' $(OUT)/div10.out; \
		grep -q '^div10: ok$$' $(OUT)/div10.out; \
		./$(OUT)/bmi_test >$(OUT)/bmi.out; \
		grep -q '^popcnt(0xF0F0F0F0F0F0F0F0) = 32$$' $(OUT)/bmi.out; \
		grep -q '^bmi: ok$$' $(OUT)/bmi.out; \
		grep -q 'mul' $(OUT)/div10.dis; \
		grep -q 'shr.*0x3' $(OUT)/div10.dis; \
		echo "20-optimization: branch/cmov, div10 and BMI tests OK"

leaks:
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) $(SANITIZE) -o $(OUT)/bench_asan bench.c $(OUT)/maxel.o
	$(CC) $(CFLAGS) $(SANITIZE) -o $(OUT)/bmi_test_asan bmi_test.c $(OUT)/bmi_demo.o
	@set -eu; \
		./$(OUT)/bench_asan | grep -q '^max: ok$$'; \
		./$(OUT)/bmi_test_asan | grep -q '^bmi: ok$$'; \
		echo "20-optimization: ASan/UBSan clean"

clean:
	rm -rf $(OUT)
