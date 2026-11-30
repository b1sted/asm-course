; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; rcx_clobber.asm — syscall clobbers rcx (the return address) and r11 (RFLAGS).
; GDB reads the after_syscall label: there rcx == rip and r11 == eflags.

default rel

%define SYS_WRITE 1
%define SYS_OPEN 2
%define SYS_EXIT 60
%define STDOUT 1

section .rodata
    msg: db "syscall clobbers rcx and r11", 10
    msg_len: equ $ - msg
    missing: db "/proc/self/fd/999999", 0

section .text
    global _start

; ------------------------------------------------------------------------------
; _start — puts markers into rcx and r11, performs write, then opens a missing file.
; Input:     none
; Output:    does not return; exit code 12: 2 clobbered registers + 10 for -ENOENT
; Clobbers:  rax, rcx, rdx, rsi, rdi, r8, r11, flags
; ------------------------------------------------------------------------------
_start:
    mov rcx, 0x1111111111111111
    mov r11, 0x2222222222222222

    ; syscall: write(STDOUT, msg, msg_len)
    mov eax, SYS_WRITE
    mov edi, STDOUT
    lea rsi, [msg]
    mov edx, msg_len
    syscall

after_syscall:
    xor r8d, r8d
    mov rax, 0x1111111111111111
    cmp rcx, rax
    je .rcx_kept
    inc r8d

.rcx_kept:
    mov rax, 0x2222222222222222
    cmp r11, rax
    je .r11_kept
    inc r8d

.r11_kept:
    ; syscall: open("/proc/self/fd/999999", O_RDONLY)
    mov eax, SYS_OPEN
    lea rdi, [missing]
    xor esi, esi
    xor edx, edx
    syscall

raw_errno:
    cmp rax, -2
    jne .errno_done
    add r8d, 10

.errno_done:
    ; syscall: exit(r8d) — 12 with rcx/r11 clobbered and raw -ENOENT
    mov edi, r8d
    mov eax, SYS_EXIT
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
