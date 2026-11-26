[bits 16]
[org 0x8000]

start:
    ; Инициализация PS/2 мыши
    mov ax, 0xC205
    mov bh, 3
    int 0x15
    mov ax, 0xC201
    int 0x15
    mov ax, 0xC207
    push cs
    pop es
    mov bx, mouse_cb
    int 0x15
    mov ax, 0xC200
    mov bh, 1
    int 0x15

bios:
    mov ax, 0x0003
    int 0x10
    mov si, msg_bios
    call print
    call beep
    mov cx, 18
    call wait_t

desktop:
    mov ax, 0x0013
    int 0x10

.frame_loop:
    ; Рисуем весь кадр в буфер 0x9000 (без мерцания и пропадания курсора!)
    mov ax, 0x9000
    mov es, ax

    ; 1. Обои
    xor di, di
    mov cx, 64000
    mov al, [theme]
    rep stosb

    ; 2. Верхняя панель и Док (сдвинуты в центр под экран Realme C63)
    mov bx, 35
    xor si, si
    mov cx, 250
    mov dx, 14
    xor al, al
    call rect

    mov bx, 45
    mov si, 155
    mov cx, 230
    mov dx, 32
    mov al, 8
    call rect

    ; 3. Три иконки в центре экрана:
    ; Иконка 1 (X: 55..100) - Рингтон (Розовая)
    mov bx, 55
    mov si, 60
    mov cx, 45
    mov dx, 45
    mov al, 13
    call rect

    ; Иконка 2 (X: 137..182) - Обои (Желтая)
    mov bx, 137
    mov al, 14
    call rect

    ; Иконка 3 (X: 220..265) - Graffiti BIOS (Зеленая)
    mov bx, 220
    mov al, 10
    call rect

    ; 4. Рисуем яркий белый курсор с черной рамкой поверх всего!
    mov bx, [mx]
    mov si, [my]
    mov cx, 8
    mov dx, 8
    xor al, al
    call rect
    inc bx
    inc si
    mov cx, 6
    mov dx, 6
    mov al, 15
    call rect

    ; 5. Мгновенно копируем готовый кадр из буфера 0x9000 на экран 0xA000!
    push ds
    mov ax, 0x9000
    mov ds, ax
    mov ax, 0xA000
    mov es, ax
    xor si, si
    xor di, di
    mov cx, 32000
    rep movsw
    pop ds

    ; Текст статуса поверх экрана
    mov ah, 0x02
    xor bh, bh
    mov dx, 0x0006
    int 0x10
    mov si, msg_top
    call print

    ; Проверка клика мышью / пальцем
    test byte [mbtn], 1
    jnz .on_click

    ; Проверка клавиатуры (1, 2, 3)
    mov ah, 0x01
    int 0x16
    jz .frame_loop
    xor ah, ah
    int 0x16
    cmp al, '1'
    je .act_ring
    cmp al, '2'
    je .act_wall
    cmp al, '3'
    je bios_setup
    jmp .frame_loop

.on_click:
    ; Ждем отпускания кнопки, но продолжаем рисовать курсор!
.wait_up:
    test byte [mbtn], 1
    jnz .wait_up

    mov ax, [my]
    cmp ax, 60
    jl .frame_loop
    cmp ax, 105
    jg .frame_loop

    mov ax, [mx]
    cmp ax, 55
    jl .frame_loop
    cmp ax, 100
    jle .act_ring

    cmp ax, 137
    jl .frame_loop
    cmp ax, 182
    jle .act_wall

    cmp ax, 220
    jl .frame_loop
    cmp ax, 265
    jle bios_setup
    jmp .frame_loop

.act_ring:
    call beep
    jmp .frame_loop

.act_wall:
    add byte [theme], 3
    jmp .frame_loop

bios_setup:
    mov ax, 0x0003
    int 0x10
    mov ax, 0x0600
    mov bh, 0x1F
    xor cx, cx
    mov dx, 0x184F
    int 0x10
    mov si, msg_setup
    call print
.wait_b:
    test byte [mbtn], 1
    jnz .exit_b
    mov ah, 0x01
    int 0x16
    jz .wait_b
    xor ah, ah
    int 0x16
.exit_b:
    mov byte [mbtn], 0
    jmp desktop

mouse_cb:
    push bp
    mov bp, sp
    push ds
    push ax
    xor ax, ax
    mov ds, ax

    mov al, [bp+12]
    mov [mbtn], al

    mov al, [bp+10]
    cbw
    add [mx], ax
    cmp word [mx], 40
    jge .x_max
    mov word [mx], 40
.x_max:
    cmp word [mx], 270
    jle .y_move
    mov word [mx], 270

.y_move:
    mov al, [bp+8]
    cbw
    sub [my], ax
    cmp word [my], 5
    jge .y_max
    mov word [my], 5
.y_max:
    cmp word [my], 185
    jle .m_done
    mov word [my], 185
.m_done:
    pop ax
    pop ds
    pop bp
    retf

rect:
    pusha
    mov bp, si
    add bp, dx
.ry:
    mov ax, si
    imul ax, 320
    add ax, bx
    mov di, ax
    push cx
    rep stosb
    pop cx
    inc si
    cmp si, bp
    jl .ry
    popa
    ret

beep:
    pusha
    mov al, 0xB6
    out 0x43, al
    mov ax, 1193
    out 0x42, al
    mov al, ah
    out 0x42, al
    in al, 0x61
    or al, 3
    out 0x61, al
    mov cx, 3
    call wait_t
    in al, 0x61
    and al, 0xFC
    out 0x61, al
    popa
    ret

wait_t:
    pusha
    xor ah, ah
    int 0x1A
    mov bx, dx
.w:
    xor ah, ah
    int 0x1A
    sub dx, bx
    cmp dx, cx
    jl .w
    popa
    ret

print:
    lodsb
    or al, al
    jz .d
    mov ah, 0x0E
    int 0x10
    jmp print
.d: ret

theme db 1
mx dw 160
my dw 82
mbtn db 0
msg_bios db "   GRAFFITI BIOS v1.0", 13, 10, "   RAM: 640K OK", 13, 10, "   Booting Graffiti OS...", 0
msg_top db "Graffiti OS  1-Snd 2-Wall 3-BIOS", 0
msg_setup db "   === GRAFFITI BIOS SETUP ===", 13, 10, 13, 10, "   Device: Realme C63 Virtual", 13, 10, "   OS: Graffiti OS v1.1", 13, 10, 13, 10, "   Tap screen or press key to exit...", 0
times 2560 - ($ - $$) db 0
