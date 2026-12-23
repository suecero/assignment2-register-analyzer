default rel

section .data
    value_a         dq 100
    value_b         dq 250
    value_c         dq 500
    byte_data       db 0x3A
    word_data       dw 0x1234
    
    numbers         dq 10, 20, 30, 40, 50
    
    bit_a           db 0x3C            
    bit_b           db 0x0F
section .text
section .text
global main
main:
    ;write your code here
    xor rax, rax
    ret