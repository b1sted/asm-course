; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; div10.asm — uint32_t division by 10 via multiplication by a magic constant.

default rel

section .text
    global asm_div10
    global asm_div10_hw

; ------------------------------------------------------------------------------
; uint32_t asm_div10(uint32_t x)
; Input:     edi = x
; Output:    eax = x / 10
; Clobbers:  rax, rdx, flags (caller-saved)
; ------------------------------------------------------------------------------
asm_div10:
    mov eax, edi
    mov edx, 0xCCCCCCCD
    mul edx
    shr edx, 3
    mov eax, edx

    ret

; ------------------------------------------------------------------------------
; uint32_t asm_div10_hw(uint32_t x)
; Input:     edi = x
; Output:    eax = x / 10
; Clobbers:  rax, rcx, rdx, flags (caller-saved)
; ------------------------------------------------------------------------------
asm_div10_hw:
    mov eax, edi
    xor edx, edx
    mov ecx, 10
    div ecx

    ret

section .note.GNU-stack noalloc noexec nowrite progbits
