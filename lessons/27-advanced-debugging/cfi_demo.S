/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

/* cfi_demo.S — the same frame body twice: with .cfi_* and without them. */

    .text
    .globl asm_with_cfi
    .type asm_with_cfi, @function
asm_with_cfi:
    .cfi_startproc
    push %rbx
    .cfi_def_cfa_offset 16
    .cfi_offset %rbx, -16

    push %rbp
    .cfi_def_cfa_offset 24
    .cfi_offset %rbp, -24

    xor %ebp, %ebp
    mov %rsp, %rbx
    .cfi_def_cfa_register %rbx
    and $-16, %rsp

    call asm_fault

    mov %rbx, %rsp
    pop %rbp
    .cfi_def_cfa %rsp, 16
    pop %rbx
    .cfi_def_cfa %rsp, 8

    ret
    .cfi_endproc
    .size asm_with_cfi, .-asm_with_cfi

    .globl asm_without_cfi
    .type asm_without_cfi, @function
asm_without_cfi:
    push %rbx
    push %rbp

    xor %ebp, %ebp
    mov %rsp, %rbx
    and $-16, %rsp

    call asm_fault

    mov %rbx, %rsp
    pop %rbp
    pop %rbx

    ret
    .size asm_without_cfi, .-asm_without_cfi

    .section .note.GNU-stack,"",@progbits
