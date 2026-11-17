; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; far_jmp_bad.asm — тело цикла длиннее 127 байт: короткий jmp до цели не достаёт.
; Файл намеренно не собирается, его читает только цель make test.

default rel

section .text
    global _start

_start:
    xor ecx, ecx

.far_check:
    cmp ecx, 4
    jge .far_done
    times 130 nop
    inc ecx
    jmp short .far_check

.far_done:
    ; syscall: exit(0)
    mov eax, 60
    xor edi, edi
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
