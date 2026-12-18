format ELF64
public main

extrn start_color
extrn init_pair
extrn attrset
extrn environ
extrn initscr
extrn endwin
extrn getmaxx
extrn getmaxy
extrn noecho
extrn cbreak
extrn timeout
extrn getch
extrn move
extrn addch
extrn refresh

section '.data' writeable
    snake db './lab_6',0
    wave db './task_1_7',0
    args dq snake,params,0
    color dd 2
    result dd 0
    params db 0,0,0,0
    pipefd dd 0,0
    snake_pid dd 0
    wave_x dd 0
    wave_y dd 4
    old_x dd 0
    old_y dd 0
    point dd 0,0

section '.text' executable
main:
    push rbx
    mov eax, 22
    mov edi, pipefd
    syscall
    test eax, eax
    js .error
    mov eax, [pipefd+4]
    cmp eax, 255
    ja .error
    mov [params], al

    call initscr
    mov rbx, rax
    mov rdi, rbx
    call getmaxx
    dec eax
    shr eax, 1
    cmp eax, 3
    jl .small
    cmp eax, 255
    jg .small
    mov [params+1], al
    mov rdi, rbx
    call getmaxy
    cmp eax, 9
    jl .small
    cmp eax, 255
    jg .small
    mov [params+2], al

.fork:
    mov eax, 57
    syscall
    test eax, eax
    js .failed
    jz .child
    cmp dword [snake_pid], 0
    jne .start
    mov [snake_pid], eax
    mov qword [args], wave
    jmp .fork

.child:
    mov eax, 3
    mov edi, [pipefd]
    syscall
    mov eax, 59
    mov rdi, [args]
    mov esi, args
    mov rdx, [environ]
    syscall
    mov eax, 1
    mov edi, [pipefd+4]
    mov esi, point
    mov edx, 8
    syscall
    mov eax, 60
    mov edi, 1
    syscall

.start:
    mov eax, 3
    mov edi, [pipefd+4]
    syscall
    call start_color
    mov edi, 1
    mov esi, 1
    xor edx, edx
    call init_pair
    mov edi, 2
    mov esi, 2
    xor edx, edx
    call init_pair
    call noecho
    call cbreak
    xor edi, edi
    call timeout
    xor ebx, ebx
.line:
    mov edi, ebx
    movzx esi, byte [params+1]
    call move
    mov edi, '|'
    call addch
    inc ebx
    cmp bl, [params+2]
    jb .line

.loop:
    xor eax, eax
    mov edi, [pipefd]
    mov esi, point
    mov edx, 8
    syscall
    cmp eax, 8
    jne .failed
    mov eax, [point]
    mov edx, [point+4]
    cmp eax, 0
    je .failed
    jg .snake
    neg eax
    mov [wave_x], eax
    mov [wave_y], edx
    jmp .show
.snake:
    cmp edx, 1
    jne .trail
    inc eax
    cmp al, [params+1]
    jne .trail
    mov eax, 3
    sub eax, [color]
    mov [color], eax
    mov edi, eax
    shl edi, 8
    call attrset
.trail:
    cmp dword [old_x], 0
    je .head
    mov edi, [old_y]
    mov esi, [old_x]
    call move
    mov edi, '#'
    call addch
.head:
    mov edi, [point+4]
    mov esi, [point]
    mov [old_y], edi
    mov [old_x], esi
    call move
    mov edi, '@'
    call addch
.show:
    mov edi, [wave_y]
    movzx esi, byte [params+1]
    add esi, [wave_x]
    inc esi
    call move
    call refresh
    call getch
    cmp eax, 'h'
    je .speed
    cmp eax, 'q'
    je .stop
    cmp eax, 'r'
    jne .loop
    jmp .stop
.failed:
    mov dword [result], 1
.stop:
    call endwin
    mov eax, 3
    mov edi, [pipefd]
    syscall
.wait:
    mov eax, 61
    mov rdi, -1
    xor esi, esi
    xor edx, edx
    xor r10d, r10d
    syscall
    cmp eax, -4
    je .wait
    test eax, eax
    jg .wait
    mov eax, [result]
    pop rbx
    ret
.speed:
    mov eax, 62
    mov edi, [snake_pid]
    mov esi, 10
    syscall
    jmp .loop
.small:
    call endwin
.error:
    mov eax, 1
    pop rbx
    ret
