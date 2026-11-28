; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; mem_layout.asm — три секции данных и порядок байтов в памяти.

default rel

%define SYS_WRITE 1
%define SYS_EXIT 60
%define STDOUT 1

section .rodata
    banner: db "value32 = 0x11223344, value64 = 0x1122334455667788", 10
    banner_len: equ $ - banner

section .data
    value32: dd 0x11223344
    value64: dq 0x1122334455667788

section .bss
    scratch: resb 16

section .text
    global _start

_start:
    ; syscall: write(STDOUT, banner, banner_len)
    mov eax, SYS_WRITE
    mov edi, STDOUT
    lea rsi, [banner]
    mov edx, banner_len
    syscall

    ; читает value32 из .data, прибавляет 1 и сохраняет результат в .bss
    mov eax, dword [value32]
    add eax, 1
    mov dword [scratch], eax

after_mem_rw:
    ; syscall: exit(0)
    mov eax, SYS_EXIT
    xor edi, edi
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
