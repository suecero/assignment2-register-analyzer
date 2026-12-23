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
section .bss
    rax_original    resq 1
    rax_after_al    resq 1
    rax_after_ax    resq 1
    rax_after_eax   resq 1

    direct_value    resq 1              
    indirect_value  resq 1              
    indexed_value   resq 1              
    second_element  resq 1              
    third_element   resq 1              
    fifth_element   resq 1              

    zero_result     resq 1
    zero_flags      resq 1
    borrow_result   resw 1
    borrow_flags    resq 1
    overflow_result resb 1
    overflow_flags  resq 1

    and_result      resb 1
    or_result       resb 1
    xor_result      resb 1
    not_result      resb 1

section .text
global main
main:
    ;write your code here
    xor rax, rax
    ret