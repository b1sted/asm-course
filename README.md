# asm-course

Учебный репозиторий курса «x86-64 изнутри»: строгий C99 и NASM для Linux
x86-64. Здесь лежат только код уроков, стенды, тесты и инфраструктура
проверки; статьи курса публикуются из отдельного репозитория сайта.

## Чему учит курс

- читать ассемблер, который генерирует компилятор C99;
- понимать регистры, память, стек, вызовы функций и System V AMD64 ABI;
- отлаживать и профилировать код через `gdb`, `objdump`, `readelf`, `strace`;
- видеть реальную стоимость инструкций, ветвлений, кэшей и системных вызовов.

Каждый урок — это одна центральная идея, воспроизводимый стенд и проверяемые
факты из терминала. Никаких «примерно так работает»: все дампы, коды возврата
и листинги в статьях снимаются с реально собранного кода.

## Структура репозитория

```text
lessons/
  NN-slug/          # код одного урока: Makefile, *.asm, *.c, тесты
tests/
  lint_style.py     # проверки C99/NASM/Markdown по CODE_STYLEGUIDE.md
  run_all.sh        # полный локальный прогон всех проверок
.github/workflows/
  ci.yml            # Ubuntu, Debian, Fedora, Arch Linux
Makefile            # единые цели сборки и проверки
```

Контракт каталога урока описан в [`lessons/README.md`](lessons/README.md).

## Требования

Обязательный набор для Linux x86-64:

- `nasm` 2.15+ (проверяется и на 3.x);
- `gcc` с поддержкой `-std=c99` и `-fsanitize=address,undefined`;
- `ld`, `objdump`, `readelf`, `nm` из binutils;
- `gdb`, `strace`, `xxd`, `make`, `python3`;
- `clang-format` для проверки форматирования C99;
- `cppcheck` для статического анализа (входит в `make lint`).

Опционально: `perf`, `dmesg`, `clang-tidy`. Если окружение не даёт прав на
`perf`/`dmesg`, уроки используют доступные замены (`gdb`, `strace`, `echo $?`,
`clock_gettime(CLOCK_MONOTONIC, ...)`) и явно фиксируют это в тексте.

## Команды

```bash
make format-check   # clang-format + отступы/длина строк/GNU-stack в *.asm
make build          # собрать все уроки
make test           # прогнать все тесты (exit code, stdout, stderr)
make leaks          # C99-стенды под ASan/UBSan
make lint           # cppcheck + аудит NASM и Markdown
make clean          # удалить артефакты сборки
```

`make` вызывает одноимённые цели в `lessons/*/Makefile`. Пока уроков нет,
цели завершаются успешно и печатают, что проверять нечего.

Полный локальный прогон:

```bash
./tests/run_all.sh
```

## Стиль кода

Источник истины — `CODE_STYLEGUIDE.md`:

- C99: `-std=c99 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Werror -pedantic`,
  4 пробела, 100 колонок, snake_case, фиксированные типы из `<stdint.h>`;
- NASM: `default rel`, 4 пробела, явный размер памяти, метки в колонке 0,
  `section .note.GNU-stack noalloc noexec nowrite progbits`;
- C99 ↔ ASM: функции на ассемблере имеют префикс `asm_`, соблюдают System V
  AMD64 ABI, сохраняют callee-saved регистры и выравнивание стека.

## CI

`.github/workflows/ci.yml` запускает `format-check`, `build`, `test`, `leaks`
и `lint` в четырёх окружениях: Ubuntu 24.04, Debian 13, Fedora 42 и
Arch Linux (актуальный образ).

## Лицензия

Репозиторий использует две лицензии:

- **Код** (`lessons/**`, `tests/**`, `Makefile`, CI) — PolyForm Noncommercial
  License 1.0.0, официальный SPDX: `PolyForm-Noncommercial-1.0.0`.
  Полный текст — в [`LICENSE`](LICENSE).
- **Контент и документация** (`README.md`, `lessons/README.md`, статьи курса) —
  Creative Commons Attribution-NonCommercial 4.0 International,
  официальный SPDX: `CC-BY-NC-4.0`. Текст лицензии:
  <https://creativecommons.org/licenses/by-nc/4.0/legalcode>.

Код в листингах статей распространяется по PolyForm Noncommercial 1.0.0;
сами тексты статей — по CC BY-NC 4.0.
