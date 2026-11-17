; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; sum_loop.asm — один и тот же цикл вверх (for) и вниз (while); сумма уходит
; в код возврата. Контрольные метки after_for и after_while читает GDB.

default rel

%define SYS_EXIT 60
%define FOR_LIMIT 10
%define WHILE_START 10

section .text
    global _start

_start:
    xor eax, eax
    xor ecx, ecx

.for_check:
    cmp ecx, FOR_LIMIT
    jge after_for
    add eax, ecx
    inc ecx
    jmp .for_check

after_for:
    mov ecx, WHILE_START

.while_check:
    test ecx, ecx
    jz after_while
    add eax, ecx
    dec ecx
    jmp .while_check

after_while:
    ; syscall: exit(sum)
    mov edi, eax
    mov eax, SYS_EXIT
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
