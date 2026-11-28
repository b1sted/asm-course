; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; probe.asm — функция asm_marker: возвращает адрес строки из .rodata.

default rel

section .rodata
    marker: db "asm", 0

section .text
    global asm_marker

; ------------------------------------------------------------------------------
; const char *asm_marker(void)
; Вход:  нет
; Выход: rax = адрес строки marker
; Портит: ничего, кроме rax (флаги не трогаются)
; ------------------------------------------------------------------------------
asm_marker:
    lea rax, [marker]

    ret

section .note.GNU-stack noalloc noexec nowrite progbits
