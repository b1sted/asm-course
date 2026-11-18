; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; loop_bench.asm — пустое тело и loop: измеряется только стоимость управления
; циклом. 100 000 000 итераций; perf stat считает такты и макро-операции.

default rel

%define SYS_EXIT 60
%define ITERATIONS 100000000

section .text
    global _start

_start:
    mov ecx, ITERATIONS

.loop:
    loop .loop

    ; syscall: exit(0)
    xor edi, edi
    mov eax, SYS_EXIT
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
