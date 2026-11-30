; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; itoa.asm — converts int64_t to a decimal string by unsigned division.

default rel

section .text
    global asm_itoa

; ------------------------------------------------------------------------------
; size_t asm_itoa(int64_t value, char *buf)
; Input:     rdi = value, rsi = buf
; Output:    rax = string length without the terminating zero, buf[rax] = 0
; Clobbers:  rax, rcx, rdx, r8, r9, r10, r11, flags (caller-saved)
; ------------------------------------------------------------------------------
asm_itoa:
    mov rax, rdi
    mov r10, rsi
    xor ecx, ecx
    xor r9d, r9d

    test rax, rax
    jns .digits

    ; INT64_MIN does not fit a signed magnitude, so neg works on the same
    ; bit pattern and yields the correct unsigned magnitude.
    mov r9d, 1
    neg rax

.digits:
    mov r11d, 10

.digit_loop:
    xor edx, edx
    div r11

    add dl, '0'
    mov byte [r10 + rcx], dl
    inc rcx

    test rax, rax
    jnz .digit_loop

    test r9d, r9d
    jz .reverse_prep
    mov byte [r10 + rcx], '-'
    inc rcx

.reverse_prep:
    xor eax, eax
    lea rdx, [rcx - 1]

.reverse:
    cmp rax, rdx
    jae .done

    mov r8b, byte [r10 + rax]
    mov r11b, byte [r10 + rdx]
    mov byte [r10 + rax], r11b
    mov byte [r10 + rdx], r8b

    inc rax
    dec rdx
    jmp .reverse

.done:
    mov byte [r10 + rcx], 0
    mov rax, rcx

    ret

section .note.GNU-stack noalloc noexec nowrite progbits
