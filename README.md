<h3 align="center">x86-64 Assembly after C99</h3>

<p align="center">
    <strong>
    29 lessons on what C99 turns into after the compiler:<br>
    registers, memory, the stack, the System V ABI, debugging, and the real
    cost of instructions.
    </strong>
</p>

<p align="center">
    <a href="https://github.com/b1sted/asm-course/actions/workflows/ci.yml">
        <img src="https://img.shields.io/github/actions/workflow/status/b1sted/asm-course/ci.yml?style=flat-square&label=CI" alt="CI">
    </a>
    <a href="https://basted.dev/assembly/">
        <img src="https://img.shields.io/badge/Course-basted.dev-3B82F6?style=flat-square" alt="Course">
    </a>
    <a href="#licenses">
        <img src="https://img.shields.io/badge/Code-PolyForm--Noncommercial--1.0.0-yellow?style=flat-square" alt="Code license">
    </a>
    <a href="LICENSE-CONTENT">
        <img src="https://img.shields.io/badge/Content-CC%20BY--NC%204.0-lightgrey?style=flat-square" alt="Content license">
    </a>
</p>

<p align="center">
    <a href="#about-the-course">About the course</a> •
    <a href="#key-ideas">Key ideas</a> •
    <a href="#course-roadmap">Roadmap</a> •
    <a href="#repository-structure">Structure</a> •
    <a href="#requirements">Requirements</a> •
    <a href="#build-and-tests">Build</a> •
    <a href="#ci">CI</a> •
    <a href="#licenses">Licenses</a>
</p>

<hr>

