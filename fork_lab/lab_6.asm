format ELF64
public main
extrn usleep
extrn sigaction

section '.data' writeable
    x dd 1
    y dd 1
    step_x dd -1
    delay_time dd 90000
    action dq change_speed
           dq 18 dup (0)

section '.text' executable
main:
    push rbx
    cmp edi, 2
    jne .done
    mov rbx, [rsi+8]
    mov edi, 10
    mov esi, action
    xor edx, edx
    call sigaction
.start:
    movzx eax, byte [rbx+1]
    dec eax
    mov [x], eax
    mov dword [y], 1
    mov dword [step_x], -1
.loop:
    mov eax, 1
    movzx edi, byte [rbx]
    mov esi, x
    mov edx, 8
    syscall
    cmp eax, 8
    jne .done
    mov edi, [delay_time]
    call usleep
    mov eax, [x]
    add eax, [step_x]
    test eax, eax
    jz .turn
    cmp al, [rbx+1]
    je .turn
    mov [x], eax
    jmp .loop
.turn:
    neg dword [step_x]
    inc dword [y]
    mov eax, [y]
    inc eax
    cmp al, [rbx+2]
    jb .loop
    jmp .start
.done:
    xor eax, eax
    pop rbx
    ret

change_speed:
    mov eax, 110000
    sub eax, [delay_time]
    mov [delay_time], eax
    ret
