; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; tls_demo.asm — потоково-локальная переменная в .tbss через базу fs.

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
; Вход:  нет
; Выход: нет; счётчик текущего потока увеличен на 1
; Портит: rax, флаги (caller-saved; пишет в TLS-счётчик)
; ------------------------------------------------------------------------------
asm_tls_bump:
    mov rax, [rel tls_counter wrt ..gottpoff]
    inc qword [fs:rax]

    ret

; ------------------------------------------------------------------------------
; uint64_t asm_tls_get(void)
; Вход:  нет
; Выход: rax = значение счётчика текущего потока
; Портит: rax (caller-saved; флаги не трогаются)
; ------------------------------------------------------------------------------
asm_tls_get:
    mov rax, [rel tls_counter wrt ..gottpoff]
    mov rax, [fs:rax]

    ret

section .note.GNU-stack noalloc noexec nowrite progbits
