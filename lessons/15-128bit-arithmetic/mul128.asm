; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; mul128.asm — 128-bit product and division through the RDX:RAX pair.

default rel

section .text
    global asm_mul_u64
    global asm_divmod_u64
    global asm_div_signed

; ------------------------------------------------------------------------------
; uint64_t asm_mul_u64(uint64_t a, uint64_t b, uint64_t *hi)
; Input:     rdi = a, rsi = b, rdx = hi
; Output:    rax = low 64 bits, *hi = high 64 bits
; Clobbers:  rax, rdx, r8, flags (caller-saved)
; ------------------------------------------------------------------------------
asm_mul_u64:
    mov rax, rdi
    mov r8, rdx
    mul rsi
    mov [r8], rdx

    ret

; ------------------------------------------------------------------------------
; uint64_t asm_divmod_u64(uint64_t hi, uint64_t lo, uint64_t d, uint64_t *rem)
; Input:     rdi = hi, rsi = lo, rdx = d, rcx = rem
; Output:    rax = quotient, *rem = remainder
; Clobbers:  rax, rdx, r8, r9, flags (caller-saved)
; Trap:      hi >= d raises #DE (the quotient does not fit in 64 bits)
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
; Input:     rdi = a, rsi = b
; Output:    rax = quotient rounded toward zero
; Clobbers:  rax, rdx, flags (caller-saved)
; Trap:      b = 0 and INT64_MIN / -1 raise #DE
; ------------------------------------------------------------------------------
asm_div_signed:
    mov rax, rdi
    cqo
    idiv rsi

    ret

section .note.GNU-stack noalloc noexec nowrite progbits
