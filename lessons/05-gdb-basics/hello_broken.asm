; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; hello_broken.asm — the hello program from lesson 04 for a debugging session.

default rel

%define SYS_WRITE 1
%define SYS_EXIT 60
%define STDOUT 1

section .rodata
    message: db "hello from gdb!!", 10

section .text
    global _start

; ------------------------------------------------------------------------------
; _start — the entry point; the kernel transfers control to the address from the ELF header.
; Input:     rsp -> argc, argv, envp (unused)
; Output:    does not return; exit code 0
; Clobbers:  rax, rcx, rdx, rsi, rdi, r11 (syscall contract; flags are untouched)
; ------------------------------------------------------------------------------
_start:
    ; The length is passed as a separate write argument; its value is yet to be verified.
    ; syscall: write(STDOUT, message, 16)
    mov eax, SYS_WRITE
    mov edi, STDOUT
    lea rsi, [message]
    mov edx, 16
    syscall

    ; syscall: exit(0)
    mov edi, 0
    mov eax, SYS_EXIT
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
