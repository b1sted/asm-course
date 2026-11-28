; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; sum_down.asm — хвостовая рекурсия через jmp: rsp между итерациями не меняется.
; Метка tail_iteration читается GDB на каждом витке.

default rel

%define SYS_EXIT 60
%define SUM_ARG 5

section .text
    global _start

; ------------------------------------------------------------------------------
; int64_t asm_sum_down(int64_t n, int64_t acc)
; Вход:  rdi = n, rsi = накопленная сумма
; Выход: rax = acc + 1 + 2 + ... + n, при n <= 0 — acc
; Портит: rdi, rsi, rax, флаги (caller-saved)
; ------------------------------------------------------------------------------
asm_sum_down:
tail_iteration:
    test rdi, rdi
    jle .done
    add rsi, rdi
    dec rdi
    jmp asm_sum_down

.done:
    mov rax, rsi

    ret

_start:
    mov rdi, SUM_ARG
    xor esi, esi
    call asm_sum_down
    mov edi, eax

    ; syscall: exit(asm_sum_down(SUM_ARG, 0))
    mov eax, SYS_EXIT
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
