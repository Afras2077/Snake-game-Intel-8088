;Group members

;24L-2547
;Afras Shahnawaz

;24L-2542
;Salman Ali

;BDS-3A
[org 0x0100]
jmp start

ex: db 0
lastkey: db 0

lastfood: db 0
score: dw 0

foodx: dw 0
foody: dw 0

snakex: times 100 dw 0
snakey: times 100 dw 0
snakelen: dw 1
prompt:  db '[ENTER] Start Game',0
gameovermsg: db 'GAME OVER!', 0
oldkbisr: dw 0, 0

delay:
    push bp
    mov bp, sp
    push ax
    push bx
    push cx
    mov bx, [bp+4]
    outerloop:
    mov cx, 65535
    innerloop:
    loop innerloop
    dec bx
    cmp bx, 0
    jnz outerloop
    pop cx
    pop bx
    pop ax
    pop bp
    ret 2

drawfood:
    push ax
    push bx
    push cx
    push di
    push es
    mov ax, 0xA000
    mov es, ax
   
    mov bx, [foody]
    imul bx, 320
    add bx, [foodx]
    mov di, bx
    mov al, 4
    mov cx, 4
    cld
   
drawfood_loop:
    stosb
    stosb
    stosb
    stosb
    add di, 316
    loop drawfood_loop
   
    pop es
    pop di
    pop cx
    pop bx
    pop ax
    ret

drawscore:
    push ax
    push bx
    push cx
    push dx
    push di
    push es
   
    mov ax, 0xA000
    mov es, ax
   
   
    mov di, 0
    mov cx, 10
clearrows:
    push cx
    mov cx, 40
clearcols:
    mov byte [es:di], 0
    inc di
    loop clearcols
    add di, 280  
    pop cx
    loop clearrows
   
   
    mov ax, [score]
    mov bx, 10
    mov cx, 0
    mov di, 5
   
   
    cmp ax, 0
    jnz convertloop

    jmp donescore
   
convertloop:
    cmp ax, 0
    jz displaydigits
    xor dx, dx
    div bx
    push dx
    inc cx
    jmp convertloop
   
displaydigits:
    cmp cx, 0
    jz donescore
    pop dx
 
    push cx
    push di
    call drawdigit
    pop di
    add di, 6
    pop cx
    dec cx
    jmp displaydigits
   
donescore:
    pop es
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret

drawdigit:
   
    push ax
    push bx
    push cx
    push si
   
   
    mov si, dx
    imul si, 15
    add si, digits
   
    mov cx, 5
drawrow:
    push cx
    push di
    mov cx, 3
drawpixel:
    lodsb
    cmp al, 1
    jne skippixel
    mov byte [es:di], 14  
skippixel:
    inc di
    loop drawpixel
    pop di
    add di, 320  
    pop cx
    loop drawrow
   
    pop si
    pop cx
    pop bx
    pop ax
    ret

digits:
    ; 0
    db 1,1,1, 1,0,1, 1,0,1, 1,0,1, 1,1,1
    ; 1
    db 0,1,0, 1,1,0, 0,1,0, 0,1,0, 1,1,1
    ; 2
    db 1,1,1, 0,0,1, 1,1,1, 1,0,0, 1,1,1
    ; 3
    db 1,1,1, 0,0,1, 1,1,1, 0,0,1, 1,1,1
    ; 4
    db 1,0,1, 1,0,1, 1,1,1, 0,0,1, 0,0,1
    ; 5
    db 1,1,1, 1,0,0, 1,1,1, 0,0,1, 1,1,1
    ; 6
    db 1,1,1, 1,0,0, 1,1,1, 1,0,1, 1,1,1
   
    ; 7
    db 1,1,1, 0,0,1, 0,0,1, 0,0,1, 0,0,1
    ; 8
    db 1,1,1, 1,0,1, 1,1,1, 1,0,1, 1,1,1
    ; 9
    db 1,1,1, 1,0,1, 1,1,1, 0,0,1, 1,1,1

drawsnake:
    push ax
    push bx
    push cx
    push dx
    push si
    push es
    push di
    mov ax, 0xA000
    mov es, ax
    mov cx, [snakelen]
    mov si, 0
xor ax,ax
mov ax,15
drawloop:
    mov bx, si
    shl bx, 1
    mov dx, [snakey+bx]
    imul dx, 320
    add dx, [snakex+bx]
    mov di, dx
   
