format ELF64
public main

extrn scanf
extrn signal
extrn perror
extrn environ

section '.data' writeable
    fmt      db '%255s', 0
    filename rb 256
    args     dq filename, 0

section '.text' executable
main:
    sub rsp, 8
    mov edi, 17
    mov esi, 1
    call signal

.read:
    mov edi, fmt
    mov esi, filename
    xor eax, eax
    call scanf
    cmp eax, 1
    jne .done

    mov eax, 57
    syscall
    test rax, rax
    js .error
    jnz .read

    mov edi, 17
    xor esi, esi
    call signal

    mov eax, 59
    mov edi, filename
    mov esi, args
    mov rdx, [environ]
    syscall

    mov edi, filename
    call perror
    mov eax, 60
    mov edi, 1
    syscall

.error:
    mov eax, 1
    add rsp, 8
    ret

.done:
    xor eax, eax
    add rsp, 8
    ret
