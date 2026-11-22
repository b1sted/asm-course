; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; main.asm — PIE-программа: вызовы libc идут через PLT, логгер подключён слабо.

default rel

section .rodata
    msg_ok:     db "asm_scale: ok", 0
    msg_fail:   db "asm_scale: fail", 0

section .text
    extern asm_scale
    extern asm_log_value:weak
    extern puts
    extern exit

    global _start

_start:
    ; ядро отдаёт управление с rsp % 16 == 0, дополнительный сдвиг не нужен
    and rsp, -16

    mov edi, 7
    call asm_scale

    cmp eax, 22
    jne .fail

    lea rdi, [msg_ok]
    call puts wrt ..plt

    ; слабый extern без определения компоновщик заменяет нулём в GOT
    mov rax, [rel asm_log_value wrt ..got]
    test rax, rax
    jz .no_logger

    mov edi, 22
    call rax

.no_logger:
    xor edi, edi
    call exit wrt ..plt

.fail:
    lea rdi, [msg_fail]
    call puts wrt ..plt
    mov edi, 1
    call exit wrt ..plt

section .note.GNU-stack noalloc noexec nowrite progbits
