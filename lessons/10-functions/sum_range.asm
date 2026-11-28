; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; sum_range.asm — рекурсивная сумма 1..n с полным кадром rbp.
; Метка frame_probe нужна GDB: по rbp видно сохранённый указатель кадра,
; адрес возврата и аргумент, но не имена переменных.

default rel

%define SYS_EXIT 60
%define SUM_ARG 5

section .text
    global _start

; ------------------------------------------------------------------------------
; int64_t asm_sum_range(int64_t n)
; Вход:  rdi = n
; Выход: rax = 1 + 2 + ... + n, при n <= 0 — 0
; Портит: rdi, rax, флаги (caller-saved)
; Сохраняет: rbp (callee-saved; push rbp в прологе, leave в эпилоге)
; ------------------------------------------------------------------------------
asm_sum_range:
    push rbp
    mov rbp, rsp
    sub rsp, 16
    mov qword [rbp - 8], rdi

frame_probe:
    test rdi, rdi
    jle .zero

    dec rdi
    call asm_sum_range
    add rax, qword [rbp - 8]
    jmp .done

.zero:
    xor eax, eax

.done:
    leave

    ret

_start:
    mov rdi, SUM_ARG
    call asm_sum_range
    mov edi, eax

    ; syscall: exit(asm_sum_range(SUM_ARG))
    mov eax, SYS_EXIT
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
