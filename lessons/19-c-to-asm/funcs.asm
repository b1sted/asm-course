; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; funcs.asm — hand-written clamp and array-sum versions to compare with gcc output.

default rel

section .text
    global asm_clamp
    global asm_sum_array

; ------------------------------------------------------------------------------
; int32_t asm_clamp(int32_t v, int32_t lo, int32_t hi)
; Input:     edi = v, esi = lo, edx = hi
; Output:    eax = min(max(v, lo), hi)
; Clobbers:  rax, flags (caller-saved)
; ------------------------------------------------------------------------------
asm_clamp:
    mov eax, edi

    cmp edi, esi
    jl .below
    cmp edi, edx
    jg .above

    ret

.below:
    mov eax, esi

    ret

.above:
    mov eax, edx

    ret

; ------------------------------------------------------------------------------
; int64_t asm_sum_array(const int32_t *arr, size_t len)
; Input:     rdi = arr, rsi = len
; Output:    rax = sum of the elements as int64_t
; Clobbers:  rax, rcx, rdx, flags (caller-saved)
; ------------------------------------------------------------------------------
asm_sum_array:
    xor eax, eax
    xor ecx, ecx
    test rsi, rsi
    jz .done

.loop:
    movsxd rdx, dword [rdi + rcx * 4]
    add rax, rdx
    inc rcx
    cmp rcx, rsi
    jb .loop

.done:
    ret

section .note.GNU-stack noalloc noexec nowrite progbits
