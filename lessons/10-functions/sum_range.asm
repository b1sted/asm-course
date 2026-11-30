; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; sum_range.asm — recursive sum 1..n with a full rbp frame.
; The frame_probe label is for GDB: rbp shows the saved frame pointer, the
; return address and the argument, but not the variable names.

default rel

%define SYS_EXIT 60
%define SUM_ARG 5

section .text
    global _start

; ------------------------------------------------------------------------------
; int64_t asm_sum_range(int64_t n)
; Input:     rdi = n
; Output:    rax = 1 + 2 + ... + n; 0 when n <= 0
; Clobbers:  rdi, rax, flags (caller-saved)
; Preserves: rbp (callee-saved; push rbp in the prologue, leave in the epilogue)
; ------------------------------------------------------------------------------
asm_sum_range:
    push rbp
    mov rbp, rsp
    sub rsp, 16
    mov qword [rbp - 8], rdi

frame_probe:
    test rdi, rdi
    jle .zero

    dec rdi
    call asm_sum_range
    add rax, qword [rbp - 8]
    jmp .done

.zero:
    xor eax, eax

.done:
    leave

    ret

_start:
    mov rdi, SUM_ARG
    call asm_sum_range
    mov edi, eax

    ; syscall: exit(asm_sum_range(SUM_ARG))
    mov eax, SYS_EXIT
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
