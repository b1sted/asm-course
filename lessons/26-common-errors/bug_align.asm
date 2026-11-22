; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; bug_align.asm — movaps требует 16-байтного адреса, а sub rsp, 8 сдвигает его.

default rel

%define SYS_EXIT 60

section .text
    global _start

_start:
    sub rsp, 8
    movaps [rsp], xmm0

    ; syscall: exit(0)
    mov eax, SYS_EXIT
    xor edi, edi
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
