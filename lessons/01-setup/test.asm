; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; test.asm — минимальная программа ELF64: write(1, "ok\n", 3) и exit(0).

default rel

%define SYS_WRITE 1
%define SYS_EXIT 60
%define STDOUT 1

section .rodata
    msg: db "ok", 10
    msg_len: equ $ - msg

section .text
    global _start

_start:
    ; syscall: write(STDOUT, msg, msg_len)
    mov eax, SYS_WRITE
    mov edi, STDOUT
    lea rsi, [msg]
    mov edx, msg_len
    syscall

    ; syscall: exit(0)
    mov eax, SYS_EXIT
    xor edi, edi
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
