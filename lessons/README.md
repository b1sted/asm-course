# Lesson directory contract

Each lesson lives in `lessons/NN-slug/` and contains its own `Makefile`.
The root `Makefile` knows nothing about lesson details: it invokes the
`build`, `test`, `leaks`, and `clean` targets in each directory, if declared.

The minimum required `lessons/NN-slug/Makefile`:

| Target   | Purpose                                                           |
|----------|-------------------------------------------------------------------|
| `build`  | build all lesson testbeds (NASM + C99)                            |
| `test`   | run the automated tests: exit codes, `stdout`, `stderr`, invariants |
| `leaks`  | run C99 testbeds under ASan/UBSan                                 |
| `clean`  | remove object files and binaries                                  |

Content requirements:

- sources are only `*.asm`, `*.c`, `*.h`, following
  [`CODE_STYLEGUIDE.md`](../CODE_STYLEGUIDE.md);
- the first line of every source is the SPDX identifier
  `PolyForm-Noncommercial-1.0.0`, the second line is blank;
- build artifacts go into `build/` inside the lesson directory;
- files that intentionally demonstrate a crash or UB are named `*_bad.c` or
  `ub_*.c` and carry a comment on the first line;
- extensions outside strict C99 are named `ext_*.c` and are built by a separate
  target with an explicit note in the `Makefile`;
- a lesson does not depend on files from another lesson: each directory is
  self-contained;
- `make -C lessons/NN-slug build test` passes without warnings, and
  `make format-check` at the root finds no violations.

The reference template is the smallest lesson, for example
[`00-intro`](00-intro/): it contains a `Makefile`, a C99 testbed, and the
`build`, `test`, `leaks`, and `clean` checks.
