; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; avx_kernels.asm — sum of eight int32 values and byte search on AVX2.

default rel

section .text
    global asm_avx_sum8
    global asm_avx_find_byte

; ------------------------------------------------------------------------------
; int32_t asm_avx_sum8(const int32_t *arr)
; Input:     rdi = arr, exactly 8 int32_t elements
; Output:    eax = sum of all eight values
; Clobbers:  rax, ymm2, ymm3, upper halves of ymm0–ymm15 (flags are untouched)
; ------------------------------------------------------------------------------
asm_avx_sum8:
    vmovdqu ymm2, [rdi]
    vextracti128 xmm3, ymm2, 1

    vpaddd xmm2, xmm2, xmm3
    vphaddd xmm2, xmm2, xmm2
    vphaddd xmm2, xmm2, xmm2

    vmovd eax, xmm2
    vzeroupper

    ret

; ------------------------------------------------------------------------------
; int64_t asm_avx_find_byte(const uint8_t *buf, size_t len, uint8_t needle)
; Input:     rdi = buf, rsi = len, edx = byte to find
; Output:    rax = index of the first match or -1
; Clobbers:  rax, rcx, rdx, r8, ymm0, ymm1, upper halves of ymm0–ymm15, flags
; ------------------------------------------------------------------------------
asm_avx_find_byte:
    xor eax, eax
    vmovd xmm1, edx
    vpbroadcastb ymm1, xmm1

    mov rcx, rsi
    and rcx, -32
    jz .tail

.loop32:
    vmovdqu ymm0, [rdi + rax]
    vpcmpeqb ymm0, ymm0, ymm1
    vpmovmskb r8d, ymm0

    test r8d, r8d
    jnz .hit

    add rax, 32
    cmp rax, rcx
    jb .loop32

.tail:
    cmp rax, rsi
    jae .miss

.tail_loop:
    cmp byte [rdi + rax], dl
    je .done
    inc rax
    cmp rax, rsi
    jb .tail_loop

.miss:
    mov rax, -1

.done:
    vzeroupper

    ret

.hit:
    tzcnt edx, r8d
    add rax, rdx
    jmp .done

section .note.GNU-stack noalloc noexec nowrite progbits
