section .data
    byte_value db 0x2A
    word_value dw 0x1234
    dword_value dd 0x12345678
    qword_value dq 0x1122334455667788
    first_number dq 125
    second_number dq 8
    signed_number dq -37
    MULTIPLIER equ 3            ; constant, not stored in memory

section .bss
    saved_byte resq 1
    saved_word resq 1
    saved_dword resq 1
    saved_qword resq 1
    saved_first resq 1
    saved_second resq 1
    add_result resq 1
    sub_result resq 1
    mul_result resq 1
    quotient resq 1
    remainder resq 1
    signed_result resq 1
    triple_result resq 1
    check resq 1                ; 1 if saved values are the same as originals

section .text
global main

main:
    ; load values, movzx fills the upper bits with zeros
    movzx rax, byte [byte_value]
    movzx rbx, word [word_value]
    mov ecx, [dword_value]      ; writing ecx also clears upper half of rcx
    mov rdx, [qword_value]
    mov rsi, [first_number]
    mov rdi, [second_number]

    ; save registers to memory
    mov [saved_byte], rax
    mov [saved_word], rbx
    mov [saved_dword], rcx
    mov [saved_qword], rdx
    mov [saved_first], rsi
    mov [saved_second], rdi

    ; compare saved copies with the originals
    mov qword [check], 1
    movzx r8, byte [byte_value]
    cmp [saved_byte], r8
    jne bad
    movzx r8, word [word_value]
    cmp [saved_word], r8
    jne bad
    mov r8d, [dword_value]
    cmp [saved_dword], r8
    jne bad
    mov r8, [qword_value]
    cmp [saved_qword], r8
    jne bad
    mov r8, [first_number]
    cmp [saved_first], r8
    jne bad
    mov r8, [second_number]
    cmp [saved_second], r8
    jne bad
    jmp math

bad:
    mov qword [check], 0

math:
    mov rax, [first_number]
    add rax, [second_number]    ; 125 + 8
    mov [add_result], rax

    mov rax, [first_number]
    sub rax, [second_number]    ; 125 - 8
    mov [sub_result], rax

    mov rax, [first_number]
    imul rax, [second_number]   ; 125 * 8
    mov [mul_result], rax

    mov rax, [first_number]
    imul rax, rax, MULTIPLIER   ; 125 * 3, just to use the constant
    mov [triple_result], rax

    ; div uses rdx:rax as dividend, so rdx must be 0 first
    mov rax, [first_number]
    xor edx, edx
    mov rcx, [second_number]
    div rcx                     ; rax = quotient, rdx = remainder
    mov [quotient], rax
    mov [remainder], rdx

    ; signed add, -37 + 8
    mov rax, [signed_number]
    add rax, [second_number]
    mov [signed_result], rax

    xor eax, eax
    ret
