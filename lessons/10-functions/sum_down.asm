; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; sum_down.asm — tail recursion via jmp: rsp does not change between iterations.
; GDB reads the tail_iteration label on every turn.

default rel

%define SYS_EXIT 60
%define SUM_ARG 5

section .text
    global _start

; ------------------------------------------------------------------------------
; int64_t asm_sum_down(int64_t n, int64_t acc)
; Input:     rdi = n, rsi = accumulated sum
; Output:    rax = acc + 1 + 2 + ... + n; acc when n <= 0
; Clobbers:  rdi, rsi, rax, flags (caller-saved)
; ------------------------------------------------------------------------------
asm_sum_down:
tail_iteration:
    test rdi, rdi
    jle .done
    add rsi, rdi
    dec rdi
    jmp asm_sum_down

.done:
    mov rax, rsi

    ret

_start:
    mov rdi, SUM_ARG
    xor esi, esi
    call asm_sum_down
    mov edi, eax

    ; syscall: exit(asm_sum_down(SUM_ARG, 0))
    mov eax, SYS_EXIT
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
