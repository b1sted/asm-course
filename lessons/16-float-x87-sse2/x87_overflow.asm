; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; x87_overflow.asm — eight x87 slots and a ninth fld.

default rel

%define SYS_EXIT 60
%define EXIT_OK 42

section .rodata
    values: dd 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0

section .text
    global _start

; ------------------------------------------------------------------------------
; _start — loads eight values, then a ninth fld with a full stack.
; Input:     none
; Output:    does not return; exit code 42 if the x87 exception is masked
; Clobbers:  rax, rbx, rcx, rdi, r11, the x87 stack, flags
; ------------------------------------------------------------------------------
_start:
    lea rbx, [values]
    mov ecx, 8

.loop:
    fld dword [rbx]
    add rbx, 4
    dec ecx
    jnz .loop

after_fld8:
    fld dword [rbx]

after_fld9:
    ; syscall: exit(EXIT_OK)
    mov edi, EXIT_OK
    mov eax, SYS_EXIT
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
