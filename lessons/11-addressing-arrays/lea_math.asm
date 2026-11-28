; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; lea_math.asm — lea считает адрес по формуле base + index*scale + disp
; без чтения памяти. Метки after_index и after_scale читает GDB.

default rel

%define SYS_EXIT 60

section .data
    align 4
    cells: dd 10, 20, 30, 40, 50, 60, 70, 80

section .text
    global _start

; ------------------------------------------------------------------------------
; _start — два lea с разными scale, код возврата — cells[5].
; Вход:  нет
; Выход: не возвращается; код возврата 60
; Портит: rax, rbx, rcx, rdx, rsi, rdi, r11 (флаги не трогаются)
; ------------------------------------------------------------------------------
_start:
    lea rbx, [cells]
    mov rcx, 3

    lea rax, [rbx + rcx * 4 + 8]

after_index:
    mov edx, dword [rax]

    lea rsi, [rbx + rcx * 8]

after_scale:
    mov edi, edx

    ; syscall: exit(cells[5])
    mov eax, SYS_EXIT
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
