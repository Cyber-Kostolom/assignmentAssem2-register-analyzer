; Assignment 2: Registers, Addressing Modes, Processor Flags, and Bitwise Operations

section .data
    ; Part 1: Register Operations
    value_a     dq 100
    value_b     dq 250
    value_c     dq 500
    byte_data   db 0x3A
    word_data   dw 0x1234

    ; Part 2: Memory Addressing array (5 x 64-bit integers, 8 bytes each)
    numbers     dq 10, 20, 30, 40, 50

    ; Part 4: Bitwise operands
    bit_a       db 0x3C
    bit_b       db 0x0F

section .bss
    ; Part 2: Stored results from memory addressing
    ind_first   resq 1      ; [RBX] -> 10
    bi_third    resq 1      ; [RBX + RCX*8], rcx=2 -> 30
    disp_second resq 1      ; numbers[1] -> 20
    disp_third  resq 1      ; numbers[2] -> 30
    disp_fifth  resq 1      ; numbers[4] -> 50

    ; Part 4: Stored bitwise results (1 byte each)
    and_result  resb 1      ; 0x0C
    or_result   resb 1      ; 0x3F
    xor_result  resb 1      ; 0x33
    not_result  resb 1      ; 0xC3

section .text
    global main

main:
    mov rbp, rsp            ; for SASM debugging

    ; =========================================================
    ; 1) REGISTER OPERATIONS AND ORGANIZATION
    ; =========================================================
    ; Part A, Task 1: Register Assignment
    mov rax, [value_a]      ; RAX = 100 (0x64)
    mov rbx, [value_b]      ; RBX = 250 (0xFA)
    mov rcx, [value_c]      ; RCX = 500 (0x1F4)
    mov al,  [byte_data]    ; AL  = 0x3A (lower byte of RAX modified)
    mov dx,  [word_data]    ; DX  = 0x1234

    ; Part A, Task 2: Register Relationships experiment
    mov rax, 0x123456789ABCDEF0 ; <-- breakpoint 1: inspect RAX, EAX, AX, AH, AL
    mov al,  0x55               ; <-- breakpoint 2: AL changed, upper bytes unchanged
    mov ax,  0x1122             ; <-- breakpoint 3: AX changed, upper 48 bits unchanged
    mov eax, 0xAABBCCDD         ; <-- breakpoint 4: upper 32 bits of RAX cleared to 0!

    ; =========================================================
    ; 2) ADDRESSING MODES
    ; =========================================================
    ; Part A: Register and Immediate Addressing
    mov rax, rbx            ; register addressing (RAX <- RBX = 250)
    mov rcx, 100            ; immediate addressing (RCX <- 100)
    mov rdx, 0x1234         ; immediate addressing (RDX <- 0x1234)

    ; Part B, Task 1: Direct Memory Addressing
    mov rax, [numbers]      ; RAX = 10 (first element)

    ; Part B, Task 2: Register Indirect Addressing
    lea rbx, [numbers]      ; RBX = address of numbers[0]
    mov rax, [rbx]          ; RAX = 10
    mov [ind_first], rax    ; store 10 in ind_first

    ; Part B, Task 3: Based-Indexed Addressing
    lea rbx, [numbers]      ; base = address of numbers
    mov rcx, 2              ; index = 2
    mov rax, [rbx + rcx*8]  ; RAX = numbers[2] = 30
    mov [bi_third], rax     ; store 30 in bi_third

    ; Part B, Task 4: Displacement and Indexed Addressing
    mov rax, [rbx + 1*8]        ; numbers[1] = 20 (displacement = 8)
    mov [disp_second], rax

    mov rcx, 2
    mov rax, [rbx + rcx*8 + 0]  ; numbers[2] = 30 (base + index*scale + disp)
    mov [disp_third], rax

    mov rax, [rbx + 4*8]        ; numbers[4] = 50 (displacement = 32)
    mov [disp_fifth], rax

    ; =========================================================
    ; 3) PROCESSOR FLAGS
    ; =========================================================
    ; Part A: Zero Flag (ZF)
    mov rax, 25
    sub rax, 25             ; <-- breakpoint ZF: RAX=0, ZF=1, CF=0, SF=0, OF=0

    ; Part B & C: Carry Flag (CF) and Sign Flag (SF)
    mov ax, 3
    sub ax, 5               ; <-- breakpoint CF/SF: AX=0xFFFE, ZF=0, CF=1, SF=1, OF=0

    ; Part D: Overflow Flag (OF)
    mov al, 127
    add al, 1               ; <-- breakpoint OF: AL=0x80, ZF=0, CF=0, SF=1, OF=1

    ; =========================================================
    ; 4) BITWISE OPERATIONS
    ; =========================================================
    ; Part A: AND
    mov al, [bit_a]         ; 0x3C = 0011_1100b
    and al, [bit_b]         ; 0x0F = 0000_1111b -> AL = 0x0C (0000_1100b)
    mov [and_result], al    ; <-- breakpoint AND

    ; Part B: OR
    mov al, [bit_a]
    or  al, [bit_b]         ; AL = 0x3F (0011_1111b)
    mov [or_result], al     ; <-- breakpoint OR

    ; Part C: XOR
    mov al, [bit_a]
    xor al, [bit_b]         ; AL = 0x33 (0011_0011b)
    mov [xor_result], al    ; <-- breakpoint XOR

    ; Part D: NOT
    mov al, [bit_a]
    not al                  ; AL = 0xC3 (1100_0011b), flags unchanged!
    mov [not_result], al    ; <-- breakpoint NOT

    xor rax, rax
    ret
