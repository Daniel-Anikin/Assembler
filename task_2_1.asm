format ELF64
public main

extrn atoi
extrn calloc
extrn rand
extrn srand
extrn time
extrn printf
extrn exit
extrn 'wait' as wait_child

section '.data' writeable
    n   dq 0
    arr dq 0
    fmt db '%lld', 10, 0

section '.text' executable
main:
    push rbx
    cmp edi, 2
    jne .error

    mov rdi, [rsi + 8]
    call atoi
    test eax, eax
    jle .error
    mov [n], rax

    mov edi, eax
    mov esi, 4
    call calloc
    test rax, rax
    jz .error
    mov [arr], rax

    xor edi, edi
    call time
    mov edi, eax
    call srand

    xor ebx, ebx
.fill:
    call rand
    and eax, 15
    mov rdx, [arr]
    mov [rdx + rbx*4], eax
    inc rbx
    cmp rbx, [n]
    jb .fill

    mov ebx, 1
.clone:
    mov eax, 56
    mov edi, 17
    xor esi, esi
    xor edx, edx
    xor r10d, r10d
    xor r8d, r8d
    syscall
    test rax, rax
    js .error
    jz .child

    xor edi, edi
    call wait_child
    dec ebx
    jns .clone

    xor eax, eax
    pop rbx
    ret

.child:
    mov rdx, [arr]
    xor esi, esi
.sum:
    cmp rbx, [n]
    jae .print
    mov eax, [rdx + rbx*4]
    add rsi, rax
    add rbx, 2
    jmp .sum

.print:
    lea rdi, [fmt]
    xor eax, eax
    call printf
    xor edi, edi
    call exit

.error:
    mov eax, 1
    pop rbx
    ret
