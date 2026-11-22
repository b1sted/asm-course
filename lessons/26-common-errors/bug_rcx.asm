; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; bug_rcx.asm — четвёртый аргумент syscall идёт в r10, а не в rcx.

default rel

%define SYS_MMAP 9
%define SYS_EXIT 60
%define PAGE_SIZE 4096
%define PROT_RW 3
%define MAP_FLAGS 0x22

section .text
    global _start

_start:
    xor r10d, r10d

    ; syscall: mmap(NULL, PAGE_SIZE, PROT_READ|PROT_WRITE, MAP_PRIVATE|MAP_ANONYMOUS, -1, 0)
    mov eax, SYS_MMAP
    xor edi, edi
    mov esi, PAGE_SIZE
    mov edx, PROT_RW
    mov rcx, MAP_FLAGS
    mov r8, -1
    xor r9d, r9d
    syscall

    cmp rax, -4095
    jae .err

    ; syscall: exit(0)
    mov eax, SYS_EXIT
    xor edi, edi
    syscall

.err:
    neg rax
    mov edi, eax

    ; syscall: exit(errno)
    mov eax, SYS_EXIT
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
