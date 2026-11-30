; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; abi_misalign.asm — calling printf with rsp % 16 == 8 violates the System V ABI.

default rel

section .rodata
    fmt: db "misaligned %.2f", 10, 0
    value: dq 1.5

section .text
    extern printf
    extern exit

    global _start

_start:
    and rsp, -16
    sub rsp, 8

    lea rdi, [fmt]
    movsd xmm0, [value]
    mov eax, 1
    call printf wrt ..plt

    xor edi, edi
    call exit wrt ..plt

section .note.GNU-stack noalloc noexec nowrite progbits
