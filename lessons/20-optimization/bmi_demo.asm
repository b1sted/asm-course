; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; bmi_demo.asm — popcnt, tzcnt, blsr and andn: one instruction per operation.

default rel

section .text
    global asm_popcount64
    global asm_tzcnt64
    global asm_blsr
    global asm_andn

; ------------------------------------------------------------------------------
; uint64_t asm_popcount64(uint64_t x)
; Input:     rdi = x
; Output:    rax = number of set bits
; Clobbers:  rax, flags
; ------------------------------------------------------------------------------
asm_popcount64:
    popcnt rax, rdi

    ret

; ------------------------------------------------------------------------------
; uint32_t asm_tzcnt64(uint64_t x)
; Input:     rdi = x
; Output:    eax = index of the lowest set bit, 64 for zero
; Clobbers:  eax, flags
; ------------------------------------------------------------------------------
asm_tzcnt64:
    tzcnt rax, rdi

    ret

; ------------------------------------------------------------------------------
; uint64_t asm_blsr(uint64_t x)
; Input:     rdi = x
; Output:    rax = x & (x - 1), the lowest set bit cleared
; Clobbers:  rax, flags
; ------------------------------------------------------------------------------
asm_blsr:
    blsr rax, rdi

    ret

; ------------------------------------------------------------------------------
; uint64_t asm_andn(uint64_t a, uint64_t b)
; Input:     rdi = a, rsi = b
; Output:    rax = a & ~b
; Clobbers:  rax, flags
; ------------------------------------------------------------------------------
asm_andn:
    andn rax, rsi, rdi

    ret

section .note.GNU-stack noalloc noexec nowrite progbits
