default rel ;rip relative addressing by default

section .data ;initialized data
    value_a         dq 100 ;64 bit num
    value_b         dq 250 ;another qword
    value_c         dq 500 ;third qword
    byte_data       db 0x3A ;1 byte
    word_data       dw 0x1234 ;2 bytes
    
    numbers         dq 10, 20, 30, 40, 50 ;5 qwords,8 bytes each
    
    bit_a           db 0x3C ;0011 1100
    bit_b           db 0x0F ;0000 1111
section .bss ;uninitialized stuff
    rax_original    resq 1 ;starting rax
    rax_after_al    resq 1 ;after touching al
    rax_after_ax    resq 1 ;after touching ax
    rax_after_eax   resq 1 ;after touching eax

    direct_value    resq 1 ;direct lookup
    indirect_value  resq 1 ;via pointer
    indexed_value   resq 1 ;rbx +rcx*8
    second_element  resq 1 ;numbers[1]
    third_element   resq 1 ;numbers[2]
    fifth_element   resq 1 ;numbers[4]

    zero_result     resq 1 ;sub result
    zero_flags      resq 1 ;rflags after zero
    borrow_result   resw 1 ;16 bit sub result
    borrow_flags    resq 1 ;rflags after borrow
    overflow_result resb 1 ;8 bit add result
    overflow_flags  resq 1 ;rflags after overflow

    and_result      resb 1;AND output
    or_result       resb 1; OR output
    xor_result      resb 1;XOR output
    not_result      resb 1;NOT output

section .text ;code goes here
global main ;linker entry point
main:
    mov rbp, rsp; for correct debugging ;start of main
    push rbp ; save old rbp
    mov rbp, rsp ;for correct debuging
    push rbx ; callee-saved, gotta restore it later

    mov rax,[value_a] ;rax=100
    mov rbx,[value_b] ;rbx=250
    mov rcx,[value_c] ;rcx= 500
    xor edx,edx ; cleqrs all of rdx
    mov al,[byte_data] ; low byte = 0x3A
    mov dx,[word_data] ; low 16 bits = 0x1234

    mov rax,0x123456789ABCDEF0 ; test pattern across all 64 bits
    mov [rax_original],rax ; keep baseline copy

    mov al,0x55 ;low byte only,rax= 0x123456789ABCDE55
    mov [rax_after_al],rax ; dumo rax

    mov ax,0x1122 ; low word only, rax =0x123456789ABC1122
    mov [rax_after_ax],rax ; dump again

    mov eax,0xAABBCCDD ; 32 bit write zeroes upper half,so 0x00000000AABBCCDD
    mov [rax_after_eax],rax ;store it

    mov rbx,[rax_original] ;grab original 64-bit val
    mov rcx,rbx ;copy to rcx
    mov rdx,rbx ;and rdx
    mov bh,0x55 ;2nd byte only 
    mov cx,0x1122 ; low 16 bits
    mov edx,0xAABBCCDD ; wipes top 32 bits

    mov rax,rbx ;reg to reg copy
    mov rcx,100 ; decimal immediate
    mov rdx,0x1234 ;hex immediate

    mov rax,[numbers] ;direct access,numbers[0]
    mov [direct_value],rax ; save

    lea rbx,[numbers] ; array base addr
    mov rax,[rbx] ;indirect, gets 10
    mov [indirect_value],rax ; save

    mov rcx,2 ; idx 2
    mov rax,[rbx+rcx*8] ; numbers[2=30
    mov [indexed_value],rax ;save

    mov rax,[rbx+8] ; offset 8, so 20
    mov [second_element],rax;save

    mov rcx,1 ; idx 1
    mov rax,[rbx+rcx*8+8] ; rbx+8+8=offset 16
    mov [third_element],rax ; save

    mov rax,[rbx+rcx*8+24] ; rbx+8+24 = offset 32
    mov [fifth_element],rax ; save

    mov rax,25 ; load 25
    sub rax,25 ; 25-25=0, ZF=1
    mov [zero_result],rax ; store 0
    pushfq ; flags onto stack
    pop qword [zero_flags] ; pop flags to mem

    mov ax,3 ; load 3
    sub ax,5 ; 3-5 = -2,borrow so CF=1, SF=1
    mov [borrow_result],ax ;store -2
    pushfq ; flags onto stack
    pop qword [borrow_flags] ;grab em

    mov al,127 ; max signed 8-bit
    add al,1 ; wraps to -128, OF=1, SF=1
    mov [overflow_result],al ;store byte
    pushfq ; flags onto stack
    pop qword[overflow_flags] ;stash flags

    mov al,[bit_a] ; 0x3C
    and al,[bit_b] ;0x3C&0x0F = 0x0C
    mov [and_result],al ; store

    mov al,[bit_a] ; reload 0x3C
    or al,[bit_b] ; 0x3C |0x0F = 0x3F
    mov [or_result],al ;store

    mov al,[bit_a] ; reload 0x3C
    xor al,[bit_b] ; 0x3C^0x0F = 0x33
    mov [xor_result],al ;store

    mov al,[bit_a] ; reload 0x3C
    not al ; fkip all bits
    mov [not_result],al ; store

    xor eax, eax ; return 0
    pop rbx ; put rbx back
    pop rbp ; put rbp back
    ret ; exit main