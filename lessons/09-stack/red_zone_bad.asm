; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; red_zone_bad.asm — значение в red zone не переживает call: адрес возврата
; ложится ровно в [rsp - 8] (механика call/ret — в уроке 10).
; Код возврата 1 означает, что слот затёрт.

default rel

%define SYS_EXIT 60
%define SENTINEL 0xAAAAAAAAAAAAAAAA

section .text
    global _start

_start:
    mov rax, SENTINEL
    mov qword [rsp - 8], rax
    call helper

after_call:
    mov rbx, qword [rsp - 8]

after_reload:
    mov rcx, SENTINEL
    cmp rbx, rcx
    jne .clobbered
    xor edi, edi
    jmp .exit

.clobbered:
    mov edi, 1

.exit:
    ; syscall: exit(red_zone_clobbered)
    mov eax, SYS_EXIT
    syscall

helper:
    ret

section .note.GNU-stack noalloc noexec nowrite progbits
