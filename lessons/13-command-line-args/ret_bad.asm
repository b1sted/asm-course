; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; ret_bad.asm — ret from _start: the top of the stack holds argc, not a return address.

default rel

section .text
    global _start

_start:
    ret

section .note.GNU-stack noalloc noexec nowrite progbits
