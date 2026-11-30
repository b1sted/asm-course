; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; bug_size.asm — NASM 3 encodes mov [value], 1 as a byte store.

default rel

%define SYS_EXIT 60

section .data
    align 8
    value: dq 0x1122334455667788

section .text
    global _start

_start:
    mov [value], 1      ; lint:allow-ambiguous-size — a deliberate bug in this lesson

    mov rax, [value]
    shr rax, 8
    and eax, 0xFF
    mov edi, eax

    ; syscall: exit((value >> 8) & 0xFF)
    mov eax, SYS_EXIT
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
