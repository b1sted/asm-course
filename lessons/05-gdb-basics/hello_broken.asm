; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; hello_broken.asm — hello-программа с ошибкой в длине буфера.
; Программа печатает 16 байт вместо 17: последний байт не доходит до stdout.

default rel

%define SYS_WRITE 1
%define SYS_EXIT 60
%define STDOUT 1

section .rodata
    message: db "hello from gdb!!", 10

section .text
    global _start

; ------------------------------------------------------------------------------
; _start — точка входа; ядро передаёт управление по адресу из ELF-заголовка.
; Вход:  rsp -> argc, argv, envp (не используется)
; Выход: не возвращается; exit(0)
; Портит: rax, rdi, rsi, rdx, rcx, r11 (контракт syscall)
; ------------------------------------------------------------------------------
_start:
    mov eax, SYS_WRITE
    mov edi, STDOUT
    lea rsi, [message]
    mov edx, 16                     ; длина посчитана вручную, а не через equ
    syscall

    mov edi, 0
    mov eax, SYS_EXIT
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
