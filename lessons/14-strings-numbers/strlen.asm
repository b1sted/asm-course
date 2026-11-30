; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; strlen.asm — string length up to the terminating 0 byte without calling libc.

default rel

section .text
    global asm_strlen

; ------------------------------------------------------------------------------
; size_t asm_strlen(const char *s)
; Input:     rdi = s
; Output:    rax = number of bytes before the first zero
; Clobbers:  rax, flags (caller-saved)
; ------------------------------------------------------------------------------
asm_strlen:
    xor eax, eax
    test rdi, rdi
    jz .done

.loop:
    cmp byte [rdi + rax], 0
    je .done
    inc rax
    jmp .loop

.done:
    ret

section .note.GNU-stack noalloc noexec nowrite progbits
