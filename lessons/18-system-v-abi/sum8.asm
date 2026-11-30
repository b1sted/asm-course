; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; sum8.asm — the sum of eight int64_t: six arguments in registers, two on the stack.

default rel

section .text
    global asm_sum8

; ------------------------------------------------------------------------------
; int64_t asm_sum8(int64_t a, int64_t b, int64_t c, int64_t d,
;                  int64_t e, int64_t f, int64_t g, int64_t h)
; Input:     rdi, rsi, rdx, rcx, r8, r9, then [rsp + 8] = g and [rsp + 16] = h
; Output:    rax = a + b + c + d + e + f + g + h
; Clobbers:  rax, flags (caller-saved)
; ------------------------------------------------------------------------------
asm_sum8:
    lea rax, [rdi + rsi]
    add rax, rdx
    add rax, rcx
    add rax, r8
    add rax, r9

    add rax, [rsp + 8]
    add rax, [rsp + 16]

    ret

section .note.GNU-stack noalloc noexec nowrite progbits
