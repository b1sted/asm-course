; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; args_inspect.asm — argc, argv and envp lie on the process's initial stack.
; GDB reads the envp_ready label: r10 already points to envp.

default rel

%define SYS_WRITE 1
%define SYS_EXIT 60
%define STDOUT 1

section .rodata
    msg_none: db "(no args)", 10
    msg_none_len: equ $ - msg_none

section .text
    global _start

; ------------------------------------------------------------------------------
; _start — prints argv[1] or "(no args)" and exits with argc as the code.
; Input:     rsp -> argc, argv, NULL, envp, NULL
; Output:    does not return; exit code argc
; Clobbers:  rax, rcx, rdx, rsi, rdi, r8, r9, r10, r11, flags
; ------------------------------------------------------------------------------
_start:
    mov r8, [rsp]
    lea r9, [rsp + 8]
    lea r10, [r9 + r8 * 8 + 8]

envp_ready:
    cmp r8, 2
    jl .no_arg
    mov rsi, [r9 + 8]
    xor edx, edx

.len_loop:
    cmp byte [rsi + rdx], 0
    je .print
    inc rdx
    jmp .len_loop

.no_arg:
    lea rsi, [msg_none]
    mov edx, msg_none_len

.print:
    ; syscall: write(STDOUT, rsi, rdx) — argv[1] or "(no args)"
    mov eax, SYS_WRITE
    mov edi, STDOUT
    syscall

    ; syscall: exit(argc)
    mov edi, r8d
    mov eax, SYS_EXIT
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