stosb
stosb
stosb
stosb

    add di, 316
   
    stosb
stosb
stosb
stosb
add di, 316
   
    stosb
stosb
stosb
stosb
add di, 316
   
    stosb
stosb
stosb
stosb
sub di,4
    add si, 1
    loop drawloop

    pop di
    pop es
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

cleartail:
    push ax
    push bx
    push dx
    push es
    push di
    mov ax, 0xA000
    mov es, ax

mov ax,0
    mov bx, [snakelen]
    dec bx
    shl bx, 1
    mov dx, [snakey+bx]
    imul dx, 320
    add dx, [snakex+bx]
    mov di, dx
   
    stosb
stosb
stosb
stosb
add di, 316
   
    stosb
stosb
stosb
stosb
add di, 316
   
    stosb
stosb
stosb
stosb
add di, 316
   
    stosb
stosb
stosb
stosb


    pop di
    pop es
    pop dx
    pop bx
    pop ax
    ret

generatefood:
    push ax
    push bx
    push dx
    push es
    push di
   
   
    cmp byte [lastfood], 1
    jne skipclearfood

    mov ax, 0xA000
    mov es, ax
    mov bx, [foody]
    imul bx, 320
    add bx, [foodx]
    mov di, bx
mov ax,0

    stosb
stosb
stosb
stosb
add di, 316
 
    stosb
stosb
stosb
stosb
add di, 316
   
    stosb
stosb
stosb
stosb
add di, 316
   
    stosb
stosb
stosb
stosb
skipclearfood:
 
    mov ah, 0
    int 1Ah
    mov ax, dx
    xor dx, dx
    mov bx, 79              
    div bx
    shl dx, 2              
    mov [foodx], dx
   
   
    mov ax, cx
    add ax, dx            
    xor dx, dx
    mov bx, 49          
    div bx
    shl dx, 2              
    mov [foody], dx
   
   
    cmp word [foodx], 50
    jge drawnewfood
    cmp word [foody], 20
    jge drawnewfood
   
    add word [foodx], 200
    add word [foody], 100
   
drawnewfood:
    call drawfood
    mov byte [lastfood], 1
   
    pop di
    pop es
    pop dx
    pop bx
    pop ax
    ret

kbisr:
    push ax
    xor ax,ax
    in al, 0x60
   
    cmp al,0x01
    je escapepress
   
    cmp al, 0x11
    je uppress
    cmp al, 0x48
    je uppress
   
    cmp al, 0x1F
    je downpress
    cmp al, 0x50
    je downpress
   
    cmp al, 0x1E
    je leftpress
    cmp al, 0x4B
    je leftpress
   
    cmp al, 0x20
    je rightpress
    cmp al, 0x4D
    je rightpress
   
    jmp donekey
   
escapepress:
    mov byte [ex], 1
    jmp donekey
uppress:
    cmp byte [lastkey], 2
    je donekey
    mov byte [lastkey], 1
    jmp donekey
downpress:
    cmp byte [lastkey], 1
    je donekey
    mov byte [lastkey], 2
    jmp donekey
leftpress:
    cmp byte [lastkey], 4
    je donekey
    mov byte [lastkey], 3
    jmp donekey
rightpress:
    cmp byte [lastkey], 3
    je donekey
    mov byte [lastkey], 4
donekey:
    mov al, 0x20
    out 0x20, al
    pop ax
    iret

updatesnake:
    mov cx, [snakelen]
    dec cx
    jcxz skipshift
shiftloop:
    mov bx, cx
    shl bx, 1
    mov ax, [snakex+bx-2]
    mov [snakex+bx], ax
    mov ax, [snakey+bx-2]
    mov [snakey+bx], ax
    loop shiftloop
skipshift:
    cmp byte [lastkey], 1
    je headup
    cmp byte [lastkey], 2
    je headdown
    cmp byte [lastkey], 3
    je headleft
    cmp byte [lastkey], 4
    je headright
    ret
headup:
    sub word [snakey], 4    
    ret
headdown:
    add word [snakey], 4  
    ret
headleft:
    sub word [snakex], 4    
    ret
headright:
    add word [snakex], 4  
    ret

checkselfcollision:
    push ax
    push bx
    push cx
    push si
    mov ax, [snakex]
    mov bx, [snakey]
    mov cx, [snakelen]
    dec cx
    jcxz nocollision
    mov si, 2
