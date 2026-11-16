; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; bad_bss.asm — намеренная ошибка: инициализация памяти внутри .bss.

default rel

%define SYS_EXIT 60

section .bss
    buffer: db 1

section .text
    global _start

_start:
    ; syscall: exit(0)
    mov eax, SYS_EXIT
    xor edi, edi
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
