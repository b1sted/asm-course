; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; mul128.asm — 128-битное произведение и деление через пару RDX:RAX.

default rel

section .text
    global asm_mul_u64
    global asm_divmod_u64
    global asm_div_signed

; ------------------------------------------------------------------------------
; uint64_t asm_mul_u64(uint64_t a, uint64_t b, uint64_t *hi)
; Вход:  rdi = a, rsi = b, rdx = hi
; Выход: rax = младшие 64 бита, *hi = старшие 64 бита
; Портит: rax, rdx, r8, флаги (caller-saved)
; ------------------------------------------------------------------------------
asm_mul_u64:
    mov rax, rdi
    mov r8, rdx
    mul rsi
    mov [r8], rdx

    ret

; ------------------------------------------------------------------------------
; uint64_t asm_divmod_u64(uint64_t hi, uint64_t lo, uint64_t d, uint64_t *rem)
; Вход:  rdi = hi, rsi = lo, rdx = d, rcx = rem
; Выход: rax = частное, *rem = остаток
; Портит: rax, rdx, r8, r9, флаги (caller-saved)
; Ловушка: hi >= d даёт #DE (частное не помещается в 64 бита)
; ------------------------------------------------------------------------------
asm_divmod_u64:
    mov rax, rsi
    mov r8, rdx
    mov r9, rcx
    mov rdx, rdi

    div r8
    mov [r9], rdx

    ret

; ------------------------------------------------------------------------------
; int64_t asm_div_signed(int64_t a, int64_t b)
; Вход:  rdi = a, rsi = b
; Выход: rax = частное с округлением к нулю
; Портит: rax, rdx, флаги (caller-saved)
; Ловушка: b = 0 и INT64_MIN / -1 дают #DE
; ------------------------------------------------------------------------------
asm_div_signed:
    mov rax, rdi
    cqo
    idiv rsi

    ret

section .note.GNU-stack noalloc noexec nowrite progbits
