; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; flags_lab.asm — ZF, SF, CF и OF на границах 8/32/64-битных операндов.

default rel

%define SYS_EXIT 60

section .text
    global _start

_start:
    mov eax, 0xFFFFFFFF
    add eax, 1

after_u32_wrap:
    mov eax, 0x7FFFFFFF
    add eax, 1

after_s32_overflow:
    mov rax, 0xFFFFFFFFFFFFFFFF
    add rax, 1

after_u64_wrap:
    mov al, 0x80
    add al, 0x80

after_u8_wrap:
    mov ebx, 5
    sub ebx, 5

after_sub_zero:
    mov eax, 100
    sub eax, 200

after_sub_borrow:
    mov eax, 0x2A
    cmp eax, 0x2A

after_cmp_equal:
    mov ebx, 0xF0
    test ebx, 0x0F

after_test_zero:
    ; syscall: exit(0)
    mov eax, SYS_EXIT
    xor edi, edi
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
