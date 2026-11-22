; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; bad_printf.asm — double передан в xmm0, но al = 0 скрывает его от printf.

default rel

section .rodata
    fmt: db "value = %.2f", 10, 0
    value: dq 1.5

section .text
    extern printf
    extern exit

    global _start

_start:
    and rsp, -16

    movsd xmm0, [value]
    lea rdi, [fmt]
    xor eax, eax
    call printf wrt ..plt

    xor edi, edi
    call exit wrt ..plt

section .note.GNU-stack noalloc noexec nowrite progbits
