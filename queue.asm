; queue.asm
format ELF64
public create_list
public free_list
public push_back
public push_front
public pop_front
public pop_back
public fill_random
public remove_even
public count_even
public get_odd

extrn rand

HEAD = 0
TAIL = 8
FREE_HEAD = 16
COUNT = 24
CAPACITY = 28
NODES = 32

PREV = 0
NEXT = 8
VALUE = 16
NODE_SIZE = 24

section '.text' executable
create_list:
    test edi, edi
    jle .error
    push rdi
    mov esi, edi
    imul rsi, NODE_SIZE
    add rsi, NODES
    mov eax, 9
    xor edi, edi
    mov edx, 3
    mov r10d, 22h
    mov r8, -1
    xor r9d, r9d
    syscall
    pop rdi
    test rax, rax
    js .error
    mov [rax + CAPACITY], edi

    ; Свободные узлы соединяем через next. У последнего next уже равен нулю.
    lea rdx, [rax + NODES]
    mov [rax + FREE_HEAD], rdx
.link:
    dec edi
    jz .done
    lea rcx, [rdx + NODE_SIZE]
    mov [rdx + NEXT], rcx
    mov rdx, rcx
    jmp .link
.done:
    ret
.error:
    xor eax, eax
    ret

free_list:
    mov esi, [rdi + CAPACITY]
    imul rsi, NODE_SIZE
    add rsi, NODES
    mov eax, 11
    syscall
    ret

; rdx — предыдущий узел, rcx — следующий, r8 — новый.
push_back:
    mov rdx, [rdi + TAIL]
    xor ecx, ecx
    jmp insert_node

push_front:
    xor edx, edx
    mov rcx, [rdi + HEAD]

insert_node:
    xor eax, eax
    mov r8, [rdi + FREE_HEAD]
    test r8, r8
    jz .done
    mov r9, [r8 + NEXT]
    mov [rdi + FREE_HEAD], r9
    mov [r8 + VALUE], esi
    mov [r8 + PREV], rdx
    mov [r8 + NEXT], rcx

    test rdx, rdx
    jz .head
    mov [rdx + NEXT], r8
    jmp .right
.head:
    mov [rdi + HEAD], r8
.right:
    test rcx, rcx
    jz .tail
    mov [rcx + PREV], r8
    jmp .added
.tail:
    mov [rdi + TAIL], r8
.added:
    inc dword [rdi + COUNT]
    mov eax, 1
.done:
    ret

pop_front:
    mov r8, [rdi + HEAD]
    jmp remove_node

pop_back:
    mov r8, [rdi + TAIL]

remove_node:
    xor eax, eax
    test r8, r8
    jz .done
    mov eax, [r8 + VALUE]
    mov [rsi], eax
    mov rdx, [r8 + PREV]
    mov rcx, [r8 + NEXT]

    test rdx, rdx
    jz .head
    mov [rdx + NEXT], rcx
    jmp .right
.head:
    mov [rdi + HEAD], rcx
.right:
    test rcx, rcx
    jz .tail
    mov [rcx + PREV], rdx
    jmp .release
.tail:
    mov [rdi + TAIL], rdx
.release:
    ; Освободившийся узел можно использовать при следующей вставке.
    mov rdx, [rdi + FREE_HEAD]
    mov [r8 + NEXT], rdx
    mov [rdi + FREE_HEAD], r8
    dec dword [rdi + COUNT]
    mov eax, 1
.done:
    ret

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
    div ecx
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

remove_even:
    push rbx
    push r12
    sub rsp, 8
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
    jz .next
    mov rdi, rbx
    call push_back
.next:
    dec r12d
    jmp .loop
.done:
    add rsp, 8
    pop r12
    pop rbx
    ret

count_even:
    xor eax, eax
    mov rdx, [rdi + HEAD]
.loop:
    test rdx, rdx
    jz .done
    test dword [rdx + VALUE], 1
    jnz .next
    inc eax
.next:
    mov rdx, [rdx + NEXT]
    jmp .loop
.done:
    ret

get_odd:
    xor eax, eax
    mov rdx, [rdi + HEAD]
.loop:
    test rdx, rdx
    jz .done
    mov ecx, [rdx + VALUE]
    test ecx, 1
    jz .next
    mov [rsi + rax*4], ecx
    inc eax
.next:
    mov rdx, [rdx + NEXT]
    jmp .loop
.done:
    ret

section '.note.GNU-stack'
