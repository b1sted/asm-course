; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; bug_div.asm — деление на ноль даёт #DE и SIGFPE, а не тихий ноль.

default rel

%define SYS_EXIT 60

section .text
    global _start

_start:
    xor edx, edx
    xor ecx, ecx
    mov rax, 7

    div rcx

    ; syscall: exit(0)
    mov eax, SYS_EXIT
    xor edi, edi
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
