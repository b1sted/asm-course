; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; bitpack.asm — два 4-битных поля в одном байте: упаковка и распаковка.

default rel

%define SYS_EXIT 60

section .text
    global _start

_start:
    mov eax, 0x0A
    mov ecx, 0x07
    shl eax, 4
    or eax, ecx
after_pack:

    mov r8d, eax
    mov edx, eax
    and edx, 0x0F
    shr eax, 4
after_unpack:

    ; syscall: exit(packed_byte)
    mov eax, SYS_EXIT
    mov edi, r8d
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
