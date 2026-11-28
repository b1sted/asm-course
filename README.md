<h3 align="center">Ассемблер x86-64 после C99</h3>

<p align="center">
    <strong>
    29 уроков о том, во что превращается C99 после компилятора:<br>
    регистры, память, стек, System V ABI, отладка и реальная цена инструкций.
    </strong>
</p>

<p align="center">
    <a href="https://github.com/b1sted/asm-course/actions/workflows/ci.yml">
        <img src="https://img.shields.io/github/actions/workflow/status/b1sted/asm-course/ci.yml?style=flat-square&label=CI" alt="CI">
    </a>
    <a href="https://basted.ru/assembly">
        <img src="https://img.shields.io/badge/Курс-basted.ru-3B82F6?style=flat-square" alt="Курс">
    </a>
    <a href="#лицензии">
        <img src="https://img.shields.io/badge/Код-PolyForm--Noncommercial--1.0.0-yellow?style=flat-square" alt="Лицензия кода">
    </a>
    <a href="LICENSE-CONTENT">
        <img src="https://img.shields.io/badge/Контент-CC%20BY--NC%204.0-lightgrey?style=flat-square" alt="Лицензия контента">
    </a>
</p>

<p align="center">
    <a href="#о-курсе">О курсе</a> •
    <a href="#ключевые-идеи">Ключевые идеи</a> •
    <a href="#маршрут-курса">Маршрут</a> •
    <a href="#структура-репозитория">Структура</a> •
    <a href="#требования">Требования</a> •
    <a href="#сборка-и-тесты">Сборка</a> •
    <a href="#ci">CI</a> •
    <a href="#лицензии">Лицензии</a>
</p>

<hr>

