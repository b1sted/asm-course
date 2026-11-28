; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; funcs.asm — ручные версии clamp и суммы массива для сравнения с выхлопом gcc.

default rel

section .text
    global asm_clamp
    global asm_sum_array

; ------------------------------------------------------------------------------
; int32_t asm_clamp(int32_t v, int32_t lo, int32_t hi)
; Вход:  edi = v, esi = lo, edx = hi
; Выход: eax = min(max(v, lo), hi)
; Портит: rax, флаги (caller-saved)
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
; Вход:  rdi = arr, rsi = len
; Выход: rax = сумма элементов в int64_t
; Портит: rax, rcx, rdx, флаги (caller-saved)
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
