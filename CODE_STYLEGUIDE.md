# CODE_STYLEGUIDE.md — C99 and NASM x86-64 code standards for the course

This document defines the single set of formatting, typing, safety, and review
rules for all code in the course repository (`C99` + `NASM x86-64`).

---

## Part I. C99 Engineering Style Guide (based on `textfetch`)

### 1. Language standard and build flags
- Strict **ISO C99** (`-std=c99`) + **POSIX.1-2008** (`-D_POSIX_C_SOURCE=200809L`).
- Mandatory warning flags: `-Wall -Wextra -Werror -pedantic`.
- C11+ features and GNU extensions are **forbidden**:
  - `_Generic`, `_Static_assert`, `<threads.h>`, `<stdatomic.h>`;
  - anonymous structs and unions;
  - variable-length arrays (**VLA**) — only compile-time constants or the heap with an explicitly passed `capacity`;
  - statement expressions (`({...})`), nested functions, `typeof`.
- Multi-threading in testbeds (lesson 23) uses POSIX `<pthread.h>`.
- Examples that **intentionally** demonstrate a crash or UB (for example, a
  500 MiB stack overflow or a signed `char` bug) go into separate files with the
  `ub_` prefix / `_bad.c` suffix and a first-line comment explaining why the file
  is exempt from `-Werror`.

### 2. Course repository structure
Unlike a monolithic application, the code is organized by lesson:

```text
lessons/
  00-intro/
  01-setup/
  ...
  22-cpu-atomics/
    Makefile
    atomics.asm
    atomics_test.c
tests/
  lint_style.py       # style checks for .asm and .md
  run_all.sh          # full build and test run
```

### 2.1. License header (mandatory)

Course code is distributed under the **PolyForm Noncommercial License 1.0.0**
(official SPDX: `PolyForm-Noncommercial-1.0.0`). Texts, documentation, and
articles are under **Creative Commons Attribution-NonCommercial 4.0
International** (official SPDX: `CC-BY-NC-4.0`).

In every code file, the first line is the SPDX identifier and the second line is
strictly empty. An empty line contains only a newline character: no spaces, no
comments, no code.

| File type | Line 1 | Line 2 |
|---|---|---|
| C99 (`.c`, `.h`) and GNU as (`.S`) | `/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */` | empty |
| NASM (`.asm`, `.inc`) | `; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0` | empty |
| Python (`.py`) | `# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0` | empty |

Any SPDX identifier other than those listed above is forbidden. Python files do
not put a shebang before the SPDX line: scripts are run explicitly via
`python3 path/to/file.py`.

### 3. Naming and namespaces
- All identifiers, function names, and variables are strictly `snake_case`.
- Macros and compile-time constants are `SCREAMING_SNAKE_CASE`.
- Type names are `snake_case` with a `_t` suffix (for example, `arena_state_t`).
- `enum` members are `SCREAMING_SNAKE_CASE` with a module prefix.
- Functions exported across the C99 ↔ ASM boundary carry an explicit prefix:
  - assembly functions called from C99 → `asm_` (for example, `asm_clamp`, `asm_sum_array`, `asm_spin_lock`);
  - testbed helper functions → `test_` / `bench_` / the lesson prefix (except `main` and `static` functions inside one small file).

### 4. Formatting (checked by `clang-format`)
- Indentation is **4 spaces**. Tab characters in `.c`/`.h` are forbidden.
- Maximum line length is **100 characters**.
- K&R braces:
  - the opening brace of a function definition goes on a new line;
  - `if`, `for`, `while`, `switch`, `do`, `struct`, `enum`, `union` — on the same line;
  - `else` — on the same line as the closing `}`.
- **Braces are always mandatory**, even for a single statement inside `if`/`else`/`for`/`while`.
- The pointer asterisk is attached to the variable name: `const int32_t *arr`, `char *buf`.
- Do not align consecutive declarations or assignments with spaces.
- One statement per line (the comma operator is forbidden for chaining).

### 5. Data types
- `<stdint.h>` is mandatory: for all data crossing module, file, syscall, and assembly boundaries, use **only fixed-width types** (`int8_t`, `uint8_t`, `int16_t`, `uint16_t`, `int32_t`, `uint32_t`, `int64_t`, `uint64_t`).
- `size_t` is used for object sizes, buffer capacities, indices, and counters.
- `bool` from `<stdbool.h>` is used for boolean values.
- A bare `int` is allowed **only** for:
  - `main` return codes / POSIX API statuses;
  - handling `argc`/`argv`;
  - trivial local counters with a constant bound.
- Storing data in bare `long`, `unsigned long`, `short`, `unsigned short` is forbidden. If a POSIX/libc API requires `long`, the value is cast at the call site with an explicit range check.
- Type narrowing is always written as an explicit cast: `(int32_t)val`.
- Printing fixed-width types with `printf` is done only through `<inttypes.h>` macros (`PRId64`, `PRIu64`, `PRIx64`).

