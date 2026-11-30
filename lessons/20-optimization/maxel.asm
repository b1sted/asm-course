; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; maxel.asm — maximum of an int32_t array: a branch versus branchless cmov.

default rel

section .text
    global asm_max_branchy
    global asm_max_cmov

; ------------------------------------------------------------------------------
; int32_t asm_max_branchy(const int32_t *arr, size_t len)
; Input:     rdi = arr, rsi = len (len >= 1)
; Output:    eax = maximum element
; Clobbers:  rax, rcx, rdx, flags (caller-saved)
; ------------------------------------------------------------------------------
asm_max_branchy:
    mov eax, dword [rdi]
    mov rcx, 1
    cmp rcx, rsi
    jae .done

.loop:
    mov edx, dword [rdi + rcx * 4]
    cmp edx, eax
    jle .skip
    mov eax, edx

.skip:
    inc rcx
    cmp rcx, rsi
    jb .loop

.done:
    ret

; ------------------------------------------------------------------------------
; int32_t asm_max_cmov(const int32_t *arr, size_t len)
; Input:     rdi = arr, rsi = len (len >= 1)
; Output:    eax = maximum element
; Clobbers:  rax, rcx, rdx, flags (caller-saved)
; ------------------------------------------------------------------------------
asm_max_cmov:
    mov eax, dword [rdi]
    mov rcx, 1
    cmp rcx, rsi
    jae .done

.loop:
    mov edx, dword [rdi + rcx * 4]
    cmp edx, eax
    cmovg eax, edx

    inc rcx
    cmp rcx, rsi
    jb .loop

.done:
    ret

section .note.GNU-stack noalloc noexec nowrite progbits
