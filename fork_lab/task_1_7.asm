format ELF64
public main
extrn usleep

A = 4
T = 1600

section '.data' writeable
    x dd -1
    y dd A
    dy dd -1

section '.text' executable
main:
    push rbx
    cmp edi, 2
    jne .done
    mov rbx, [rsi+8]
.loop:
    mov eax, 1
    movzx edi, byte [rbx]
    mov esi, x
    mov edx, 8
    syscall
    cmp eax, 8
    jne .done
    mov edi, T * 1000 / (4*A)
    call usleep
    dec dword [x]
    mov eax, [x]
    neg eax
    cmp al, [rbx+1]
    jb .vertical
    mov dword [x], -1
.vertical:
    mov eax, [dy]
    add [y], eax
    cmp dword [y], 0
    je .turn
    cmp dword [y], 2*A
    jne .loop
.turn:
    neg dword [dy]
    jmp .loop
.done:
    xor eax, eax
    pop rbx
    ret
