format ELF64
public main
extrn printf

section '.data' writeable
    title db 'Точность | Ряд 1 | Ряд 2',10,0
    row   db '  1e-%d   | %5d | %6d',10,0
    three dd 3
    four  dd 4
    six   dd 6
    ten   dd 10
    eps   dq 1.0
    power dd 0
    n1    dd 0
    n2    dd 0
    den   dd 0

section '.text' executable
main:
    push rbp
    finit
    mov edi, title
    xor eax, eax
    call printf

next_eps:
    inc [power]
    fld [eps]
    fidiv [ten]
    fstp [eps]

    mov [n1], 0
    fild [three]
first:
    inc [n1]
    mov eax, [n1]
    add eax, eax
    mov ecx, eax
    inc ecx
    imul eax, ecx
    inc ecx
    imul eax, ecx
    mov [den], eax

    fild [four]
    fidiv [den]
    test [n1], 1
    jnz plus_term
    fchs
plus_term:
    faddp st1, st0
    fld st0
    call check_error
    ja first
    fstp st0

    mov [n2], 0
    fldz
second:
    inc [n2]
    fld1
    fild [n2]
    fmul st0, st0
    fdivp st1, st0
    faddp st1, st0
    fld st0
    fimul [six]
    fsqrt
    call check_error
    ja second
    fstp st0

    mov edi, row
    mov esi, [power]
    mov edx, [n1]
    mov ecx, [n2]
    xor eax, eax
    call printf
    cmp [power], 6
    jl next_eps
    xor eax, eax
    pop rbp
    ret

check_error:
    fldpi
    fsubp st1, st0
    fabs
    fld [eps]
    fxch st1
    fcomip st0, st1
    fstp st0
    ret
