; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; arena.asm — an mmap-backed arena: one page range for all allocations.

default rel

%define SYS_MMAP 9
%define SYS_MUNMAP 11
%define PROT_READ_WRITE 3
%define MAP_PRIVATE_ANON 0x22
%define PAGE_SHIFT 12
%define ARENA_ALIGN 16

; arena_t layout: [0] base, [8] size, [16] used.

section .text
    global asm_arena_init
    global asm_arena_alloc
    global asm_arena_destroy

; ------------------------------------------------------------------------------
; int asm_arena_init(arena_t *arena, size_t pages)
; Input:     rdi = arena, rsi = number of pages
; Output:    eax = 0 on success, -1 on error; arena fields are filled or zeroed
; Clobbers:  rax, rcx, rdx, rsi, rdi, r8, r9, r10, r11, flags
; Preserves: rbx (callee-saved; arena anchor, push/pop)
; ------------------------------------------------------------------------------
asm_arena_init:
    push rbx
    mov rbx, rdi
    shl rsi, PAGE_SHIFT

    ; syscall: mmap(NULL, pages * PAGE_SIZE, PROT_READ|PROT_WRITE, MAP_PRIVATE|MAP_ANONYMOUS, -1, 0)
    mov eax, SYS_MMAP
    xor edi, edi
    mov edx, PROT_READ_WRITE
    mov r10, MAP_PRIVATE_ANON
    mov r8, -1
    xor r9d, r9d
    syscall

    cmp rax, -4095
    jae .fail

    mov [rbx], rax
    mov [rbx + 8], rsi
    mov qword [rbx + 16], 0
    xor eax, eax
    pop rbx

    ret

.fail:
    mov qword [rbx], 0
    mov qword [rbx + 8], 0
    mov qword [rbx + 16], 0
    mov eax, -1
    pop rbx

    ret

; ------------------------------------------------------------------------------
; void *asm_arena_alloc(arena_t *arena, size_t bytes)
; Input:     rdi = arena, rsi = requested size
; Output:    rax = aligned block or NULL when exhausted
; Clobbers:  rax, rcx, rdx, rsi, r8, flags
; ------------------------------------------------------------------------------
asm_arena_alloc:
    add rsi, ARENA_ALIGN - 1
    and rsi, -ARENA_ALIGN

    mov rdx, [rdi + 16]
    mov r8, rdx
    add r8, rsi

    mov rcx, [rdi + 8]
    cmp r8, rcx
    ja .oom

    mov rax, [rdi]
    add rax, rdx
    mov [rdi + 16], r8

    ret

.oom:
    xor eax, eax

    ret

; ------------------------------------------------------------------------------
; void asm_arena_destroy(arena_t *arena)
; Input:     rdi = arena
; Output:    no value; arena fields are zeroed
; Clobbers:  rax, rcx, rsi, rdi, r11, flags
; Preserves: rbx (callee-saved; push/pop)
; ------------------------------------------------------------------------------
asm_arena_destroy:
    push rbx
    mov rbx, rdi
    mov rsi, [rbx + 8]
    test rsi, rsi
    jz .clear
    mov rdi, [rbx]

    ; syscall: munmap(base, size)
    mov eax, SYS_MUNMAP
    syscall

.clear:
    mov qword [rbx], 0
    mov qword [rbx + 8], 0
    mov qword [rbx + 16], 0
    pop rbx

    ret

section .note.GNU-stack noalloc noexec nowrite progbits
