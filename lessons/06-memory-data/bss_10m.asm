; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; bss_10m.asm — the same 10 MiB, but in .bss: it takes no space on disk.

default rel

%define SYS_EXIT 60
%define BIG_SIZE 10485760

section .bss
    align 16
    big: resb BIG_SIZE

section .text
    global _start

_start:
    ; syscall: exit(0)
    mov eax, SYS_EXIT
    xor edi, edi
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
