; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; divbug.asm — три режима деления: неочищенный rdx и INT64_MIN / -1 дают #DE,
; корректный вызов возвращает код 14.

default rel

%define SYS_EXIT 60

section .text
    global _start

; ------------------------------------------------------------------------------
; _start — режим выбирается первым байтом argv[1]: "min", "ok" или неочищенный rdx.
; Вход:  rsp -> argc, argv, NULL, envp, NULL
; Выход: не возвращается; код возврата 14 для ok, иначе процесс гибнет на #DE
; Портит: rax, rcx, rdx, rsi, rdi, r11, флаги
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