Sources, C99 testbeds, automated tests, and the CI matrix for the course
[x86-64 Assembly for C99 Programmers](https://basted.dev/assembly/).

> A Russian-language snapshot of this repository is kept in the
> [`ru` branch](https://github.com/b1sted/asm-course/tree/ru).

## About the course

The course is written for developers who already program in C99 and want to
understand what the compiler turns their code into. Rather than treating x86-64
as a list of mnemonics to memorize, it approaches it as a working tool: you read
`gcc -S` output, inspect registers and memory in GDB, trace system calls with
`strace`, and measure instruction costs on real hardware.

Each lesson is one central idea, a self-contained testbed, and verifiable facts
from the terminal. Every dump, exit code, and listing in the articles is captured
from code that was actually built, not written "roughly like this".

The material is split into stages: first the terminal, `nasm`, and `gdb -batch`
become familiar tools, then memory and the stack appear, followed by the OS
boundary and algorithms, and only at the end the bridge to C99, the ABI, the
compiler, and the hardware. The early lessons do not require holding all of
x86-64 in your head at once.

## Key ideas

- **The `rax/eax/ax/ah/al` register window is one physical location.** Writing
  to `eax` zeroes the upper 32 bits of `rax`, and `mov r8b, ah` does not
  assemble: `ah` is unavailable in instructions with a REX prefix.
- **`syscall` clobbers `rcx` and `r11`** — the kernel uses them for the return
  address and `RFLAGS`, so an argument left in `rcx` is lost.
- **`inc` does not touch `CF`.** The carry from the previous operation survives,
  and multi-byte addition that uses `inc` between the parts breaks.
- **`jg` and `ja` are different instructions on the same bytes.** The same
  `cmp` followed by a jump interprets signed and unsigned operands differently.
- **`movaps` faults on an unaligned `rsp`**, and `printf` requires `al` to hold
  the number of vector arguments — the System V AMD64 ABI does not forgive
  details.
- **10 MiB in `.bss` takes no disk space**, but it does take virtual address
  space; a page appears only after the first touch.
- **`loop` is slower than `dec` + `jnz`**, and a predictable branch is cheaper
  than `cmov`: instruction cost is determined by the pipeline, not by mnemonic
  length.
- **`lock cmpxchg` holds the cache line, and `futex` is needed only for
  sleeping.** Atomicity and locking are different problems solved by different
  means.

## Course roadmap

| Stage | Lessons | What is inside |
| :--- | :--- | :--- |
| Orientation and build | [00](https://basted.dev/assembly/00-intro/)–[02](https://basted.dev/assembly/02-terminal-tools/) | The path from C99 to ELF, `nasm`, `ld`, `gcc`, `readelf`, `objdump`, `nm`, `xxd` |
| First instructions and the debugger | [03](https://basted.dev/assembly/03-registers/)–[05](https://basted.dev/assembly/05-gdb-basics/) | Registers, `_start`, `syscall`, breakpoints, `stepi`, reading memory in GDB |
| Data, control flow, and memory | [06](https://basted.dev/assembly/06-memory-data/)–[11](https://basted.dev/assembly/11-addressing-arrays/) | `.rodata`/`.data`/`.bss`, little-endian, `RFLAGS`, `jcc`, the stack, the `rbp` frame, SIB |
| The OS boundary and algorithms | [12](https://basted.dev/assembly/12-syscalls-and-vfs/)–[16](https://basted.dev/assembly/16-float-x87-sse2/) | VFS and `errno`, `argc`/`argv`/`envp`, strings and numbers, `RDX:RAX`, IEEE 754, x87/SSE2 |
| C99 ↔ x86-64 | [17](https://basted.dev/assembly/17-linking-plt-got/)–[19](https://basted.dev/assembly/19-c-to-asm/) | `global`/`extern`/`weak`, PLT/GOT, the System V ABI, reading `gcc -O0/-O2` |
| How hardware actually works | [20](https://basted.dev/assembly/20-optimization/)–[23](https://basted.dev/assembly/23-cpu-atomics/) | The pipeline and `cmov`, magic division, BMI, AVX2, `mmap`, `lock cmpxchg`, `futex`, TLS |
| Reference and diagnostics | [24](https://basted.dev/assembly/24-cheatsheet/)–[28](https://basted.dev/assembly/28-tooling-troubleshooting/) | Cheatsheet, ISA matrix, top mistakes, watchpoints, CFI, `perf`, environment troubleshooting |

### All lessons

| # | Lesson | Article | Sources |
| :---: | :--- | :--- | :--- |
| 00 | Why read assembly in 2026 | [read](https://basted.dev/assembly/00-intro/) | [`lessons/00-intro`](lessons/00-intro) |
| 01 | Building and the path to ELF | [read](https://basted.dev/assembly/01-setup/) | [`lessons/01-setup`](lessons/01-setup) |
| 02 | X-raying a binary in the terminal | [read](https://basted.dev/assembly/02-terminal-tools/) | [`lessons/02-terminal-tools`](lessons/02-terminal-tools) |
| 03 | x86-64 registers and `mov` | [read](https://basted.dev/assembly/03-registers/) | [`lessons/03-registers`](lessons/03-registers) |
| 04 | The first program: `_start` and `syscall` | [read](https://basted.dev/assembly/04-first-program/) | [`lessons/04-first-program`](lessons/04-first-program) |
| 05 | The GDB debugger | [read](https://basted.dev/assembly/05-gdb-basics/) | [`lessons/05-gdb-basics`](lessons/05-gdb-basics) |
| 06 | Bytes in memory and little-endian | [read](https://basted.dev/assembly/06-memory-data/) | [`lessons/06-memory-data`](lessons/06-memory-data) |
| 07 | Arithmetic, bits, and `RFLAGS` | [read](https://basted.dev/assembly/07-arithmetic-flags/) | [`lessons/07-arithmetic-flags`](lessons/07-arithmetic-flags) |
| 08 | Branching and loops | [read](https://basted.dev/assembly/08-control-flow/) | [`lessons/08-control-flow`](lessons/08-control-flow) |
| 09 | Virtual memory and the stack | [read](https://basted.dev/assembly/09-stack/) | [`lessons/09-stack`](lessons/09-stack) |
| 10 | Functions, recursion, and tail calls | [read](https://basted.dev/assembly/10-functions/) | [`lessons/10-functions`](lessons/10-functions) |
| 11 | Arrays, structs, and SIB addressing | [read](https://basted.dev/assembly/11-addressing-arrays/) | [`lessons/11-addressing-arrays`](lessons/11-addressing-arrays) |
| 12 | The OS boundary: `syscall` and VFS | [read](https://basted.dev/assembly/12-syscalls-and-vfs/) | [`lessons/12-syscalls-and-vfs`](lessons/12-syscalls-and-vfs) |
| 13 | The startup stack: `argc`, `argv`, `envp` | [read](https://basted.dev/assembly/13-command-line-args/) | [`lessons/13-command-line-args`](lessons/13-command-line-args) |
| 14 | Strings and numbers: `strlen`, `atoi`, `itoa` | [read](https://basted.dev/assembly/14-strings-numbers/) | [`lessons/14-strings-numbers`](lessons/14-strings-numbers) |
| 15 | 128-bit arithmetic | [read](https://basted.dev/assembly/15-128bit-arithmetic/) | [`lessons/15-128bit-arithmetic`](lessons/15-128bit-arithmetic) |
| 16 | IEEE 754, x87, and SSE2 | [read](https://basted.dev/assembly/16-float-x87-sse2/) | [`lessons/16-float-x87-sse2`](lessons/16-float-x87-sse2) |
| 17 | Modules, linking, and PLT/GOT | [read](https://basted.dev/assembly/17-linking-plt-got/) | [`lessons/17-linking-plt-got`](lessons/17-linking-plt-got) |
| 18 | The System V AMD64 ABI | [read](https://basted.dev/assembly/18-system-v-abi/) | [`lessons/18-system-v-abi`](lessons/18-system-v-abi) |
| 19 | C99 → ASM: `gcc -O0/-O2` | [read](https://basted.dev/assembly/19-c-to-asm/) | [`lessons/19-c-to-asm`](lessons/19-c-to-asm) |
| 20 | The pipeline, branches, and instruction cost | [read](https://basted.dev/assembly/20-optimization/) | [`lessons/20-optimization`](lessons/20-optimization) |
| 21 | Vector SIMD: AVX2 | [read](https://basted.dev/assembly/21-simd-avx2/) | [`lessons/21-simd-avx2`](lessons/21-simd-avx2) |
| 22 | Virtual memory: `mmap` and an arena | [read](https://basted.dev/assembly/22-mmap-allocator/) | [`lessons/22-mmap-allocator`](lessons/22-mmap-allocator) |
| 23 | Atomicity: `lock cmpxchg`, `futex`, TLS | [read](https://basted.dev/assembly/23-cpu-atomics/) | [`lessons/23-cpu-atomics`](lessons/23-cpu-atomics) |
| 24 | x86-64 and System V ABI cheatsheet | [read](https://basted.dev/assembly/24-cheatsheet/) | [`lessons/24-cheatsheet`](lessons/24-cheatsheet) |
| 25 | The ISA matrix: CPUID and XCR0 | [read](https://basted.dev/assembly/25-isa-matrix/) | [`lessons/25-isa-matrix`](lessons/25-isa-matrix) |
| 26 | Top mistakes in ASM and GDB | [read](https://basted.dev/assembly/26-common-errors/) | [`lessons/26-common-errors`](lessons/26-common-errors) |
| 27 | Advanced debugging and profiling | [read](https://basted.dev/assembly/27-advanced-debugging/) | [`lessons/27-advanced-debugging`](lessons/27-advanced-debugging) |
| 28 | Environment troubleshooting and workflow | [read](https://basted.dev/assembly/28-tooling-troubleshooting/) | [`lessons/28-tooling-troubleshooting`](lessons/28-tooling-troubleshooting) |

Each lesson lives in `lessons/NN-slug/` and contains its own `Makefile`,
testbed sources, and automated tests. The directory contract is described in
[`lessons/README.md`](lessons/README.md).

## Repository structure

```text
.
├── lessons/
│   ├── 00-intro/ … 28-tooling-troubleshooting/
│   │   ├── Makefile            # build, test, leaks, clean targets
│   │   └── *.asm, *.c, *.h     # lesson testbeds and checks
│   └── README.md               # lesson directory contract
├── tests/
│   ├── lint_style.py           # SPDX, C99, NASM, and Markdown checks
│   └── run_all.sh              # full local run, mirroring CI
├── scripts/
│   └── cpu_features.c          # ISA matrix probe via CPUID and XCR0
├── .github/
│   └── workflows/ci.yml        # Ubuntu, Debian, Fedora, and Arch Linux
├── Makefile                    # unified build and check targets
├── CODE_STYLEGUIDE.md          # C99, NASM, and license header rules
├── LICENSE                     # PolyForm Noncommercial 1.0.0 (code)
└── LICENSE-CONTENT             # CC BY-NC 4.0 (texts and documentation)
```

## Requirements

The required set for Linux x86-64:

- **`nasm` 2.15+** — listings are verified on 2.15 and 3.x;
- **`gcc`** with `-std=c99` and `-fsanitize=address,undefined` support;
- **binutils**: `ld`, `objdump`, `readelf`, `nm`, `size`, `strip`;
- **`gdb`**, **`strace`**, **`xxd`**, **`file`**, **`make`**, **`python3`**;
- **`clang-format`** for checking C99 formatting;
- **`cppcheck`** for static analysis in `make lint`.

Optional: `perf`, `dmesg`, `clang-tidy`. If the environment does not allow
`perf` or `dmesg`, the lessons use available substitutes (`gdb`, `strace`,
`echo $?`, `clock_gettime(CLOCK_MONOTONIC, ...)`) and state this explicitly in
the text.

Lesson 21 requires an AVX2-capable CPU and a working `CPUID`. Lesson 25 checks
only `SSE2`, `XCR0`, and the correctness of `x86-64-v1..v4` level detection, so
it does not require AVX2. The lesson 21 code builds without AVX2 as well, but the
absolute measurement numbers will differ.

## Build and tests

The root `Makefile` invokes the same-named targets in every
`lessons/*/Makefile`:

```bash
make format-check   # clang-format + indentation, line length, and GNU-stack in *.asm
make build          # build every testbed
make test           # run the automated tests: exit code, stdout, stderr
make leaks          # C99 testbeds under ASan/UBSan
make lint           # cppcheck + NASM and Markdown audit
make clean          # remove build artifacts
```

`format-check` additionally verifies SPDX headers, `default rel`, explicit
operand sizes, and `section .note.GNU-stack` in every `.asm` file. The full local
run mirrors CI:

```bash
./tests/run_all.sh
```

Each lesson is self-contained: it can be built and run on its own.

```bash
make -C lessons/21-simd-avx2 build
make -C lessons/21-simd-avx2 test
```

## CI

`.github/workflows/ci.yml` builds and checks the repository in four
environments: Ubuntu 24.04, Debian 13, Fedora, and Arch Linux. Each environment
runs `format-check`, `build`, `test`, `leaks`, and `lint`.

The matrix is responsible for the code building on different distributions and
`nasm` versions, and for the tests actually checking exit codes, `stdout`,
`stderr`, and testbed invariants. Timings are not published in CI: GitHub
Actions virtual machines do not provide reproducible measurements, so the
lesson measurements are taken on a dedicated testbed.

## Licenses

- **Code** (`lessons/**`, `tests/**`, `scripts/**`, `Makefile`, `.github/`) —
  [PolyForm Noncommercial 1.0.0](LICENSE). SPDX:
  `PolyForm-Noncommercial-1.0.0`.
- **Content and documentation** (`README.md`, `lessons/README.md`,
  `CODE_STYLEGUIDE.md`, course articles) — [CC BY-NC 4.0](LICENSE-CONTENT).
  SPDX: `CC-BY-NC-4.0`.

Commercial use without a separate permission from the author is not allowed.
The code in the article listings is distributed under PolyForm Noncommercial
1.0.0; the article texts themselves are under CC BY-NC 4.0.

Author: **Nikita Mandrykin** · [basted.dev](https://basted.dev)
