; Assignment 2: Registers, Addressing Modes, Processor Flags, and Bitwise Operations

section .data
    value_a     dq 100
    value_b     dq 250
    value_c     dq 500
    byte_data   db 0x3A
    word_data   dw 0x1234

    numbers     dq 10, 20, 30, 40, 50

    bit_a       db 0x3C
    bit_b       db 0x0F

section .bss
    ind_first   resq 1
    bi_third    resq 1
    disp_second resq 1
    disp_third  resq 1
    disp_fifth  resq 1

    and_result  resb 1
    or_result   resb 1
    xor_result  resb 1
    not_result  resb 1

section .text
    global main

main:
    mov rbp, rsp

    mov rax, [value_a]
    mov rbx, [value_b]
    mov rcx, [value_c]
    mov al,  [byte_data]
    mov dx,  [word_data]

    mov rax, 0x123456789ABCDEF0
    mov al,  0x55
    mov ax,  0x1122
    mov eax, 0xAABBCCDD

    mov rax, rbx
    mov rcx, 100
    mov rdx, 0x1234

    mov rax, [numbers]

    lea rbx, [numbers]
    mov rax, [rbx]
    mov [ind_first], rax

    lea rbx, [numbers]
    mov rcx, 2
    mov rax, [rbx + rcx*8]
    mov [bi_third], rax

    mov rax, [rbx + 1*8]
    mov [disp_second], rax

    mov rcx, 2
    mov rax, [rbx + rcx*8 + 0]
    mov [disp_third], rax

    mov rax, [rbx + 4*8]
    mov [disp_fifth], rax

    mov rax, 25
    sub rax, 25

    mov ax, 3
    sub ax, 5

    mov al, 127
    add al, 1

    mov al, [bit_a]
    and al, [bit_b]
    mov [and_result], al

    mov al, [bit_a]
    or  al, [bit_b]
    mov [or_result], al

    mov al, [bit_a]
    xor al, [bit_b]
    mov [xor_result], al

    mov al, [bit_a]
    not al
    mov [not_result], al

    xor rax, rax
    ret
