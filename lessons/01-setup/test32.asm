; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; test32.asm — та же программа для ELF32 (i386) через int 0x80.

bits 32

%define SYS_WRITE 4
%define SYS_EXIT 1
%define STDOUT 1

section .rodata
    msg: db "ok32", 10
    msg_len: equ $ - msg

section .text
    global _start

_start:
    ; syscall: write(STDOUT, msg, msg_len)
    mov eax, SYS_WRITE
    mov ebx, STDOUT
    mov ecx, msg
    mov edx, msg_len
    int 0x80

    ; syscall: exit(0)
    mov eax, SYS_EXIT
    xor ebx, ebx
    int 0x80

section .note.GNU-stack noalloc noexec nowrite progbits
