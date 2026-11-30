; SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

; mmap_file.asm — print a file via mmap: kernel pages instead of read().

default rel

%define SYS_WRITE 1
%define SYS_OPEN 2
%define SYS_CLOSE 3
%define SYS_LSEEK 8
%define SYS_MMAP 9
%define SYS_MUNMAP 11
%define SYS_EXIT 60
%define PROT_READ 1
%define MAP_PRIVATE 2
%define SEEK_END 2
%define STDOUT 1
%define STDERR 2
%define EXIT_FAILURE 1

section .rodata
    path: db "build/sample.txt", 0
    err_open: db "mmap_file: open failed", 10
    err_open_len: equ $ - err_open
    err_map: db "mmap_file: mmap failed", 10
    err_map_len: equ $ - err_map

section .text
    global _start

_start:
    ; syscall: open(path, O_RDONLY)
    mov eax, SYS_OPEN
    lea rdi, [path]
    xor esi, esi
    xor edx, edx
    syscall

    test rax, rax
    js .fail_open
    mov r12, rax

    ; syscall: lseek(fd, 0, SEEK_END)
    mov eax, SYS_LSEEK
    mov rdi, r12
    xor esi, esi
    mov edx, SEEK_END
    syscall

    test rax, rax
    jle .fail_lseek
    mov r13, rax

    ; syscall: mmap(NULL, size, PROT_READ, MAP_PRIVATE, fd, 0)
    mov eax, SYS_MMAP
    xor edi, edi
    mov rsi, r13
    mov edx, PROT_READ
    mov r10, MAP_PRIVATE
    mov r8, r12
    xor r9d, r9d
    syscall

    cmp rax, -4095
    jae .fail_map
    mov r14, rax

    ; syscall: write(STDOUT, map, size)
    mov eax, SYS_WRITE
    mov edi, STDOUT
    mov rsi, r14
    mov rdx, r13
    syscall

    ; syscall: munmap(map, size)
    mov eax, SYS_MUNMAP
    mov rdi, r14
    mov rsi, r13
    syscall

    ; syscall: close(fd)
    mov eax, SYS_CLOSE
    mov rdi, r12
    syscall

    ; syscall: exit(0)
    mov eax, SYS_EXIT
    xor edi, edi
    syscall

.fail_lseek:
    ; syscall: close(fd)
    mov eax, SYS_CLOSE
    mov rdi, r12
    syscall

    jmp .fail_exit

.fail_map:
    ; syscall: close(fd)
    mov eax, SYS_CLOSE
    mov rdi, r12
    syscall

    ; syscall: write(STDERR, err_map, err_map_len)
    mov eax, SYS_WRITE
    mov edi, STDERR
    lea rsi, [err_map]
    mov edx, err_map_len
    syscall

    jmp .fail_exit

.fail_open:
    ; syscall: write(STDERR, err_open, err_open_len)
    mov eax, SYS_WRITE
    mov edi, STDERR
    lea rsi, [err_open]
    mov edx, err_open_len
    syscall

.fail_exit:
    ; syscall: exit(1)
    mov eax, SYS_EXIT
    mov edi, EXIT_FAILURE
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
