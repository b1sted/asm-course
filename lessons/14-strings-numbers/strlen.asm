; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; strlen.asm — длина строки до завершающего байта 0 без вызова libc.

default rel

section .text
    global asm_strlen

; ------------------------------------------------------------------------------
; size_t asm_strlen(const char *s)
; Вход:  rdi = s
; Выход: rax = число байт до первого нуля
; Портит: rax, флаги (caller-saved)
; ------------------------------------------------------------------------------
asm_strlen:
    xor eax, eax
    test rdi, rdi
    jz .done

.loop:
    cmp byte [rdi + rax], 0
    je .done
    inc rax
    jmp .loop

.done:
    ret

section .note.GNU-stack noalloc noexec nowrite progbits
