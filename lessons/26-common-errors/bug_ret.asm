; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; bug_ret.asm — функция резервирует слот, но не возвращает rsp; ret берёт ноль.

default rel

%define SYS_EXIT 60

section .text
    global _start

_start:
    call asm_bad_ret

    ; syscall: exit(0)
    mov eax, SYS_EXIT
    xor edi, edi
    syscall

; ------------------------------------------------------------------------------
; asm_bad_ret: sub rsp, 8 без обратного add; ret читает 0 вместо адреса возврата.
; Вход:  нет
; Выход: не возвращается
; Портит: rsp, rip, флаги
; ------------------------------------------------------------------------------
asm_bad_ret:
    sub rsp, 8
    mov qword [rsp], 0

    ret

section .note.GNU-stack noalloc noexec nowrite progbits
