; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; probe.asm — the asm_marker function: returns the address of a string in .rodata.

default rel

section .rodata
    marker: db "asm", 0

section .text
    global asm_marker

; ------------------------------------------------------------------------------
; const char *asm_marker(void)
; Input:     none
; Output:    rax = address of the marker string
; Clobbers:  nothing except rax (flags are untouched)
; ------------------------------------------------------------------------------
asm_marker:
    lea rax, [marker]

    ret

section .note.GNU-stack noalloc noexec nowrite progbits
