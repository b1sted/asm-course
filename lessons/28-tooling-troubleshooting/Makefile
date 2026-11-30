# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Lesson 28: environment diagnostics — tabs in Makefiles, CRLF, strip and git attributes.

CC := gcc
CFLAGS := -std=c99 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Werror -pedantic
CFLAGS += -g -O0
OUT := build
LAB := broken-lab

.PHONY: build test leaks clean

build: $(OUT)/symbols $(OUT)/symbols_stripped

$(OUT)/symbols: $(LAB)/symbols.c
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -o $@ $<

$(OUT)/symbols_stripped: $(OUT)/symbols
	cp $< $@
	strip $@

test: build
	@set -eu; \
		make -f $(LAB)/Makefile.fixed | grep -qx 'fixed'; \
		if make -f $(LAB)/Makefile.broken >/dev/null 2>$(OUT)/broken.err; then \
			echo "Makefile.broken unexpectedly built"; \
			exit 1; \
		fi; \
		grep -Fq 'missing separator' $(OUT)/broken.err; \
		file $(LAB)/hello_crlf | grep -Fq 'CRLF'; \
		if $(LAB)/hello_crlf >/dev/null 2>$(OUT)/crlf.err; then \
			echo "CRLF script unexpectedly ran"; \
			exit 1; \
		fi; \
		grep -Eq 'bad interpreter|not found' $(OUT)/crlf.err; \
		nm $(OUT)/symbols | grep -Fq 'tooling_marker'; \
		nm $(OUT)/symbols_stripped >$(OUT)/nm.out 2>&1 || true; \
		grep -Fq 'no symbols' $(OUT)/nm.out; \
		readelf -SW $(OUT)/symbols | grep -Fq '.symtab'; \
		if readelf -SW $(OUT)/symbols_stripped | grep -Fq '.symtab'; then \
			echo "stripped binary still has .symtab"; \
			exit 1; \
		fi; \
		test "$$($(OUT)/symbols_stripped)" = '43'; \
		echo "28-tooling-troubleshooting: environment diagnostics OK"

leaks:
	@mkdir -p $(OUT)
	$(CC) $(CFLAGS) -fsanitize=address,undefined -fno-omit-frame-pointer \
		-o $(OUT)/symbols_asan $(LAB)/symbols.c
	@set -eu; \
		test "$$($(OUT)/symbols_asan)" = '43'; \
		echo "28-tooling-troubleshooting: ASan/UBSan clean"

clean:
	rm -rf $(OUT)
