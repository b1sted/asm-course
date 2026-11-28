; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; atoi.asm — перевод десятичной строки в int64_t без проверки переполнения.

default rel

section .text
    global asm_atoi

; ------------------------------------------------------------------------------
; int64_t asm_atoi(const char *s)
; Вход:  rdi = s (без ведущих пробелов, только цифры и необязательный '-')
; Выход: rax = значение; нецифровой байт завершает разбор
; Портит: rax, rcx, rdi, r8, флаги (caller-saved)
; Ограничение: переполнение int64_t не диагностируется
; ------------------------------------------------------------------------------
asm_atoi:
    xor eax, eax
    xor r8d, r8d

    cmp byte [rdi], '-'
    jne .digits
    mov r8d, 1
    inc rdi

.digits:
    movzx ecx, byte [rdi]
    sub ecx, '0'
    cmp ecx, 9
    ja .done

    imul rax, rax, 10
    add rax, rcx
    inc rdi
    jmp .digits

.done:
    test r8d, r8d
    jz .ret
    neg rax

.ret:
    ret

section .note.GNU-stack noalloc noexec nowrite progbits
