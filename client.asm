format ELF64
use64
public main
extrn printf
extrn scanf
extrn inet_pton

section '.data' writeable
    address dw 2
            db 8, 73
    ip db 127, 0, 0, 1
       dq 0

    packet:
    card db 0
    player db 0
    dealer db 0
    result db 0

    choice db 0
    fmt db ' %c',0
    score db 'Карта +%d. Сумма %d.',10,0
    prompt db '1 - взять карту, 2 - хватит',10,0
    total db 'У сервера %d.',10,0
    win_msg db 'Вы выиграли!',10,0
    lose_msg db 'Вы проиграли.',10,0
    bust_msg db 'Перебор! Вы проиграли.',10,0
    draw_msg db 'Ничья.',10,0
    bad_ip db 'Неверный IP-адрес.',10,0
    error_msg db 'Ошибка соединения с сервером.',10,0

section '.text' executable
main:
    push r12
    cmp edi, 1
    je connect_server
    mov rsi, [rsi+8]
    mov edi, 2
    mov edx, ip
    call inet_pton
    cmp eax, 1
    je connect_server
    mov edi, bad_ip
    jmp print_error

connect_server:
    mov eax, 41
    mov edi, 2
    mov esi, 1
    xor edx, edx
    syscall
    test eax, eax
    js error
    mov r12d, eax

    mov eax, 42
    mov edi, r12d
    mov esi, address
    mov edx, 16
    syscall
    test eax, eax
    js error

receive:
    mov eax, 45
    mov edi, r12d
    mov esi, packet
    mov edx, 4
    mov r10d, 100h
    xor r8d, r8d
    xor r9d, r9d
    syscall
    cmp eax, 4
    jne error

    cmp [card], 0
    je check_result
    mov edi, score
    movzx esi, [card]
    movzx edx, [player]
    xor eax, eax
    call printf

check_result:
    cmp [result], 0
    jne finish

ask:
    mov edi, prompt
    xor eax, eax
    call printf

    mov edi, fmt
    mov esi, choice
    xor eax, eax
    call scanf
    cmp eax, 1
    jne close_game

    cmp [choice], '1'
    je send_choice
    cmp [choice], '2'
    jne ask

send_choice:
    mov eax, 44
    mov edi, r12d
    mov esi, choice
    mov edx, 1
    mov r10d, 4000h
    xor r8d, r8d
    xor r9d, r9d
    syscall
    cmp eax, 1
    jne error
    jmp receive

finish:
    mov edi, bust_msg
    cmp [player], 21
    ja show

    mov edi, total
    movzx esi, [dealer]
    xor eax, eax
    call printf

    mov edi, win_msg
    cmp [result], 1
    je show

    mov edi, lose_msg
    cmp [result], 2
    je show

    mov edi, draw_msg

show:
    xor eax, eax
    call printf

close_game:
    mov eax, 3
    mov edi, r12d
    syscall
    xor eax, eax
    pop r12
    ret

error:
    mov edi, error_msg

print_error:
    xor eax, eax
    call printf
    mov eax, 1
    pop r12
    ret
