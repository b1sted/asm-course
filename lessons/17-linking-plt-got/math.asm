; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; math.asm — обычный объектный модуль со строгим глобальным символом.

default rel

section .text
    global asm_scale

; ------------------------------------------------------------------------------
; int32_t asm_scale(int32_t value)
; Вход:  edi = value
; Выход: eax = value * 3 + 1
; Портит: ничего, кроме eax (флаги не трогаются)
; ------------------------------------------------------------------------------
asm_scale:
    lea eax, [rdi + rdi * 2 + 1]

    ret

section .note.GNU-stack noalloc noexec nowrite progbits
