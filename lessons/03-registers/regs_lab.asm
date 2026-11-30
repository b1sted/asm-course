; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; regs_lab.asm — the rax/eax/ax/ah/al windows and writes to eax.

default rel

%define SYS_EXIT 60

section .text
    global _start

_start:
    mov rax, -1

    mov eax, 0x11223344

    mov ax, 0x5566
    mov al, 0x77
    mov ah, 0x88

    mov rax, 42

    ; syscall: exit(0)
    mov eax, SYS_EXIT
    xor edi, edi
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
