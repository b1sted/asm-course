; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; ret_bad.asm — ret из _start: на вершине стека argc, а не адрес возврата.

default rel

section .text
    global _start

_start:
    ret

section .note.GNU-stack noalloc noexec nowrite progbits
