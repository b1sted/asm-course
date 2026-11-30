; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; dec_bench.asm — the same empty body, but dec decrements the counter and jnz
; takes the branch. A comparison pair for loop_bench.asm at the same iteration count.

default rel

%define SYS_EXIT 60
%define ITERATIONS 100000000

section .text
    global _start

_start:
    mov ecx, ITERATIONS

.loop:
    dec ecx
    jnz .loop

    ; syscall: exit(0)
    xor edi, edi
    mov eax, SYS_EXIT
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
