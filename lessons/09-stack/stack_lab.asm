; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; stack_lab.asm — push/pop сдвигают rsp, red zone лежит ниже rsp без сдвига.
; r15 не участвует в вычислениях и не затирается syscall — в нём стартовый rsp.
; Контрольные метки at_pushed, at_popped и at_red_zone читает GDB.

default rel

%define SYS_EXIT 60

section .text
    global _start

_start:
    mov r15, rsp

    mov r8, 0x1111111111111111
    push r8

    mov r9, 0x2222222222222222
    push r9

at_pushed:
    mov rax, qword [rsp]
    pop rdx
    pop rcx

at_popped:
    mov r10, 0xAAAA0000BBBB1111
    mov qword [rsp - 8], r10

    mov r11, 0xCCCC0000DDDD2222
    mov qword [rsp - 128], r11

    mov r10, 0xEEEE0000FFFF3333
    mov qword [rsp - 120], r10

at_red_zone:
    ; syscall: exit(0)
    mov eax, SYS_EXIT
    xor edi, edi
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
