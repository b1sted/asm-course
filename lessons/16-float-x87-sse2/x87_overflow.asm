; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; x87_overflow.asm — восемь слотов x87 и девятый fld.

default rel

%define SYS_EXIT 60
%define EXIT_OK 42

section .rodata
    values: dd 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0

section .text
    global _start

; ------------------------------------------------------------------------------
; _start — загружает восемь значений, затем девятый fld при полном стеке.
; Вход:  нет
; Выход: не возвращается; код возврата 42, если исключение x87 замаскировано
; Портит: rax, rbx, rcx, rdi, r11, стек x87, флаги
; ------------------------------------------------------------------------------
_start:
    lea rbx, [values]
    mov ecx, 8

.loop:
    fld dword [rbx]
    add rbx, 4
    dec ecx
    jnz .loop

after_fld8:
    fld dword [rbx]

after_fld9:
    ; syscall: exit(EXIT_OK)
    mov edi, EXIT_OK
    mov eax, SYS_EXIT
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
