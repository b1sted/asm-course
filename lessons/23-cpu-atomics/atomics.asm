; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; atomics.asm — a spinlock on xchg, a trylock and a futex lock.

default rel

%define SYS_FUTEX 202
%define FUTEX_WAIT 0
%define FUTEX_WAKE 1

section .text
    global asm_spin_lock
    global asm_spin_trylock
    global asm_spin_unlock
    global asm_futex_lock
    global asm_futex_unlock

; ------------------------------------------------------------------------------
; void asm_spin_lock(uint32_t *lock)
; Input:     rdi = address of the lock word (0 — free, 1 — taken)
; Output:    none; *lock = 1 after acquisition
; Clobbers:  rax, flags (writes to [rdi])
; ------------------------------------------------------------------------------
asm_spin_lock:
    mov eax, 1

.retry:
    xchg eax, [rdi]
    test eax, eax
    jz .done

.spin:
    pause
    cmp dword [rdi], 0
    jne .spin
    mov eax, 1
    jmp .retry

.done:
    ret

; ------------------------------------------------------------------------------
; int asm_spin_trylock(uint32_t *lock)
; Input:     rdi = address of the lock word
; Output:    eax = 1 on acquisition (then *lock = 1), 0 if taken
; Clobbers:  rax, flags (writes to [rdi])
; ------------------------------------------------------------------------------
asm_spin_trylock:
    mov eax, 1
    xchg eax, [rdi]
    test eax, eax
    setz al
    movzx eax, al

    ret

; ------------------------------------------------------------------------------
; void asm_spin_unlock(uint32_t *lock)
; Input:     rdi = address of the lock word
; Output:    none; *lock = 0
; Clobbers:  nothing (flags are untouched; writes to [rdi])
; ------------------------------------------------------------------------------
asm_spin_unlock:
    mov dword [rdi], 0

    ret

; ------------------------------------------------------------------------------
; void asm_futex_lock(uint32_t *lock)
; Input:     rdi = address of the lock word
; Output:    none; *lock = 1 after acquisition
; Clobbers:  rax, rcx, rsi, rdx, r10, r11, flags (syscall clobbers rcx and r11)
; ------------------------------------------------------------------------------
asm_futex_lock:
    mov ecx, 1
    xor eax, eax
    lock cmpxchg dword [rdi], ecx
    je .done

.retry:
    cmp dword [rdi], 0
    je .acquire

    ; syscall: futex(lock, FUTEX_WAIT, 1, NULL)
    mov eax, SYS_FUTEX
    mov esi, FUTEX_WAIT
    mov edx, 1
    xor r10d, r10d
    syscall

.acquire:
    mov ecx, 1
    xor eax, eax
    lock cmpxchg dword [rdi], ecx
    jne .retry

.done:
    ret

; ------------------------------------------------------------------------------
; void asm_futex_unlock(uint32_t *lock)
; Input:     rdi = address of the lock word
; Output:    none; *lock = 0
; Clobbers:  rax, rcx, rsi, rdx, r11 (flags are untouched; writes to [rdi])
; ------------------------------------------------------------------------------
asm_futex_unlock:
    mov dword [rdi], 0

    ; syscall: futex(lock, FUTEX_WAKE, 1)
    mov eax, SYS_FUTEX
    mov esi, FUTEX_WAKE
    mov edx, 1
    syscall

    ret

section .note.GNU-stack noalloc noexec nowrite progbits
