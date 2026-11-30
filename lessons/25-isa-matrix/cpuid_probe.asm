; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; cpuid_probe.asm — CPUID and XGETBV without libc wrappers.

default rel

section .text
    global asm_cpuid_leaf
    global asm_xgetbv0

; ------------------------------------------------------------------------------
; void asm_cpuid_leaf(uint32_t leaf, uint32_t subleaf, uint32_t out[4])
; Input:     edi = leaf, esi = subleaf, rdx = out
; Output:    out[0..3] = eax, ebx, ecx, edx
; Clobbers:  rax, rcx, rdx, r8 (flags are untouched)
; Preserves: rbx (callee-saved; push/pop in the prologue and epilogue)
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
; Input:     none
; Output:    rax = XCR0 (edx:eax)
; Clobbers:  rax, rcx, rdx, flags (caller-saved)
; ------------------------------------------------------------------------------
asm_xgetbv0:
    xor ecx, ecx
    xgetbv
    shl rdx, 32
    or rax, rdx

    ret

section .note.GNU-stack noalloc noexec nowrite progbits
