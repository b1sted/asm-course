; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; div10.asm — деление uint32_t на 10 умножением на магическую константу.

default rel

section .text
    global asm_div10
    global asm_div10_hw

; ------------------------------------------------------------------------------
; uint32_t asm_div10(uint32_t x)
; Вход:  edi = x
; Выход: eax = x / 10
; Портит: rax, rdx, флаги (caller-saved)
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
; Вход:  edi = x
; Выход: eax = x / 10
; Портит: rax, rcx, rdx, флаги (caller-saved)
; ------------------------------------------------------------------------------
asm_div10_hw:
    mov eax, edi
    xor edx, edx
    mov ecx, 10
    div ecx

    ret

section .note.GNU-stack noalloc noexec nowrite progbits
