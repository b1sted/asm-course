; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; tls_demo.asm — a thread-local variable in .tbss via the fs base.

default rel

section .tbss
    align 8
    global tls_counter
    tls_counter: resq 1

section .text
    global asm_tls_bump
    global asm_tls_get

; ------------------------------------------------------------------------------
; void asm_tls_bump(void)
; Input:     none
; Output:    none; the current thread's counter is incremented by 1
; Clobbers:  rax, flags (caller-saved; writes to the TLS counter)
; ------------------------------------------------------------------------------
asm_tls_bump:
    mov rax, [rel tls_counter wrt ..gottpoff]
    inc qword [fs:rax]

    ret

; ------------------------------------------------------------------------------
; uint64_t asm_tls_get(void)
; Input:     none
; Output:    rax = current thread's counter value
; Clobbers:  rax (caller-saved; flags are untouched)
; ------------------------------------------------------------------------------
asm_tls_get:
    mov rax, [rel tls_counter wrt ..gottpoff]
    mov rax, [fs:rax]

    ret

section .note.GNU-stack noalloc noexec nowrite progbits
