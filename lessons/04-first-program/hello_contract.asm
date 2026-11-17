; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; hello_contract.asm — первый разговор с ядром: write и exit через syscall.

default rel

%define SYS_WRITE 1
%define SYS_EXIT 60
%define STDOUT 1

section .rodata
    message: db "hello, kernel", 10
    message_len: equ $ - message

section .text
    global _start

; ------------------------------------------------------------------------------
; _start — точка входа, адрес которой ядро берёт из ELF-заголовка.
; Вход:  rsp -> argc, argv, envp (в этом уроке не читается)
; Выход: не возвращается; процесс завершается сисколом exit
; Портит: rax, rdi, rsi, rdx, rcx, r11 (контракт syscall; почему rcx и r11 — в уроке 12)
; ------------------------------------------------------------------------------
_start:
    ; syscall: write(STDOUT, message, message_len)
    mov eax, SYS_WRITE
    mov edi, STDOUT
    lea rsi, [message]
    mov edx, message_len
    syscall

    ; syscall: exit(rax)
    mov rdi, rax
    mov eax, SYS_EXIT
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
