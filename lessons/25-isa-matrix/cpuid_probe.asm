; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; cpuid_probe.asm — CPUID и XGETBV без libc-обёрток.

default rel

section .text
    global asm_cpuid_leaf
    global asm_xgetbv0

; ------------------------------------------------------------------------------
; void asm_cpuid_leaf(uint32_t leaf, uint32_t subleaf, uint32_t out[4])
; Вход:  edi = leaf, esi = subleaf, rdx = out
; Выход: out[0..3] = eax, ebx, ecx, edx
; Портит: rax, rcx, rdx, r8 (флаги не трогаются)
; Сохраняет: rbx (callee-saved; push/pop в прологе и эпилоге)
; ------------------------------------------------------------------------------
asm_cpuid_leaf:
    push rbx
    mov r8, rdx

    mov eax, edi
    mov ecx, esi
    cpuid

    mov dword [r8], eax
    mov dword [r8 + 4], ebx
    mov dword [r8 + 8], ecx
    mov dword [r8 + 12], edx

    pop rbx

    ret

; ------------------------------------------------------------------------------
; uint64_t asm_xgetbv0(void)
; Вход:  нет
; Выход: rax = XCR0 (edx:eax)
; Портит: rax, rcx, rdx, флаги (caller-saved)
; ------------------------------------------------------------------------------
asm_xgetbv0:
    xor ecx, ecx
    xgetbv
    shl rdx, 32
    or rax, rdx

    ret

section .note.GNU-stack noalloc noexec nowrite progbits
