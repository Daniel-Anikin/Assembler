format ELF64
public main

extrn initscr
extrn endwin
extrn cbreak
extrn noecho
extrn curs_set
extrn stdscr
extrn nodelay
extrn getmaxx
extrn move
extrn refresh
extrn getch
extrn napms

A = 4
T = 1600

section '.data' writeable
    x     dd 0
    y     dd A          ; начинаем посередине
    dy    dd -1         ; -1 вверх, +1 вниз
    width dd 0

section '.text' executable
main:
    sub rsp, 8          ; выравниваем стек перед вызовами

    call initscr
    call cbreak
    call noecho
    mov edi, 1
    call curs_set

    mov rdi, [stdscr]
    mov esi, 1
    call nodelay        ; getch не ждёт нажатия
    mov rdi, [stdscr]
    call getmaxx
    mov [width], eax

.loop:
    mov edi, [y]        ; move(строка, столбец)
    mov esi, [x]
    call move
    call refresh

    call getch
    cmp eax, 'q'
    je .exit

    mov edi, T / (4*A)  ; полный цикл занимает 4*A шагов
    call napms

    inc dword [x]
    mov eax, [x]
    cmp eax, [width]
    jl .step_y
    mov dword [x], 0    ; дошли до правого края

.step_y:
    mov eax, [dy]
    add [y], eax
    cmp dword [y], 0
    je .turn
    cmp dword [y], 2*A
    jne .loop
.turn:
    neg dword [dy]
    jmp .loop

.exit:
    call endwin
    xor eax, eax
    add rsp, 8
    ret
