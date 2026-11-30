; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; lea_math.asm — lea computes an address as base + index*scale + disp without
; reading memory. GDB reads the after_index and after_scale labels.

default rel

%define SYS_EXIT 60

section .data
    align 4
    cells: dd 10, 20, 30, 40, 50, 60, 70, 80

section .text
    global _start

; ------------------------------------------------------------------------------
; _start — two lea instructions with different scales; the exit code is cells[5].
; Input:     none
; Output:    does not return; exit code 60
; Clobbers:  rax, rbx, rcx, rdx, rsi, rdi, r11 (flags are untouched)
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
