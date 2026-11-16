; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; hello_short.asm — тот же буфер и другая длина: ядро пишет ровно rdx байт.

default rel

%define SYS_WRITE 1
%define SYS_EXIT 60
%define STDOUT 1

section .rodata
    message: db "hello, kernel", 10

section .text
    global _start

_start:
    ; Нарочно прошу 5 байт вместо всех четырнадцати: печатается только "hello".
    ; syscall: write(STDOUT, message, 5)
    mov eax, SYS_WRITE
    mov edi, STDOUT
    lea rsi, [message]
    mov edx, 5
    syscall

    ; syscall: exit(rax)
    mov rdi, rax
    mov eax, SYS_EXIT
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
