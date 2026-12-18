format ELF64
public main

extrn malloc
extrn free
extrn rand
extrn srand
extrn time
extrn qsort

N = 629
STACK_SIZE = 4096
CLONE_VM = 100h
CLONE_SIGHAND = 800h
CLONE_THREAD = 10000h
CLONE_PARENT_SETTID = 100000h
CLONE_CHILD_CLEARTID = 200000h
THREAD_FLAGS = CLONE_VM or CLONE_SIGHAND or CLONE_THREAD or CLONE_PARENT_SETTID or CLONE_CHILD_CLEARTID

section '.data' writeable
    median_msg db 'Median:    ', 10
    mean_msg   db 'Mean:      ', 10
    quant_msg  db 'Q0.75:     ', 10
    digit_msg  db 'Digit:     ', 10
    line_size = $ - digit_msg

section '.bss' writeable align 16
    stacks rb 4 * STACK_SIZE
    arr rq 1
    tids rd 4
    digits rd 10

section '.text' executable
main:
    push rbx
    mov edi, N * 4
    call malloc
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
    xor edx, edx
    mov ecx, 1000
    div ecx
    mov rdi, [arr]
    mov [rdi + rbx*4], edx
    inc ebx
    cmp ebx, N
    jb .fill

    mov rdi, [arr]
    mov esi, N
    mov edx, 4
    mov ecx, compare
    call qsort

    xor ebx, ebx
.create:
    mov eax, 56
    mov edi, THREAD_FLAGS
    imul esi, ebx, STACK_SIZE
    add rsi, stacks + STACK_SIZE
    lea rdx, [tids + rbx*4]
    mov r10, rdx
    syscall
    test rax, rax
    js .join
    jz worker
    inc ebx
    cmp ebx, 4
    jb .create

.join:
    xor ecx, ecx
.check:
    cmp ecx, ebx
    je .done
    cmp dword [tids + rcx*4], 0
    jne .check
    inc ecx
    jmp .check

.done:
    mov rdi, [arr]
    call free
    cmp ebx, 4
    jne .error
    xor eax, eax
    pop rbx
    ret
.error:
    mov eax, 1
    pop rbx
    ret

compare:
    mov eax, [rdi]
    sub eax, [rsi]
    ret

worker:
    mov r8, [arr]
    cmp ebx, 1
    je mean
    cmp ebx, 2
    je quantile
    cmp ebx, 3
    je frequent_digit

median:
    mov eax, [r8 + 314*4]
    mov esi, median_msg
    jmp print_result

mean:
    xor eax, eax
    xor ecx, ecx
.sum:
    add eax, [r8 + rcx*4]
    inc ecx
    cmp ecx, N
    jb .sum
    add eax, N / 2
    xor edx, edx
    div ecx
    mov esi, mean_msg
    jmp print_result

quantile:
    mov eax, [r8 + 471*4]
    mov esi, quant_msg
    jmp print_result

frequent_digit:
    xor ecx, ecx
    mov edi, 10
.number:
    mov eax, [r8 + rcx*4]
.digit:
    xor edx, edx
    div edi
    inc dword [digits + rdx*4]
    test eax, eax
    jnz .digit
    inc ecx
    cmp ecx, N
    jb .number

    xor eax, eax
    mov ecx, 1
.best:
    mov edx, [digits + rcx*4]
    cmp edx, [digits + rax*4]
    jbe .next
    mov eax, ecx
.next:
    inc ecx
    cmp ecx, 10
    jb .best
    mov esi, digit_msg

print_result:
    lea rdi, [rsi + line_size - 2]
    mov ecx, 10
.convert:
    xor edx, edx
    div ecx
    add dl, '0'
    mov [rdi], dl
    dec rdi
    test eax, eax
    jnz .convert

    mov eax, 1
    mov edi, 1
    mov edx, line_size
    syscall
    mov eax, 60
    xor edi, edi
    syscall
