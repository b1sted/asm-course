; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; bug_ret.asm — the function reserves a slot but does not restore rsp; ret reads zero.

default rel

%define SYS_EXIT 60

section .text
    global _start

_start:
    call asm_bad_ret

    ; syscall: exit(0)
    mov eax, SYS_EXIT
    xor edi, edi
    syscall

; ------------------------------------------------------------------------------
; asm_bad_ret: sub rsp, 8 without a matching add; ret reads 0 instead of the return address.
; Input:     none
; Output:    does not return
; Clobbers:  rsp, rip, flags
; ------------------------------------------------------------------------------
asm_bad_ret:
    sub rsp, 8
    mov qword [rsp], 0

    ret

section .note.GNU-stack noalloc noexec nowrite progbits