checkloop:
    cmp ax, [snakex+si]
    jne nextseg
    cmp bx, [snakey+si]
    jne nextseg
    mov byte [ex], 1
    jmp collisiondone
nextseg:
    add si, 2
    loop checkloop
nocollision:
collisiondone:
    pop si
    pop cx
    pop bx
    pop ax
    ret

game:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push bp
   
    mov ax, 0
    mov es, ax
    cli
   
    mov ax, [es:9*4]
    mov [oldkbisr], ax
    mov ax, [es:9*4+2]
    mov [oldkbisr+2], ax
   
    mov word [es:9*4], kbisr
    mov word [es:9*4+2], cs
    sti
   
    call generatefood
mainloop:
    call cleartail
   
    mov ax, [snakex]
    mov bx, [foodx]
    sub bx, ax
   
    cmp bx, -4
    jl snakebounds
    cmp bx, 4
    jg snakebounds
   
    mov ax, [snakey]
    mov bx, [foody]
    sub bx, ax
   
    cmp bx, -4
    jl snakebounds
    cmp bx, 4
    jg snakebounds
   
   
    inc word [snakelen]
    add word [score], 1      
    call generatefood
snakebounds:
    cmp word [snakex], 0
    jb exitgame
    cmp word [snakex], 316  
    ja exitgame
    cmp word [snakey], 0
    jb exitgame
    cmp word [snakey], 196
    ja exitgame
    call updatesnake
    call checkselfcollision
    cmp byte [ex], 1
    je exitgame
    call drawsnake
    call drawscore
    mov ax, 2
    push ax
    call delay
    cmp byte [ex], 1
    je exitgame
    jmp mainloop
exitgame:
   
    mov ax, 3
    int 10h
   
   
    mov ax, 0xB800
    mov es, ax
    mov ax, 0x0720
    mov di, 0
    mov cx, 2000
    rep stosw
   
   
    mov di, 12*160 + 64  
    mov ah, 0x0A  
    mov si, gameovermsg
printgameover:
    lodsb
    cmp al, 0
    je waitdelay
    stosw
    jmp printgameover
   
waitdelay:
   
    mov ax, 90
   
    push ax
    call delay
   
   
    mov ax, 0
    mov es, ax
    cli
    mov ax, [oldkbisr]
    mov [es:9*4], ax
    mov ax, [oldkbisr+2]
    mov [es:9*4+2], ax
    sti
   
    pop bp
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

