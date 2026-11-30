; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; bug_div.asm — division by zero raises #DE and SIGFPE, not a silent zero.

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
