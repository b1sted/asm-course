; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; bmi_demo.asm — popcnt, tzcnt, blsr и andn: по одной инструкции на операцию.

default rel

section .text
    global asm_popcount64
    global asm_tzcnt64
    global asm_blsr
    global asm_andn

; ------------------------------------------------------------------------------
; uint64_t asm_popcount64(uint64_t x)
; Вход:  rdi = x
; Выход: rax = число единичных бит
; Портит: rax, флаги
; ------------------------------------------------------------------------------
asm_popcount64:
    popcnt rax, rdi

    ret

; ------------------------------------------------------------------------------
; uint32_t asm_tzcnt64(uint64_t x)
; Вход:  rdi = x
; Выход: eax = номер младшего единичного бита, 64 для нуля
; Портит: eax, флаги
; ------------------------------------------------------------------------------
asm_tzcnt64:
    tzcnt rax, rdi

    ret

; ------------------------------------------------------------------------------
; uint64_t asm_blsr(uint64_t x)
; Вход:  rdi = x
; Выход: rax = x & (x - 1), младший единичный бит сброшен
; Портит: rax, флаги
; ------------------------------------------------------------------------------
asm_blsr:
    blsr rax, rdi

    ret

; ------------------------------------------------------------------------------
; uint64_t asm_andn(uint64_t a, uint64_t b)
; Вход:  rdi = a, rsi = b
; Выход: rax = a & ~b
; Портит: rax, флаги
; ------------------------------------------------------------------------------
asm_andn:
    andn rax, rsi, rdi

    ret

section .note.GNU-stack noalloc noexec nowrite progbits
