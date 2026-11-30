; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; divbug.asm — three division modes: an unclean rdx and INT64_MIN / -1 raise #DE,
; while the correct call returns code 14.

default rel

%define SYS_EXIT 60

section .text
    global _start

; ------------------------------------------------------------------------------
; _start — the mode comes from the first byte of argv[1]: "min", "ok", or a dirty rdx.
; Input:     rsp -> argc, argv, NULL, envp, NULL
; Output:    does not return; exit code 14 for ok, otherwise the process dies on #DE
; Clobbers:  rax, rcx, rdx, rsi, rdi, r11, flags
; ------------------------------------------------------------------------------
_start:
    cmp qword [rsp], 2
    jl .dirty

    mov rsi, [rsp + 16]
    cmp byte [rsi], 'm'
    je .min
    cmp byte [rsi], 'o'
    je .ok

.dirty:
    mov rax, 0
    mov rdx, 2
    mov rcx, 2
    div rcx
    jmp .exit_ok

.min:
    mov rax, 0x8000000000000000
    cqo
    mov rcx, -1
    idiv rcx
    jmp .exit_ok

.ok:
    mov rax, 100
    cqo
    mov rcx, 7
    idiv rcx

.exit_ok:
    ; syscall: exit(quotient)
    mov edi, eax
    mov eax, SYS_EXIT
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