### 6. `const` correctness and memory safety
- All pointer parameters that the function does not write through are marked `const`: `const int32_t *arr`, `const char *path`.
- Never cast away `const`.
- Initialize **every** variable at declaration (`= NULL`, `= 0`, `= {0}`).
- Check the return value of every `malloc`/`calloc`, `open`/`read`/`write`/`close`, and `pthread_*`.
- After `free(ptr)`, set the pointer to `NULL` if it remains in scope.
- Format strings only with `snprintf` and an explicit capacity.
- Assignments inside conditions are forbidden (`if ((fd = open(...)) < 0)`).
- When acquiring more than one resource, use a **single exit point and `goto cleanup`** in reverse (LIFO) order:

```c
bool demo_copy_check(const char *path)
{
    int fd = -1;
    uint8_t *buf = NULL;
    bool ok = false;

    fd = open(path, O_RDONLY);
    if (fd < 0) {
        goto cleanup;
    }

    buf = malloc(4096);
    if (buf == NULL) {
        goto cleanup;
    }

    /* work with fd and buf */
    ok = true;

cleanup:
    free(buf);
    if (fd >= 0) {
        close(fd);
    }
    return ok;
}
```

### 7. `#include` order and headers
Headers in a `.c` file are included in groups separated by a blank line:
1. The module's own header (if any).
2. Standard C99 headers (`<inttypes.h>`, `<stdbool.h>`, `<stddef.h>`, `<stdint.h>`, `<stdio.h>`, `<stdlib.h>`).
3. POSIX headers (`<fcntl.h>`, `<pthread.h>`, `<sys/mman.h>`, `<unistd.h>`).
4. Project headers (`"common.h"`).

For `.h` files, classic include guards are mandatory (`#ifndef ... #define ... #endif`), not `#pragma once`.

---

## Part II. NASM x86-64 Engineering Style Guide

The goal of the NASM style is to make an assembly file **as readable as a
blueprint**: at a glance you should see where the data is, where function
boundaries are, where jump targets are, and which ABI contract the code follows.

### 1. Structure of an `.asm` file
The order of sections and directives is strictly top to bottom:

