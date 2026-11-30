; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; rex_bad.asm — a deliberate error: ah cannot be combined with a REX prefix.

default rel

section .text
    global _start

_start:
    mov r8b, ah

    ; syscall: exit(0)
    mov eax, 60
    xor edi, edi
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
