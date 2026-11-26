; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; inc_cf.asm — inc не трогает CF, add трогает; оба бита уходят в код возврата.
; pushfq/pop временно сохраняют RFLAGS в стек и снимают снимок в регистр,
; чтобы прочитать бит CF; устройство стека разбирается в уроке 09.

default rel

%define SYS_EXIT 60

section .text
    global _start

_start:
    ; clc сбрасывает CF в 0 до опыта: иначе флаг мог остаться
    ; от предыдущей операции и исказить снимок.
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
