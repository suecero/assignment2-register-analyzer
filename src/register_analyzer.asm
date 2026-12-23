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
    push rbp
    mov rbp, rsp ;for correct debuging
    push rbx                            

    mov rax,[value_a]                  
    mov rbx,[value_b]                  
    mov rcx,[value_c]                  
    xor edx,edx                        
    mov al,[byte_data]                 
    mov dx,[word_data]                 

    mov rax,0x123456789ABCDEF0         
    mov [rax_original],rax             

    mov al,0x55                        
    mov [rax_after_al],rax             

    mov ax,0x1122                      
    mov [rax_after_ax],rax             

    mov eax,0xAABBCCDD                 
    mov [rax_after_eax],rax            

    mov rbx,[rax_original]
    mov rcx,rbx
    mov rdx,rbx
    mov bh,0x55                        
    mov cx,0x1122                      
    mov edx,0xAABBCCDD                 

    mov rax,rbx                       
    mov rcx,100                        
    mov rdx,0x1234                    

    mov rax,[numbers]                  
    mov [direct_value],rax

    lea rbx,[numbers]                  
    mov rax,[rbx]                      
    mov [indirect_value],rax

    mov rcx,2                          
    mov rax,[rbx+rcx*8]              
    mov [indexed_value],rax            

    mov rax,[rbx+8]                  
    mov [second_element],rax

    mov rcx,1
    mov rax,[rbx+rcx*8+8]          
    mov [third_element],rax

    mov rax,[rbx+rcx*8+24]         
    mov [fifth_element],rax            

    mov rax,25
    sub rax,25                        
    mov [zero_result],rax              
    pushfq
    pop qword [zero_flags]

    mov ax,3
    sub ax,5                           
    mov [borrow_result],ax             
    pushfq
    pop qword [borrow_flags]

    mov al,127
    add al,1                           
    mov [overflow_result],al           
    pushfq
    pop qword[overflow_flags]

    mov al,[bit_a]
    and al,[bit_b]                     
    mov [and_result],al                

    mov al,[bit_a]
    or al,[bit_b]                      
    mov [or_result],al                 

    mov al,[bit_a]
    xor al,[bit_b]                     
    mov [xor_result],al                

    mov al,[bit_a]
    not al                              
    mov [not_result],al                

    xor eax, eax                        
    pop rbx
    pop rbp
    ret