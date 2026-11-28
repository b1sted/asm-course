# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Корневой Makefile — точка входа сборки: у каждого урока свой Makefile
# с целями build/test/leaks/clean. Он лишь вызывает их в каждом уроке
# и запускает проверки стиля по всему репозиторию.

SHELL := /bin/sh
PYTHON ?= python3

LESSON_DIRS := $(sort $(patsubst %/Makefile,%,$(wildcard lessons/*/Makefile)))

.DEFAULT_GOAL := help
.PHONY: all help format-check build test leaks lint clean

all: format-check build test

help:
	@printf '%s\n' \
		'asm-course targets:' \
		'  make format-check  clang-format + NASM/Markdown style checks' \
		'  make build         build every lesson' \
		'  make test          run every lesson test suite' \
		'  make leaks         run C99 benches under ASan/UBSan' \
		'  make lint          cppcheck + NASM/Markdown audit' \
		'  make clean         remove build artifacts' \
		'' \
		'Lesson directories are discovered from lessons/*/Makefile.'

# Запустить цель во всех каталогах уроков, где она объявлена.
# Благодаря пробному запуску (-n) отсутствие необязательных целей не срывает обход.
define run_in_lessons
	@set -eu; \
	dirs='$(LESSON_DIRS)'; \
	if [ -z "$$dirs" ]; then \
		echo "[$(1)] no lessons found"; \
		exit 0; \
	fi; \
	for dir in $$dirs; do \
		if $(MAKE) --no-print-directory -s -C "$$dir" -n "$(1)" >/dev/null 2>&1; then \
			echo "[$(1)] $$dir"; \
			$(MAKE) --no-print-directory -C "$$dir" "$(1)"; \
		fi; \
	done
endef

format-check:
	@$(PYTHON) tests/lint_style.py --no-cppcheck

build:
	$(call run_in_lessons,build)

test:
	$(call run_in_lessons,test)

leaks:
	$(call run_in_lessons,leaks)

lint:
	@$(PYTHON) tests/lint_style.py --no-clang-format

clean:
	$(call run_in_lessons,clean)
	@rm -rf tests/__pycache__
