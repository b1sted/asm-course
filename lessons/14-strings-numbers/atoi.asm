; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; atoi.asm — converts a decimal string to int64_t without overflow checking.

default rel

section .text
    global asm_atoi

; ------------------------------------------------------------------------------
; int64_t asm_atoi(const char *s)
; Input:     rdi = s (no leading spaces, digits and an optional '-')
; Output:    rax = value; a non-digit byte stops the parse
; Clobbers:  rax, rcx, rdi, r8, flags (caller-saved)
; Limit:     int64_t overflow is not diagnosed
; ------------------------------------------------------------------------------
asm_atoi:
    xor eax, eax
    xor r8d, r8d

    cmp byte [rdi], '-'
    jne .digits
    mov r8d, 1
    inc rdi

.digits:
    movzx ecx, byte [rdi]
    sub ecx, '0'
    cmp ecx, 9
    ja .done

    imul rax, rax, 10
    add rax, rcx
    inc rdi
    jmp .digits

.done:
    test r8d, r8d
    jz .ret
    neg rax

.ret:
    ret

section .note.GNU-stack noalloc noexec nowrite progbits
