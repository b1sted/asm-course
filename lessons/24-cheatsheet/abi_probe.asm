; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; abi_probe.asm — four facts from the cheatsheet: arguments, SIB, RFLAGS and callee-saved.

default rel

%define FLAGS_MASK 0x8C1

section .text
    global asm_sum6
    global asm_pick_sib
    global asm_flags_probe
    global asm_callee_saved

; ------------------------------------------------------------------------------
; int64_t asm_sum6(int64_t a, int64_t b, int64_t c, int64_t d, int64_t e, int64_t f)
; Input:     rdi, rsi, rdx, rcx, r8, r9
; Output:    rax = a + b + c + d + e + f
; Clobbers:  rax, flags (caller-saved)
; ------------------------------------------------------------------------------
asm_sum6:
    lea rax, [rdi + rsi]
    add rax, rdx
    add rax, rcx
    add rax, r8
    add rax, r9

    ret

; ------------------------------------------------------------------------------
; int32_t asm_pick_sib(const int32_t *arr, size_t index)
; Input:     rdi = arr, rsi = index
; Output:    eax = arr[index]
; Clobbers:  rax (flags are untouched)
; ------------------------------------------------------------------------------
asm_pick_sib:
    mov eax, dword [rdi + rsi * 4]

    ret

; ------------------------------------------------------------------------------
; uint64_t asm_flags_probe(int64_t a, int64_t b)
; Input:     rdi = a, rsi = b
; Output:    rax = CF, ZF, SF and OF from a - b in bits 0, 6, 7 and 11
; Clobbers:  rax, flags
; ------------------------------------------------------------------------------
asm_flags_probe:
    mov rax, rdi
    sub rax, rsi
    pushfq
    pop rax
    and eax, FLAGS_MASK

    ret

; ------------------------------------------------------------------------------
; uint64_t asm_callee_saved(uint64_t x)
; Input:     rdi = x
; Output:    rax = x + 0x1111 + 0x2222
; Clobbers:  rax, flags (caller-saved)
; Preserves: rbx, r12 (callee-saved; push/pop in the prologue and epilogue)
; ------------------------------------------------------------------------------
asm_callee_saved:
    push rbx
    push r12

    mov rbx, 0x1111
    mov r12, 0x2222

    lea rax, [rdi + rbx]
    add rax, r12

    pop r12
    pop rbx

    ret

section .note.GNU-stack noalloc noexec nowrite progbits
