; queue.asm
format ELF64
public create_queue
public free_queue
public push_back
public pop_front
public fill_random
public remove_even
public count_even
public get_odd

extrn rand

; Смещения полей Queue из queue.h в байтах
HEAD = 0
TAIL = 4
COUNT = 8
CAPACITY = 12
ITEMS = 16

section '.text' executable
create_queue:
    test edi, edi
    jle .error
    push rdi
    mov esi, edi
    lea rsi, [ITEMS + rsi*4]     ; заголовок и массив int
    mov eax, 9                  ; mmap
    xor edi, edi
    mov edx, 3                  ; PROT_READ | PROT_WRITE
    mov r10d, 22h               ; MAP_PRIVATE | MAP_ANONYMOUS
    mov r8, -1
    xor r9d, r9d
    syscall
    pop rdi
    test rax, rax
    js .error
    ; В анонимном отображении head, tail и count уже равны нулю.
    mov [rax + CAPACITY], edi
    ret
.error:
    xor eax, eax
    ret

free_queue:
    mov esi, [rdi + CAPACITY]
    lea rsi, [ITEMS + rsi*4]
    mov eax, 11                 ; munmap
    syscall
    ret

; 1. Добавление в конец
push_back:
    xor eax, eax
    mov ecx, [rdi + COUNT]
    cmp ecx, [rdi + CAPACITY]
    je .done
    mov edx, [rdi + TAIL]
    mov [rdi + ITEMS + rdx*4], esi
    inc edx
    cmp edx, [rdi + CAPACITY]
    jne .save
    xor edx, edx                ; после последней ячейки идёт нулевая
.save:
    mov [rdi + TAIL], edx
    inc dword [rdi + COUNT]
    mov eax, 1
.done:
    ret

; 2. Удаление из начала. В rsi передан адрес для результата.
pop_front:
    xor eax, eax
    cmp dword [rdi + COUNT], 0
    je .done
    mov edx, [rdi + HEAD]
    mov ecx, [rdi + ITEMS + rdx*4]
    mov [rsi], ecx
    inc edx
    cmp edx, [rdi + CAPACITY]
    jne .save
    xor edx, edx
.save:
    mov [rdi + HEAD], edx
    dec dword [rdi + COUNT]
    mov eax, 1
.done:
    ret

; 3. Сначала проверяем, что поместятся все n чисел.
fill_random:
    mov eax, [rdi + CAPACITY]
    sub eax, [rdi + COUNT]
    cmp esi, eax
    ja .error
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12d, esi
.loop:
    test r12d, r12d
    jz .done
    call rand
    xor edx, edx
    mov ecx, 100
    div ecx                     ; остаток от деления от 0 до 99
    mov esi, edx
    mov rdi, rbx
    call push_back
    dec r12d
    jmp .loop
.done:
    mov eax, 1
    add rsp, 8
    pop r12
    pop rbx
    ret
.error:
    xor eax, eax
    ret

; 4. Читаем ровно столько чисел, сколько было до начала удаления.
remove_even:
    push rbx
    push r12
    sub rsp, 8                  ; место для извлечённого числа
    mov rbx, rdi
    mov r12d, [rbx + COUNT]
.loop:
    test r12d, r12d
    jz .done
    mov rdi, rbx
    mov rsi, rsp
    call pop_front
    mov esi, [rsp]
    test esi, 1
    jz .next                    ; чётное не возвращаем
    mov rdi, rbx
    call push_back              ; нечётное идёт в конец
.next:
    dec r12d
    jmp .loop
.done:
    add rsp, 8
    pop r12
    pop rbx
    ret

; 5. Подсчёт чётных без изменения очереди
count_even:
    xor eax, eax
    mov edx, [rdi + HEAD]
    mov ecx, [rdi + COUNT]
.loop:
    test ecx, ecx
    jz .done
    test dword [rdi + ITEMS + rdx*4], 1
    jnz .next
    inc eax
.next:
    inc edx
    cmp edx, [rdi + CAPACITY]
    jne .step
    xor edx, edx
.step:
    dec ecx
    jmp .loop
.done:
    ret

; 6. В rsi адрес списка нечётных, в eax его длина.
get_odd:
    xor eax, eax
    mov edx, [rdi + HEAD]
    mov ecx, [rdi + COUNT]
.loop:
    test ecx, ecx
    jz .done
    mov r8d, [rdi + ITEMS + rdx*4]
    test r8d, 1
    jz .next
    mov [rsi + rax*4], r8d
    inc eax
.next:
    inc edx
    cmp edx, [rdi + CAPACITY]
    jne .step
    xor edx, edx
.step:
    dec ecx
    jmp .loop
.done:
    ret

section '.note.GNU-stack'
