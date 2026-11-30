; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; max_array.asm — maximum key in an array of {key, tag} structs up to the -1 marker.
; GDB reads the .scan_probe label: edx holds the current key.

default rel

%define SYS_EXIT 60
%define SENTINEL -1

section .data
    align 4
    values: dd 3, 100, 17, 101, 9, 102, 42, 103, 8, 104, -1, 0

section .text
    global _start

; ------------------------------------------------------------------------------
; int32_t asm_max_array(const struct pair *arr)
; Input:     rdi = address of the first {int32_t key; int32_t tag} struct;
;            key == -1 marks the end
; Output:    eax = maximum key before the -1 marker
; Clobbers:  rax, rcx, rdx, r8, flags (caller-saved)
; ------------------------------------------------------------------------------
asm_max_array:
    mov eax, dword [rdi]

    xor ecx, ecx
    inc rcx

.loop:
    mov edx, dword [rdi + rcx * 8]

.scan_probe:
    cmp edx, SENTINEL
    je .done

    mov r8d, dword [rdi + rcx * 8 + 4]
    cmp edx, eax
    jle .next
    mov eax, edx

.next:
    inc rcx
    jmp .loop

.done:
    ret

_start:
    lea rdi, [values]
    call asm_max_array
    mov edi, eax

    ; syscall: exit(asm_max_array(values))
    mov eax, SYS_EXIT
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
