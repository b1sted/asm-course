; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; hello_contract.asm — the first conversation with the kernel: write and exit via syscall.

default rel

%define SYS_WRITE 1
%define SYS_EXIT 60
%define STDOUT 1

section .rodata
    message: db "hello, kernel", 10
    message_len: equ $ - message

section .text
    global _start

; ------------------------------------------------------------------------------
; _start — the entry point whose address the kernel takes from the ELF header.
; Input:     rsp -> argc, argv, envp (not read in this lesson)
; Output:    does not return; the exit code is the result of write (14 bytes)
; Clobbers:  rax, rcx, rdx, rsi, rdi, r11 (syscall contract; flags are untouched)
; ------------------------------------------------------------------------------
_start:
    ; syscall: write(STDOUT, message, message_len)
    mov eax, SYS_WRITE
    mov edi, STDOUT
    lea rsi, [message]
    mov edx, message_len
    syscall

    ; syscall: exit(rax)
    mov rdi, rax
    mov eax, SYS_EXIT
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
