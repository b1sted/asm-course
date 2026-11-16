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
; Портит: rax, rdi, rsi, rdx, rcx, r11 (контракт syscall)
; ------------------------------------------------------------------------------
_start:
    mov eax, SYS_WRITE              ; номер сискола: write
    mov edi, STDOUT                 ; fd = 1, стандартный вывод
    lea rsi, [message]              ; адрес первого байта строки
    mov edx, message_len            ; длина в байтах, а не «до нуля»
    syscall

    mov rdi, rax                    ; код возврата = число записанных байт
    mov eax, SYS_EXIT
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