Репозиторий с кодом, C99-стендами, автотестами и матрицей CI к курсу
[«Ассемблер x86-64 после C99»](https://basted.ru/assembly).

## О курсе

Курс написан для тех, кто уже программирует на C99 и хочет понимать, во что
компилятор превращает их код. x86-64 здесь разбирается не как набор мнемоник
для заучивания, а как рабочий инструмент: вы читаете выхлоп `gcc -S`, смотрите
регистры и память в GDB, проверяете системные вызовы через `strace` и измеряете
стоимость инструкций на реальном процессоре.

Каждый урок — это одна центральная идея, самодостаточный стенд и проверяемые
факты из терминала. Все дампы, коды возврата и листинги в статьях снимаются с
реально собранного кода, а не пишутся «примерно так».

Материал разбит на четыре этапа: сначала терминал, `nasm` и `gdb -batch`
становятся привычными инструментами, затем появляются память и стек, потом
граница с ОС и алгоритмы, и только в конце — мост с C99, ABI, компилятор и
железо. Ранние уроки не требуют держать в голове весь x86-64 сразу.

## Ключевые идеи

- **Регистровое окно `rax/eax/ax/ah/al` — это одно физическое место.** Запись
  в `eax` обнуляет старшие 32 бита `rax`, а `mov r8b, ah` не собирается: `ah`
  недоступен в инструкциях с REX-префиксом.
- **`syscall` затирает `rcx` и `r11`** — ядро использует их для адреса
  возврата и `RFLAGS`, поэтому аргумент, оставленный в `rcx`, теряется.
- **`inc` не трогает `CF`.** Перенос сохраняется от предыдущей операции, и
  многобайтное сложение с `inc` между частями ломается.
- **`jg` и `ja` — разные инструкции на одних и тех же байтах.** Один и тот же
  `cmp` после перехода трактует знаковые и беззнаковые операнды по-разному.
- **`movaps` падает на невыровненном `rsp`**, а `printf` требует `al` для
  числа векторных аргументов — System V AMD64 ABI не прощает мелочей.
- **10 МиБ в `.bss` не занимают места на диске**, но занимают виртуальное
  адресное пространство; страница появляется только после первого касания.
- **`loop` медленнее, чем `dec` + `jnz`**, а предсказуемая ветка дешевле
  `cmov`: цена инструкции определяется конвейером, а не длиной мнемоники.
- **`lock cmpxchg` удерживает кэш-линию, а `futex` нужен только для сна.**
  Атомарность и блокировка — разные задачи, и решаются они разными средствами.

## Маршрут курса

| Этап | Уроки | Что внутри |
| :--- | :--- | :--- |
| Ориентация и сборка | [00](https://basted.ru/assembly/00-intro/)–[02](https://basted.ru/assembly/02-terminal-tools/) | Путь от C99 до ELF, `nasm`, `ld`, `gcc`, `readelf`, `objdump`, `nm`, `xxd` |
| Первые инструкции и отладчик | [03](https://basted.ru/assembly/03-registers/)–[05](https://basted.ru/assembly/05-gdb-basics/) | Регистры, `_start`, `syscall`, breakpoints, `stepi`, чтение памяти в GDB |
| Данные, управление и память | [06](https://basted.ru/assembly/06-memory-data/)–[11](https://basted.ru/assembly/11-addressing-arrays/) | `.rodata`/`.data`/`.bss`, Little-Endian, `RFLAGS`, `jcc`, стек, кадр `rbp`, SIB |
| Граница с ОС и алгоритмы | [12](https://basted.ru/assembly/12-syscalls-and-vfs/)–[16](https://basted.ru/assembly/16-float-x87-sse2/) | VFS и `errno`, `argc`/`argv`/`envp`, строки и числа, `RDX:RAX`, IEEE 754, x87/SSE2 |
| C99 ↔ x86-64 | [17](https://basted.ru/assembly/17-linking-plt-got/)–[19](https://basted.ru/assembly/19-c-to-asm/) | `global`/`extern`/`weak`, PLT/GOT, System V ABI, чтение `gcc -O0/-O2` |
| Как реально работает железо | [20](https://basted.ru/assembly/20-optimization/)–[23](https://basted.ru/assembly/23-cpu-atomics/) | Конвейер и `cmov`, магическое деление, BMI, AVX2, `mmap`, `lock cmpxchg`, `futex`, TLS |
| Справочный и диагностический блок | [24](https://basted.ru/assembly/24-cheatsheet/)–[28](https://basted.ru/assembly/28-tooling-troubleshooting/) | Шпаргалка, ISA-матрица, топ ошибок, watchpoints, CFI, `perf`, диагностика окружения |

### Все уроки

| # | Урок | Статья | Исходники |
| :---: | :--- | :--- | :--- |
| 00 | Зачем читать ассемблер в 2026 | [читать](https://basted.ru/assembly/00-intro/) | [`lessons/00-intro`](https://github.com/b1sted/asm-course/tree/main/lessons/00-intro) |
| 01 | Сборка и путь до ELF | [читать](https://basted.ru/assembly/01-setup/) | [`lessons/01-setup`](https://github.com/b1sted/asm-course/tree/main/lessons/01-setup) |
| 02 | Терминальный рентген бинарника | [читать](https://basted.ru/assembly/02-terminal-tools/) | [`lessons/02-terminal-tools`](https://github.com/b1sted/asm-course/tree/main/lessons/02-terminal-tools) |
| 03 | Регистры x86-64 и `mov` | [читать](https://basted.ru/assembly/03-registers/) | [`lessons/03-registers`](https://github.com/b1sted/asm-course/tree/main/lessons/03-registers) |
| 04 | Первая программа: `_start` и `syscall` | [читать](https://basted.ru/assembly/04-first-program/) | [`lessons/04-first-program`](https://github.com/b1sted/asm-course/tree/main/lessons/04-first-program) |
| 05 | Отладчик GDB | [читать](https://basted.ru/assembly/05-gdb-basics/) | [`lessons/05-gdb-basics`](https://github.com/b1sted/asm-course/tree/main/lessons/05-gdb-basics) |
| 06 | Байты в памяти и Little-Endian | [читать](https://basted.ru/assembly/06-memory-data/) | [`lessons/06-memory-data`](https://github.com/b1sted/asm-course/tree/main/lessons/06-memory-data) |
| 07 | Арифметика, биты и `RFLAGS` | [читать](https://basted.ru/assembly/07-arithmetic-flags/) | [`lessons/07-arithmetic-flags`](https://github.com/b1sted/asm-course/tree/main/lessons/07-arithmetic-flags) |
| 08 | Ветвления и циклы | [читать](https://basted.ru/assembly/08-control-flow/) | [`lessons/08-control-flow`](https://github.com/b1sted/asm-course/tree/main/lessons/08-control-flow) |
| 09 | Виртуальная память и стек | [читать](https://basted.ru/assembly/09-stack/) | [`lessons/09-stack`](https://github.com/b1sted/asm-course/tree/main/lessons/09-stack) |
| 10 | Функции, рекурсия и хвостовой вызов | [читать](https://basted.ru/assembly/10-functions/) | [`lessons/10-functions`](https://github.com/b1sted/asm-course/tree/main/lessons/10-functions) |
| 11 | Массивы, структуры и SIB-адресация | [читать](https://basted.ru/assembly/11-addressing-arrays/) | [`lessons/11-addressing-arrays`](https://github.com/b1sted/asm-course/tree/main/lessons/11-addressing-arrays) |
| 12 | Граница с ОС: `syscall` и VFS | [читать](https://basted.ru/assembly/12-syscalls-and-vfs/) | [`lessons/12-syscalls-and-vfs`](https://github.com/b1sted/asm-course/tree/main/lessons/12-syscalls-and-vfs) |
| 13 | Стартовый стек: `argc`, `argv`, `envp` | [читать](https://basted.ru/assembly/13-command-line-args/) | [`lessons/13-command-line-args`](https://github.com/b1sted/asm-course/tree/main/lessons/13-command-line-args) |
| 14 | Строки и числа: `strlen`, `atoi`, `itoa` | [читать](https://basted.ru/assembly/14-strings-numbers/) | [`lessons/14-strings-numbers`](https://github.com/b1sted/asm-course/tree/main/lessons/14-strings-numbers) |
| 15 | 128-битная арифметика | [читать](https://basted.ru/assembly/15-128bit-arithmetic/) | [`lessons/15-128bit-arithmetic`](https://github.com/b1sted/asm-course/tree/main/lessons/15-128bit-arithmetic) |
| 16 | IEEE 754, x87 и SSE2 | [читать](https://basted.ru/assembly/16-float-x87-sse2/) | [`lessons/16-float-x87-sse2`](https://github.com/b1sted/asm-course/tree/main/lessons/16-float-x87-sse2) |
| 17 | Модули, линковка и PLT/GOT | [читать](https://basted.ru/assembly/17-linking-plt-got/) | [`lessons/17-linking-plt-got`](https://github.com/b1sted/asm-course/tree/main/lessons/17-linking-plt-got) |
| 18 | System V AMD64 ABI | [читать](https://basted.ru/assembly/18-system-v-abi/) | [`lessons/18-system-v-abi`](https://github.com/b1sted/asm-course/tree/main/lessons/18-system-v-abi) |
| 19 | C99 → ASM: `gcc -O0/-O2` | [читать](https://basted.ru/assembly/19-c-to-asm/) | [`lessons/19-c-to-asm`](https://github.com/b1sted/asm-course/tree/main/lessons/19-c-to-asm) |
| 20 | Конвейер, ветвления и цена инструкций | [читать](https://basted.ru/assembly/20-optimization/) | [`lessons/20-optimization`](https://github.com/b1sted/asm-course/tree/main/lessons/20-optimization) |
| 21 | Векторный SIMD: AVX2 | [читать](https://basted.ru/assembly/21-simd-avx2/) | [`lessons/21-simd-avx2`](https://github.com/b1sted/asm-course/tree/main/lessons/21-simd-avx2) |
| 22 | Виртуальная память: `mmap` и арена | [читать](https://basted.ru/assembly/22-mmap-allocator/) | [`lessons/22-mmap-allocator`](https://github.com/b1sted/asm-course/tree/main/lessons/22-mmap-allocator) |
| 23 | Атомарность: `lock cmpxchg`, `futex`, TLS | [читать](https://basted.ru/assembly/23-cpu-atomics/) | [`lessons/23-cpu-atomics`](https://github.com/b1sted/asm-course/tree/main/lessons/23-cpu-atomics) |
| 24 | Шпаргалка x86-64 и System V ABI | [читать](https://basted.ru/assembly/24-cheatsheet/) | [`lessons/24-cheatsheet`](https://github.com/b1sted/asm-course/tree/main/lessons/24-cheatsheet) |
| 25 | ISA-матрица: CPUID и XCR0 | [читать](https://basted.ru/assembly/25-isa-matrix/) | [`lessons/25-isa-matrix`](https://github.com/b1sted/asm-course/tree/main/lessons/25-isa-matrix) |
| 26 | Топ ошибок в ASM и GDB | [читать](https://basted.ru/assembly/26-common-errors/) | [`lessons/26-common-errors`](https://github.com/b1sted/asm-course/tree/main/lessons/26-common-errors) |
| 27 | Продвинутая отладка и профайлинг | [читать](https://basted.ru/assembly/27-advanced-debugging/) | [`lessons/27-advanced-debugging`](https://github.com/b1sted/asm-course/tree/main/lessons/27-advanced-debugging) |
| 28 | Диагностика окружения и рабочий цикл | [читать](https://basted.ru/assembly/28-tooling-troubleshooting/) | [`lessons/28-tooling-troubleshooting`](https://github.com/b1sted/asm-course/tree/main/lessons/28-tooling-troubleshooting) |

Каждый урок живёт в `lessons/NN-slug/` и содержит собственный `Makefile`,
исходники стендов и автотесты. Контракт каталога описан в
[`lessons/README.md`](lessons/README.md).

## Структура репозитория

```text
.
├── lessons/
│   ├── 00-intro/ … 28-tooling-troubleshooting/
│   │   ├── Makefile            # build, test, leaks, clean
│   │   └── *.asm, *.c, *.h     # стенды урока и проверки
│   └── README.md               # контракт каталога урока
├── tests/
│   ├── lint_style.py           # SPDX, C99, NASM и Markdown-проверки
│   └── run_all.sh              # полный локальный прогон, как в CI
├── scripts/
│   └── cpu_features.c          # зонд матрицы ISA по CPUID и XCR0
├── .github/
│   └── workflows/ci.yml        # Ubuntu, Debian, Fedora и Arch Linux
├── Makefile                    # единые цели сборки и проверки
├── CODE_STYLEGUIDE.md          # правила C99, NASM и лицензионных заголовков
├── LICENSE                     # PolyForm Noncommercial 1.0.0 (код)
└── LICENSE-CONTENT             # CC BY-NC 4.0 (тексты и документация)
```

## Требования

Обязательный набор для Linux x86-64:

- **`nasm` 2.15+** — листинги проверены на 2.15 и 3.x;
- **`gcc`** с поддержкой `-std=c99` и `-fsanitize=address,undefined`;
- **binutils**: `ld`, `objdump`, `readelf`, `nm`, `size`, `strip`;
- **`gdb`**, **`strace`**, **`xxd`**, **`file`**, **`make`**, **`python3`**;
- **`clang-format`** для проверки форматирования C99;
- **`cppcheck`** для статического анализа в `make lint`.

Опционально: `perf`, `dmesg`, `clang-tidy`. Если окружение не даёт прав на
`perf` или `dmesg`, уроки используют доступные замены (`gdb`, `strace`,
`echo $?`, `clock_gettime(CLOCK_MONOTONIC, ...)`) и явно фиксируют это в тексте.

Для уроков 21 и 25 нужен процессор с AVX2 и работающий `CPUID`/`XCR0`.
Код соберётся и без AVX2, но абсолютные значения замеров будут другими.

## Сборка и тесты

Корневой `Makefile` вызывает одноимённые цели в каждом `lessons/*/Makefile`:

```bash
make format-check   # clang-format + отступы, длина строк и GNU-stack в *.asm
make build          # собрать все стенды
make test           # прогнать автотесты: exit code, stdout, stderr
make leaks          # C99-стенды под ASan/UBSan
make lint           # cppcheck + аудит NASM и Markdown
make clean          # удалить артефакты сборки
```

`format-check` дополнительно проверяет SPDX-заголовки, `default rel`, явные
размеры операндов и `section .note.GNU-stack` в каждом `.asm`-файле. Полный
локальный прогон совпадает с CI:

```bash
./tests/run_all.sh
```

Каждый урок самодостаточен: его можно собрать и запустить отдельно.

```bash
make -C lessons/21-simd-avx2 build
make -C lessons/21-simd-avx2 test
```

## CI

`.github/workflows/ci.yml` собирает и проверяет репозиторий в четырёх
окружениях: Ubuntu 24.04, Debian 13, Fedora и Arch Linux. В каждом
выполняются `format-check`, `build`, `test`, `leaks` и `lint`.

Матрица отвечает за то, что код собирается на разных дистрибутивах и
версиях `nasm`, а тесты действительно проверяют коды возврата, `stdout`,
`stderr` и инварианты стендов. Тайминги в CI не публикуются: виртуальные
машины GitHub Actions не дают воспроизводимых замеров, поэтому измерения
из уроков снимаются на выделенном стенде.

## Лицензии

- **Код** (`lessons/**`, `tests/**`, `scripts/**`, `Makefile`, `.github/`) —
  [PolyForm Noncommercial 1.0.0](LICENSE). SPDX:
  `PolyForm-Noncommercial-1.0.0`.
- **Контент и документация** (`README.md`, `lessons/README.md`,
  `CODE_STYLEGUIDE.md`, статьи курса) — [CC BY-NC 4.0](LICENSE-CONTENT).
  SPDX: `CC-BY-NC-4.0`.

Коммерческое использование без отдельного разрешения автора не допускается.
Код в листингах статей распространяется по PolyForm Noncommercial 1.0.0;
сами тексты статей — по CC BY-NC 4.0.

Автор: **Никита Мандрыкин** · [basted.ru](https://basted.ru)