titlescr:
    mov ah, 0x2A      
    mov al, 0xDB        

   
    mov di, 6*160 + 12 + 4
    mov cx, 5
    call drawline

   
    mov di, 7*160 + 20 - 8 + 4
    mov cx, 2
    call drawline

 
    mov di, 8*160 + 20 - 8 + 4
    mov cx, 5
    call drawline

   
    mov di, 9*160 + 26 - 8 + 4
    mov cx, 2
    call drawline

   
    mov di, 10*160 + 20 - 8 + 4
    mov cx, 5
    call drawline
   
   
   
    mov di, 6*160 + 34 - 8 + 4
    mov cx, 2
    call drawline
    mov di, 6*160 + 36 - 8 + 4
    mov cx, 2
    call drawline

   
    mov di, 7*160 + 38 - 8 + 4
    mov cx, 2
    call drawline
    mov di, 7*160 + 40 - 8 + 4
    mov cx, 2
    call drawline

   
 
    mov di, 8*160 + 44 - 8 + 4
    mov cx, 2
    call drawline


   
    mov di, 9*160 + 44 - 8 + 4
    mov cx, 2
    call drawline
    mov di, 9*160 + 44 - 8 + 4
    mov cx, 2
    call drawline

   
    mov di, 10*160 + 44 - 8 + 4
    mov cx, 2
    call drawline
    mov di, 10*160 + 44 - 8 + 4
    mov cx, 2
    call drawline


    mov di, 7*160 + 34 - 8 + 4
    mov cx, 2
    call drawline
    mov di, 10*160 + 44 - 8 + 4
    mov cx, 2
    call drawline
   
    mov di, 8*160 + 34 - 8 + 4
    mov cx, 2
    call drawline
    mov di, 10*160 + 44 - 8 + 4
    mov cx, 2
    call drawline
   
    mov di, 9*160 + 34 - 8 + 4
    mov cx, 2
    call drawline
    mov di, 10*160 + 44 - 8 + 4
    mov cx, 2
    call drawline
   
    mov di, 10*160 + 34 - 8 + 4
    mov cx, 2
    call drawline
    mov di, 10*160 + 44 - 8 + 4
    mov cx, 2
    call drawline
   
     mov di, 7*160 + 44 - 8 + 4
    mov cx, 2
    call drawline
    mov di, 10*160 + 44 - 8 + 4
    mov cx, 2
    call drawline
   
   
     
   
    mov di, 6*160 + 52 - 8 + 4
    mov cx, 6
    call drawline
    mov di, 6*160 + 36 - 8 + 4
    mov cx, 2
    call drawline

   
    mov di, 7*160 + 52 - 8 + 4
    mov cx, 2
    call drawline
   

   
 
    mov di, 8*160 + 52 - 8 + 4
    mov cx, 2
    call drawline


   
    mov di, 9*160 + 52 - 8 + 4
    mov cx, 2
    call drawline
    mov di, 9*160 + 44 - 8 + 4
    mov cx, 2
    call drawline

   
    mov di, 10*160 + 52 - 8 + 4
    mov cx, 2
    call drawline
    mov di, 10*160 + 44 - 8 + 4
    mov cx, 2
    call drawline


   
 
    mov di, 7*160 + 60 - 8 + 4
    mov cx, 2
    call drawline
   
 
    mov di, 8*160 + 60 - 8 + 4
    mov cx, 2
    call drawline


 
    mov di, 8*160 + 52 - 8 + 4
    mov cx, 6
    call drawline

   
    mov di, 9*160 + 60 - 8 + 4
    mov cx, 2
    call drawline

   
    mov di, 10*160 + 60 - 8 + 4
    mov cx, 2
    call drawline
     
 
    mov di, 6*160 + 68 - 8 + 4
    mov cx, 2
    call drawline
     mov di, 6*160 + 76 - 8 + 4
    mov cx, 2
    call drawline
 

    mov di, 7*160 + 68 - 8 + 4
    mov cx, 2
    call drawline
   
    mov di, 7*160 + 74 - 8 + 4
    mov cx, 2
    call drawline
   

    mov di, 8*160 + 68 - 8 + 4
    mov cx, 4
    call drawline

    mov di, 9*160 + 68 - 8 + 4
    mov cx, 2
    call drawline
    mov di, 9*160 + 74 - 8 + 4
    mov cx, 2
    call drawline
   

    mov di, 10*160 + 68 - 8 + 4
    mov cx, 2
    call drawline
     mov di, 10*160 + 76 - 8 + 4
    mov cx, 2
    call drawline
   

    mov di, 6*160 + 76 + 4
    mov cx, 5
    call drawline

    ; Row 2
    mov di, 7*160 + 76 + 4
    mov cx, 2
    call drawline


    mov di, 8*160 + 76 + 4
    mov cx, 5
    call drawline


    mov di, 9*160 + 76 + 4
    mov cx, 2
    call drawline

    mov di, 10*160 + 76 + 4
    mov cx, 5
    call drawline
   

    mov di, 16*160 + 76 + 4
    mov cx, 6
    call drawline

 
    mov di, 17*160 + 76 + 4
    mov cx, 2
    call drawline
    mov di, 17*160 + 84 + 4
    mov cx, 2
    call drawline


    mov di, 18*160 + 76 + 4
    mov cx, 6
    call drawline


    mov di, 19*160 + 76 + 4
    mov cx, 2
    call drawline
    mov di, 19*160 + 84 + 4
    mov cx, 2
    call drawline


    mov di, 20*160 + 76 + 4
    mov cx, 2
    call drawline
    mov di, 20*160 + 84 + 4
    mov cx, 2
    call drawline
   

    mov di, 16*160 + 68 - 8 + 4
    mov cx, 6
    call drawline
     mov di, 6*160 + 76 - 8 + 4
    mov cx, 2
    call drawline
 

    mov di, 17*160 + 68 - 8 + 4
    mov cx, 2
    call drawline
   

    mov di, 18*160 + 68 - 8 + 4
    mov cx, 2
    call drawline


    mov di, 19*160 + 68 - 8 + 4
    mov cx, 2
    call drawline
    mov di, 19*160 + 76 - 8 + 4
    mov cx, 2
    call drawline

    mov di, 20*160 + 68 - 8 + 4
    mov cx, 6
    call drawline
   

    mov di, 16*160 + 68 - 8 + 4
    mov cx, 6
    call drawline
     mov di, 6*160 + 76 - 8 + 4
    mov cx, 2
    call drawline

    mov di, 17*160 + 68 - 8 + 4
    mov cx, 2
    call drawline

    mov di, 18*160 + 68 - 8 + 4
    mov cx, 2
    call drawline

    mov di, 19*160 + 68 - 8 + 4
    mov cx, 2
    call drawline
    mov di, 19*160 + 76 - 8 + 4
    mov cx, 2
    call drawline
   

    mov di, 20*160 + 68 - 8 + 4
    mov cx, 6
    call drawline
   

    mov di, 16*160 + 100 - 8 + 4
    mov cx, 2
   call drawline
   
    mov di, 17*160 + 100 - 8 + 4
    mov cx, 10
    call drawline
     mov di, 6*160 + 76 - 8 + 4
    mov cx, 2
    call drawline
 

    mov di, 17*160 + 100 - 8 + 4
    mov cx, 2
    call drawline
   

    mov di, 18*160 + 100 - 8 + 4
    mov cx, 2
    call drawline


    mov di, 19*160 + 100 - 8 + 4
    mov cx, 2
    call drawline
    mov di, 19*160 + 100 - 8 + 4
    mov cx, 2
    call drawline
   

    mov di, 20*160 + 100 - 8 + 4
    mov cx, 2
    call drawline
   

 
    mov di, 18*160 + 108 - 8 + 4
    mov cx, 2
    call drawline


    mov di, 19*160 + 108 - 8 + 4
    mov cx, 2
    call drawline
    mov di, 19*160 + 108 - 8 + 4
    mov cx, 2
    call drawline
   

    mov di, 20*160 + 108 - 8 + 4
    mov cx, 2
    call drawline
   

    mov di, 18*160 + 116 - 8 + 4
    mov cx, 2
    call drawline


    mov di, 19*160 + 116 - 8 + 4
    mov cx, 2
    call drawline
    mov di, 19*160 + 116 - 8 + 4
    mov cx, 2
    call drawline
   

    mov di, 20*160 + 116 - 8 + 4
    mov cx, 2
    call drawline
   
 
    mov di, 16*160 + 124 - 8 + 4
    mov cx, 5
    call drawline
     mov di, 6*160 + 76 - 8 + 4
    mov cx, 2
    call drawline

    mov di, 17*160 + 124 - 8 + 4
    mov cx, 2
    call drawline
 
    mov di, 18*160 + 124 - 8 + 4
    mov cx, 5
    call drawline

    mov di, 19*160 + 124 - 8 + 4
    mov cx, 2
    call drawline
    mov di, 19*160 + 124 - 8 + 4
    mov cx, 2
    call drawline

    mov di, 20*160 + 124 - 8 + 4
    mov cx, 5
    call drawline
 
    mov di, 13*160 + 56
    mov cx, 20
    mov ah, 0x0A
    mov si, prompt
   
drawprompt:
    lodsb
    cmp al, 0
    je ahead
    stosw
    loop drawprompt

ahead:
    call waitenteresc
    ret


drawline:

loop1:
    mov [es:di], ax
    add di, 2
    loop loop1

    ret

clrscn:
    mov ax, 0x0720
    mov di, 0
    mov cx, 2000
    rep stosw
    ret

waitenteresc:
 
    mov ah, 0
    int 0x16
   
   
    cmp ah, 0x01
    je exittodos
   
   
    cmp al, 13
    jne waitenteresc
    ret

exittodos:

    mov ax, 3
    int 10h
   
   
    mov ax, 0x4c00
    int 0x21

resetgamestate:
   
    mov word [snakex], 30
    mov word [snakey], 70
    mov word [snakelen], 1
    mov word [score], 0
    mov byte [ex], 0
    mov byte [lastkey], 0
    mov byte [lastfood], 0
    ret

start:
    mov ax, cs
    mov ds, ax

gameloopmain:
   
    mov ax, 0xB800
    mov es, ax
    call clrscn
    call titlescr


   
    call resetgamestate
   
   
    mov ah, 0
    mov al, 13h
    int 10h
   
   
    call game
   
   
    jmp gameloopmain