1. **File header** (line 1 is `; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0`, line 2 is strictly empty, then the file's purpose).
2. **`default rel`** — a mandatory directive (RIP-relative addressing by default, PIE compatibility, and warning-free NASM 3).
3. **Constants and macros** (`%define`, `equ`) and `extern` imports.
4. **Data sections** in this order: `section .rodata` → `section .data` → `section .bss` (omit empty sections).
5. **Code section:** `section .text` and `global` exports.
6. **Stack protection section** at the very end of **every** file, including standalone programs with `_start`:
   `section .note.GNU-stack noalloc noexec nowrite progbits`

### 2. Formatting and indentation (maximum clarity)
- **Indentation is 4 spaces.** Tabs are not used in `.asm` files (tabs remain only in `Makefile` recipes).
- **Maximum line length is 100 characters.**
- **Column 0 (no indentation):**
  - `default rel`, `%define`, `%include`, `section ...` directives;
  - all code labels (both global `asm_clamp:` and local `.loop:`, `.done:`) — this visually highlights every entry point and jump target in the left margin.
- **4-space indentation:**
  - **all data declarations** inside `section .rodata`, `section .data`, `section .bss` (matching the course's single standard);
  - **all instructions** inside `section .text`;
  - `global` and `extern` directives at the start of `section .text` — exactly 4 spaces, like instructions.
- **A colon after every label is mandatory** — both in `.text` (`_start:`, `.loop:`) and in `.data`/`.rodata`/`.bss` (`msg:`, `counter:`, `buf:`). This avoids NASM warnings and clearly separates the address name from a directive.
- **Spaces in instructions:** exactly 1 space after the mnemonic and 1 space after a comma (`mov rax, rdi`, `lea rsi, [buf]`, `mov eax, [rdi + rcx * 4 + 8]`). Do not pad spaces between the mnemonic and its operands.
- **Blank lines:** 1 blank line between logical blocks inside a function, and 2 blank lines (or a separator) between functions.
- **Blank lines around labels in `.text`:** a blank line goes **before** the label — it separates the previous logical block — and **not after the colon**. The first instruction or block comment goes on the line immediately below the label, with no blank gap. The rule is the same for branch labels (`.loop:`, `.done:`) and for debug labels used by `gdb` (`after_shl4:`). This is correct:

  ```nasm
      jmp .check

  .done:
      ret

      jmp after_shl4

  after_shl4:
      mov rax, rbx
  ```

  This is forbidden (the gap breaks the link between a label and its instruction and ruins single-step debugging):

  ```nasm
      jmp .check

  .done:

      ret
  ```

Example of the reference section layout:

```nasm
; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; sum_array.asm — sum of int32_t[] elements via SIB addressing.

default rel

%define SYS_EXIT 60

section .rodata
    msg_ok:  db "ok", 10
    msg_len: equ $ - msg_ok

section .data
    align 8
    counter: dq 0

section .bss
    align 16
    buffer:  resb 64

section .text
    global asm_sum_array

; ------------------------------------------------------------------------------
; int64_t asm_sum_array(const int32_t *arr, size_t len)
; Input:     rdi = arr, rsi = len
; Output:    rax = sum of the elements (int64_t)
; Clobbers:  rcx, rdx (caller-saved)
; ------------------------------------------------------------------------------
asm_sum_array:
    xor eax, eax
    xor ecx, ecx
    test rsi, rsi
    jz .done

.loop:
    movsxd rdx, dword [rdi + rcx * 4]
    add rax, rdx
    inc rcx
    cmp rcx, rsi
    jb .loop

.done:
    ret

section .note.GNU-stack noalloc noexec nowrite progbits
```

### 3. Naming and constants
- Functions and data labels are `snake_case`. Global functions called from C99 have the `asm_` prefix (`asm_clamp`, `asm_arena_alloc`).
- Local labels inside functions have only a leading dot and `snake_case` (`.loop:`, `.retry:`, `.err_oom:`, `.done:`). No meaningless short `.l1`, `.a`, `.b`.
- Constants (`%define`, `equ`) are `SCREAMING_SNAKE_CASE` (`SYS_WRITE`, `SYS_EXIT`, `PAGE_SIZE`, `O_WRONLY`).
- Octal file permissions **always carry the `o` suffix** (`0644o`, `0600o`), never a bare `0644` or `644`.
- Hexadecimal numbers: lowercase `0x` prefix, uppercase digits for readability of bit masks (`0xCAFEBABE`, `0x0F`, `0xFF`), except for direct quotes of GDB output (quotes preserve the actual GDB output).
- Computing the length of a constant string via `$ - label` goes **strictly on the line after the data** and before any other declarations or alignments.

### 4. Explicitness of sizes and addressing (NASM safety)
- **Specify the memory operand size explicitly when it is not inferred from a register second operand:** `byte`, `word`, `dword`, `qword`. Mandatory cases are stores/immediates (`mov qword [rdi], 0`), RMW (`inc dword [rdi]`), comparisons with a constant (`cmp byte [rsi], 0`), and `movsx`/`movsxd`/`movzx` (`movsxd rdx, dword [rdi + rcx * 4]`). For `mov rax, [rbx]`, the size is already given by the `rax` register, so duplicating `qword` is not required. This rules out the discrepancy between NASM 2.15 (`error: operation size not specified`) and NASM 3.x (a silent 1-byte store).
- With `default rel`, take label addresses via `lea reg, [label]` or access memory through `[label]`. In the rare `-no-pie` teaching examples with indexed addressing from a global array, write `[abs label + rcx * 4]` explicitly.
- Do not use 32-bit addressing (`[ebx + ecx * 4]`) in 64-bit code — base and index registers are always 64-bit (`rbx`, `rcx`, `rdi`, `rsi`, ...).
- Do not use `lea eax, [...]` to compute a pointer — only `lea rax, [...]`.
- For negative 64-bit arguments (for example, `fd = -1` in `mmap`), write `mov r8, -1`, not `mov r8d, -1`.

### 5. System V AMD64 ABI contract and register discipline
- **A contract header is mandatory before every function:**
  1. the C99 signature (or the input/output contract for `_start` helpers);
  2. input registers (`rdi`, `rsi`, `rdx`, `rcx`, `r8`, `r9`, `xmm0`..`xmm7`);
  3. output (`rax` / `xmm0`);
  4. which `caller-saved` registers are clobbered;
  5. which `callee-saved` registers are preserved (if used).
- **Callee-saved registers (`rbx`, `rbp`, `r12`–`r15`):** if a function changes them, it must save them with `push` in the prologue and restore them in reverse (LIFO) order with `pop` on **every** exit path.
- **Stack alignment:** before any `call` instruction, `rsp` must be a multiple of 16 (`rsp % 16 == 0`). If a function uses 256-bit stack slots (`vmovdqa [rsp], ymm0`), align `rsp` in the prologue via `and rsp, -32` (and restore it via `leave`) or use unaligned `vmovdqu`/`vmovups`.
- **Variadic calls (`printf`):** set `al` explicitly (`xor eax, eax` when there are no `xmm` arguments, `mov eax, N` when there are `N` vector arguments).
- **System calls (`syscall`):**
  - before every block that prepares and performs a syscall, place a C-call-style header comment indented by 4 spaces: `    ; syscall: write(STDOUT, msg, msg_len)`;
  - argument names are given in the lesson's context, not as positional placeholders: `; syscall: write(STDOUT, msg, msg_len)`, `; syscall: exit(0)`, `; syscall: mmap(NULL, PAGE_SIZE, PROT_READ, ...)`;
  - the syscall block — header comment, syscall number and argument loads, the `syscall` instruction — is separated by blank lines above and below;
  - line-level micro-comments inside the block (`mov eax, 1 ; write`, `mov edi, 1 ; stdout`) are forbidden: the argument meanings are already in the header, and a non-obvious reason for a value goes in a separate comment **above** the block;
  - never keep counters or live values in `rcx` and `r11` across `syscall` (the hardware clobbers them);
  - the 4th argument goes in `r10`, not `rcx`;
  - check errors (`test rax, rax; js .err` for `open`/`read`/`write`; `cmp rax, -4095; jae .err` for `mmap`);
  - handle `-EINTR` in I/O loops.
- **Division (`div`/`idiv`):** always `xor edx, edx` before `div`; always `cqo` before `idiv` (or `cdq` for 32 bits). Check the divisor for `0` and for `INT64_MIN / -1` before the instruction when the input is not constant.
- **SIMD:** put `vzeroupper` before `ret` and before `call` into third-party code after using 256-bit `ymm` registers; in lessons with AVX2/BMI1/BMI2, check `CPUID` + `XCR0` (via `xgetbv`).

### 6. Comments
- Comments are written in concise English and explain **"why"** (an ABI invariant, alignment, the reason for a flag), not a restatement of the mnemonic (`; add 1 to rax` is bad; `; rsp % 16: 8 -> 0 before call printf` is good).
- Header comments before blocks start with a capital letter; trailing comments after `;` start with a lowercase letter and have no period (except full sentences).
- Before every syscall block, a C-call-style header is mandatory (see §5); line-level explanations inside the block do not duplicate it:

```nasm
    ; syscall: write(STDOUT, msg, msg_len)
    mov eax, SYS_WRITE
    mov edi, STDOUT
    lea rsi, [msg]
    mov edx, msg_len
    syscall

    ; syscall: exit(0)
    mov eax, SYS_EXIT
    xor edi, edi
    syscall
```

- If an argument value is non-obvious (for example, a deliberately undersized length), the reason goes in a separate comment **above** the block header, not to the right of a line inside the block.
- **Stack protection is the last line of the file.** Comments and code do not come after it: `section .note.GNU-stack noalloc noexec nowrite progbits` goes at the end of **every** `.asm` file in the course without exception, including standalone programs with `_start` that are not linked with C99. The section marks the stack as non-executable, and modern `ld` (Binutils 2.39+) stops emitting the `missing .note.GNU-stack section implies executable stack` warning. A blank line before this section separates it from the code; nothing follows it in the file.

---

## Part III. Build and automated checks in the course repository

Every lesson in `lessons/NN-slug/` has its own `Makefile`, and the repository
root provides unified targets:

```bash
make format-check   # clang-format --dry-run --Werror for *.c/*.h + indentation/length/GNU-stack checks for *.asm
make build          # build in the teaching (-no-pie) and/or hardened (-fPIE -fstack-protector-strong) profiles
make test           # run all unit and integration tests (including stderr and exit code checks)
make leaks          # run C99 tests and hybrid testbeds under AddressSanitizer (-fsanitize=address,undefined)
make lint           # cppcheck / clang-tidy (for C99) + NASM audit for forbidden patterns
```

### Minimum rules for the `tests/lint_style.py` script (for `.asm`):
1. No tab characters (`\t`) and no `CRLF` (`\r\n`).
2. Line length $\le 100$ characters.
3. `default rel` is present (if the file has `.data`/`.rodata`/`.bss` or memory label references).
4. All lines inside `section .data`, `.rodata`, `.bss` (until the next `section`) are indented by 4 spaces.
5. No ambiguous memory accesses without `byte`/`word`/`dword`/`qword`: immediate, RMW, `cmp` with a constant, `movsx`/`movsxd`/`movzx`.
6. `section .note.GNU-stack noalloc noexec nowrite progbits` is present at the end of every `.asm` file in the course — including standalone programs with `_start`.
7. Inside `section .text`, there is no blank line immediately after a label line (`^[A-Za-z_.][A-Za-z0-9_.]*:$`): the first instruction or comment goes on the next line.
8. For C99 files (except explicitly marked `*_bad.c` / `ub_*.c`): `clang-format --dry-run --Werror` and a build with `-std=c99 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Werror -pedantic` pass cleanly.
9. Before every `syscall` block there is a `    ; syscall: name(arg1, ...)` header indented by 4 spaces, and after the `syscall` instruction the block is separated by a blank line.
