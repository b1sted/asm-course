; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; bad_partial.asm — a deliberate error: a byte write into a 32-bit field.

default rel

%define SYS_EXIT 60

section .data
    value32: dd 0x11223344

section .text
    global _start

_start:
    mov byte [value32], 1

    ; syscall: exit(0)
    mov eax, SYS_EXIT
    xor edi, edi
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
