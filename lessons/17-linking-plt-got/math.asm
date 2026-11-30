; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; math.asm — an ordinary object module with a strong global symbol.

default rel

section .text
    global asm_scale

; ------------------------------------------------------------------------------
; int32_t asm_scale(int32_t value)
; Input:     edi = value
; Output:    eax = value * 3 + 1
; Clobbers:  nothing except eax (flags are untouched)
; ------------------------------------------------------------------------------
asm_scale:
    lea eax, [rdi + rdi * 2 + 1]

    ret

section .note.GNU-stack noalloc noexec nowrite progbits
