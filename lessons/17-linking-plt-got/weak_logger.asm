; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; weak_logger.asm — a weak definition of the logger that may be left out.

default rel

%define SYS_WRITE 1
%define STDERR 2

section .rodata
    logger_msg: db "logger: weak asm_log_value", 10
    logger_len: equ $ - logger_msg

section .text
    global asm_log_value:weak

; ------------------------------------------------------------------------------
; void asm_log_value(int32_t value)
; Input:     edi = value (the value is unused; only the fact of the call matters)
; Output:    none; writes a line to stderr
; Clobbers:  rax, rcx, rdx, rsi, rdi, r11 (syscall; flags are untouched)
; ------------------------------------------------------------------------------
asm_log_value:
    ; syscall: write(STDERR, logger_msg, logger_len)
    mov eax, SYS_WRITE
    mov edi, STDERR
    lea rsi, [logger_msg]
    mov edx, logger_len
    syscall

    ret

section .note.GNU-stack noalloc noexec nowrite progbits
