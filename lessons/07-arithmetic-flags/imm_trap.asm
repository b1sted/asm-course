; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; imm_trap.asm — shl на 4 даёт ×16, а счётчик сдвига маскируется по ширине.

default rel

%define SYS_EXIT 60

section .text
    global _start

_start:
    mov eax, 1
    shl eax, 4
after_shl4:

    mov ecx, 1
    shl ecx, 32
after_shl32:

    mov edx, 1
    shl rdx, 32
after_shl64:

    mov edi, eax

    ; syscall: exit(result_of_shl4)
    mov eax, SYS_EXIT
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
