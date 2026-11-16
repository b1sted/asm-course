; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; bad_db.asm — намеренная ошибка: 32-битное число объявлено через db.

default rel

%define SYS_EXIT 60

section .data
    value32: db 0x11223344

section .text
    global _start

_start:
    ; syscall: exit(0)
    mov eax, SYS_EXIT
    xor edi, edi
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
