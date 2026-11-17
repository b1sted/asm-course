; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; hello_broken.asm — hello-программа из урока 04 для сессии отладки.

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
    ; Длина передаётся отдельным аргументом write; её значение предстоит проверить.
    ; syscall: write(STDOUT, message, 16)
    mov eax, SYS_WRITE
    mov edi, STDOUT
    lea rsi, [message]
    mov edx, 16
    syscall

    ; syscall: exit(0)
    mov edi, 0
    mov eax, SYS_EXIT
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
