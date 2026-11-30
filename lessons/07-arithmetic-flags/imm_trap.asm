; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; imm_trap.asm — shl by 4 multiplies by 16, while the shift count is masked by width.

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
