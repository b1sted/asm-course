; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; data_10m.asm — 10 MiB инициализированных байт в .data.

default rel

%define SYS_EXIT 60
%define BIG_SIZE 10485760

section .data
    align 16
    big: times BIG_SIZE db 0xAA

section .text
    global _start

_start:
    ; syscall: exit(0)
    mov eax, SYS_EXIT
    xor edi, edi
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
