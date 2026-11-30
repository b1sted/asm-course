; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; watch.asm — a loop writing to a global counter: a watchpoint and perf stat target.

default rel

%define SYS_EXIT 60
%define ITERATIONS 200000000

section .data
    align 8
    counter: dq 0

section .text
    global _start

_start:
    mov rcx, ITERATIONS

.loop:
    inc qword [counter]
    dec rcx
    jnz .loop

    ; syscall: exit(0)
    mov eax, SYS_EXIT
    xor edi, edi
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
