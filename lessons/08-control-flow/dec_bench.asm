; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; dec_bench.asm — то же пустое тело, но счётчик уменьшает dec, а переход
; выполняет jnz. Пара для сравнения с loop_bench.asm на том же числе итераций.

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
