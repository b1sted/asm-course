; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; inc_cf.asm — inc does not touch CF, add does; both bits go into the exit code.
; pushfq/pop temporarily save RFLAGS on the stack and take a snapshot into a
; register so the CF bit can be read; the stack layout is covered in lesson 09.

default rel

%define SYS_EXIT 60

section .text
    global _start

_start:
    ; clc clears CF to 0 before the experiment: otherwise the flag could remain
    ; from the previous operation and distort the snapshot.
    clc
    mov eax, 0xFFFFFFFF
    inc eax

after_inc:
    pushfq
    pop r8
    and r8d, 1

    clc
    mov ecx, 0xFFFFFFFF
    add ecx, 1

after_add:
    pushfq
    pop r9
    and r9d, 1

    shl r8d, 1
    or r8d, r9d

    ; syscall: exit(cf_after_inc * 2 + cf_after_add)
    mov eax, SYS_EXIT
    mov edi, r8d
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
