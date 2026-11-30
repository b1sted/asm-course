; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; cmp_jg_ja.asm — the same bytes 0xFFFFFFFF and 1: signed jg does not take the
; branch, unsigned ja does. Bit 0 records jg, bit 1 records ja.

default rel

%define SYS_EXIT 60

section .text
    global _start

_start:
    mov eax, -1
    mov ebx, 1
    xor r8d, r8d

    cmp eax, ebx
    jg signed_taken
    jmp signed_end

signed_taken:
    or r8d, 1

signed_end:
    cmp eax, ebx
    ja unsigned_taken
    jmp unsigned_end

unsigned_taken:
    or r8d, 2

unsigned_end:
    ; syscall: exit(bits)
    mov edi, r8d
    mov eax, SYS_EXIT
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
