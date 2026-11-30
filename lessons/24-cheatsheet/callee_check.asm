; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; callee_check.asm — checks that asm_callee_saved preserves rbx and r12.

default rel

%define CANARY_RBX 0x0BADC0DE
%define CANARY_R12 0x0D15EA5E
%define CALLEE_BIAS 0x3333

section .text
    global asm_callee_check
    extern asm_callee_saved

; ------------------------------------------------------------------------------
; uint64_t asm_callee_check(uint64_t x)
; Input:     rdi = x
; Output:    rax = 1 if asm_callee_saved returned x + 0x3333 and preserved rbx/r12,
;            otherwise 0
; Clobbers:  rax, rcx, flags (caller-saved)
; Preserves: rbx, r12, r13 (callee-saved; push/pop in the prologue and epilogue)
; ------------------------------------------------------------------------------
asm_callee_check:
    push rbx
    push r12
    push r13

    mov rbx, CANARY_RBX
    mov r12, CANARY_R12
    lea r13, [rdi + CALLEE_BIAS]

    call asm_callee_saved

    xor ecx, ecx
    cmp rbx, CANARY_RBX
    jne .done
    cmp r12, CANARY_R12
    jne .done
    cmp rax, r13
    jne .done
    mov ecx, 1

.done:
    mov rax, rcx

    pop r13
    pop r12
    pop rbx

    ret

section .note.GNU-stack noalloc noexec nowrite progbits
