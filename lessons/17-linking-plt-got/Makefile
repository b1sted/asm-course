# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Lesson 17: modules, weak symbols, PLT and GOT relocations.

NASM := nasm
CC := gcc
NM := nm
READELF := readelf
OBJDUMP := objdump
OUT := build
CFLAGS := -std=c99 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Werror -pedantic

.PHONY: build test leaks clean

build: $(OUT)/main_weak $(OUT)/main_noweak $(OUT)/libmath.a $(OUT)/nm_weak.txt \
	$(OUT)/relocs.txt $(OUT)/plt.txt

$(OUT)/%.o: %.asm
	@mkdir -p $(OUT)
	$(NASM) -f elf64 -g -F dwarf -o $@ $<

$(OUT)/libmath.a: $(OUT)/math.o
	ar rcs $@ $<

$(OUT)/main_weak: $(OUT)/main.o $(OUT)/weak_logger.o $(OUT)/libmath.a
	$(CC) -nostartfiles -pie -o $@ $(OUT)/main.o $(OUT)/weak_logger.o \
		-L$(OUT) -lmath

# Тот же main без объекта weak_logger.o: слабый extern становится нулём.
$(OUT)/main_noweak: $(OUT)/main.o $(OUT)/libmath.a
	$(CC) -nostartfiles -pie -o $@ $(OUT)/main.o -L$(OUT) -lmath

$(OUT)/nm_weak.txt: $(OUT)/main_weak
	$(NM) $< >$@

$(OUT)/relocs.txt: $(OUT)/main_weak
	$(READELF) -W -r $< >$@

$(OUT)/plt.txt: $(OUT)/main_weak
	$(OBJDUMP) -d -M intel -j .plt $< >$@

test: build
	@set -eu; \
		./$(OUT)/main_weak >$(OUT)/weak.out 2>$(OUT)/weak.err; \
		printf '%s\n' 'asm_scale: ok' >$(OUT)/weak.expected; \
		cmp -s $(OUT)/weak.out $(OUT)/weak.expected; \
		grep -q '^logger: weak asm_log_value$$' $(OUT)/weak.err; \
		./$(OUT)/main_noweak >$(OUT)/noweak.out 2>$(OUT)/noweak.err; \
		cmp -s $(OUT)/noweak.out $(OUT)/weak.expected; \
		test ! -s $(OUT)/noweak.err; \
		grep -q ' W asm_log_value$$' $(OUT)/nm_weak.txt; \
		$(NM) $(OUT)/main_noweak | grep -q ' w asm_log_value$$'; \
		ar t $(OUT)/libmath.a | grep -q '^math\.o$$'; \
		grep -q 'R_X86_64_JUMP_SLOT.*puts' $(OUT)/relocs.txt; \
		grep -q 'R_X86_64_JUMP_SLOT.*exit' $(OUT)/relocs.txt; \
		$(READELF) -W -r $(OUT)/main_noweak | \
			grep -q 'R_X86_64_GLOB_DAT.*asm_log_value'; \
		grep -q '<puts@plt>:' $(OUT)/plt.txt; \
		grep -q '<exit@plt>:' $(OUT)/plt.txt; \
		echo "17-linking-plt-got: weak symbol and PLT/GOT OK"

leaks:
	@echo "17-linking-plt-got: no C99 heap stands, nothing to sanitize"

clean:
	rm -rf $(OUT)
