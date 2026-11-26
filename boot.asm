[bits 16]
[org 0x7c00]
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ah, 0x02
    mov al, 5
    mov cx, 0x0002
    xor dh, dh
    mov bx, 0x8000
    int 0x13
    jmp 0x0000:0x8000
times 510 - ($ - $$) db 0
dw 0xAA55
