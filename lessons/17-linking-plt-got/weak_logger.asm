; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; weak_logger.asm — слабое определение логгера, которое можно не подключать.

default rel

section .rodata
    logger_msg: db "logger: weak asm_log_value", 10
    logger_len: equ $ - logger_msg

section .text
    global asm_log_value:weak

; ------------------------------------------------------------------------------
; void asm_log_value(int32_t value)
; Вход:  edi = value
; Выход: нет; пишет строку в stderr
; Портит: rax, rcx, rdx, rsi, rdi, r11 (syscall)
; ------------------------------------------------------------------------------
asm_log_value:
    ; syscall: write(STDERR, logger_msg, logger_len)
    mov eax, 1
    mov edi, 2
    lea rsi, [logger_msg]
    mov edx, logger_len
    syscall

    ret

section .note.GNU-stack noalloc noexec nowrite progbits
