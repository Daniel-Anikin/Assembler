format ELF64 executable 3
use64
entry start

segment readable writeable
    address dw 2
            db 8, 73
            dd 0
            dq 0
    one dd 1
    ready db 'Сервер запущен. Ожидание игрока...',10
    ready_len = $ - ready
    error_msg db 'Ошибка сервера.',10
    error_len = $ - error_msg

    points db 6,7,8,9,10,2,3,4,11
    taken rb 36
    random rb 1
    choice rb 1

    packet:
    card rb 1
    player rb 1
    dealer rb 1
    result rb 1

segment readable executable
start:
    mov eax, 41
    mov edi, 2
    mov esi, 1
    xor edx, edx
    syscall
    test eax, eax
    js error
    mov r12d, eax

    mov eax, 54
    mov edi, r12d
    mov esi, 1
    mov edx, 2
    mov r10d, one
    mov r8d, 4
    syscall

    mov eax, 49
    mov edi, r12d
    mov esi, address
    mov edx, 16
    syscall
    test eax, eax
    js error

    mov eax, 50
    mov edi, r12d
    mov esi, 1
    syscall
    test eax, eax
    js error

    mov eax, 1
    mov edi, 1
    mov esi, ready
    mov edx, ready_len
    syscall

new_game:
    mov eax, 43
    mov edi, r12d
    xor esi, esi
    xor edx, edx
    syscall
    test eax, eax
    js error
    mov r13d, eax

    xor eax, eax
    mov dword [packet], eax
    mov edi, taken
    mov ecx, 36
    rep stosb

take_card:
    call draw
    mov [card], al
    add [player], al
    cmp [player], 21
    ja lose
    je dealer_turn
    call send_packet
    test eax, eax
    js close_game

    xor eax, eax
    mov edi, r13d
    mov esi, choice
    mov edx, 1
    syscall
    cmp eax, 1
    jne close_game

    cmp [choice], '1'
    je take_card
    cmp [choice], '2'
    jne close_game
    mov [card], 0

dealer_turn:
    call draw
    add [dealer], al
    cmp [dealer], 17
    jb dealer_turn

    cmp [dealer], 21
    ja win
    mov al, [player]
    cmp al, [dealer]
    ja win
    jb lose

    mov [result], 3
    jmp finish

win:
    mov [result], 1
    jmp finish

lose:
    mov [result], 2

finish:
    call send_packet

close_game:
    mov eax, 3
    mov edi, r13d
    syscall
    jmp new_game

draw:
    mov eax, 318
    mov edi, random
    mov esi, 1
    xor edx, edx
    syscall

    cmp eax, 1
    jne error
    movzx eax, [random]
    cmp eax, 252
    jae draw

    xor edx, edx
    mov ecx, 36
    div ecx

    cmp byte [taken+rdx], 0
    jne draw
    mov byte [taken+rdx], 1
    shr edx, 2
    mov al, [points+rdx]
    ret

send_packet:
    mov edi, r13d
    mov esi, packet
    mov edx, 4
    mov r10d, 4000h
    xor r8d, r8d
    xor r9d, r9d

.next:
    mov eax, 44
    syscall
    test eax, eax
    jle .failed
    add rsi, rax
    sub rdx, rax
    jnz .next
    xor eax, eax
    ret

.failed:
    mov eax, -1
    ret

error:
    mov eax, 1
    mov edi, 2
    mov esi, error_msg
    mov edx, error_len
    syscall

    mov eax, 60
    mov edi, 1
    syscall
