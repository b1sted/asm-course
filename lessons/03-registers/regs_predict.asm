; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; regs_predict.asm — вторая последовательность окон rax для самопроверки.

default rel

%define SYS_EXIT 60

section .text
    global _start

_start:
    mov rax, -1

    mov eax, 0xA1B2C3D4

    mov ax, 0x5A5A
    mov al, 0x0F
    mov ah, 0xF0

    mov rax, 0x1234

    ; syscall: exit(0)
    mov eax, SYS_EXIT
    xor edi, edi
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
