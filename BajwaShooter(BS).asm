[org 0x0100] 
jmp start 

; ---------------------------------------------------- declarations ----------------------------------------------------

; background stars & hud tags (from project.asm) 
starX: db  5, 14, 23, 34, 46, 57 
       db 68, 76,  9, 29, 41, 63 
       db 17, 37, 51, 73,  3, 20 
       db 44, 60, 78, 12, 32, 54 
normalstarlen: equ $ - starX 

starY: db  4,  5,  3,  7,  4,  6 
       db  8,  5, 11, 10, 13, 12 
       db 15,  9, 16, 14, 17, 12 
       db 18, 10, 16,  7, 14,  9 

blinkX: db  8, 27, 48, 70, 16 
        db 39, 61,  4, 52, 74 
blinkstarlen: equ $ - blinkX 

blinkY: db  6,  4,  8, 11, 13 
        db 16,  4,  9, 17, 14 
blinkoffset: dw 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 
blinkstate: db 0 ; state of blinking stars 1 for bright and 0 for dim 

colorX: db 19, 43, 65, 31, 56, 11 
colorstarlen: equ $ - colorX 
colorY: db  6,  3,  9, 16, 13, 18 
colorAttr: db 0Bh, 09h, 0Eh 
           db 0Dh, 0Ch, 0Bh 

scoretag: db 'Score:' 
scoretaglen: equ $ - scoretag 
lifetag: db 'lives:' 
lifetaglen: equ $ - lifetag 
gamename: db 'Bajwa Shooter' 
gamenamelen: equ $ - gamename 
nameInd: dw 224 ; row 1 centered offset 
timertag: db 'Time: ' 
timertaglen: equ $ - timertag 

; player 
playerrightX: dw 3438 ; starting player offsets 
playerleftX: dw 3430 
playerY: dw 3274 
oldisr: dd 0 ; original int 9 vector 
oldtimer: dd 0 ; original int 8 vector 

; player blink , hearts & score 
playerblinkcount: dw 0 ; number of hide/show toggles left (6 = 3 full blinks) 
playerblinktick: dw 0 ; timer tick counter for ship blink speed 
playerblinkstate: dw 0 ; 0 means visible , 1 means hidden 
playerlives: dw 3 ; starting player hearts (3) 
livesoffset: dw 304 ; video offset right after 'lives:' (row 1 col 72) 
score: dw 0 ; current player score (10 bottom row , 20 top row) 

; bullet 
bullettick: dw 0 
bulletoffset: dw 0 
isbulletactive: dw 0 ; tweak: only 1 player bullet on screen at a time 

; bomb 
bombchar: db 0x2A ; * 
bombattr: db 0x0C ; bright red 
bomboffset: dw 0 
isbombactive: dw 0 
bombtick: dw 0 
bombtimertick: dw 0 ; counts up to 54 ticks (~3 seconds) 
bombcollisionflag: dw 0 ; 0 means no collision , 1 means collision 

; enemies 
enemyTopSprite: db '\<o>/' ; enemy top design 
enemylen: equ $ - enemyTopSprite ; constant for enemy length [5] 
enemyBottomSprite: db '\=V=/' ; enemy bottom design 
enemyTopOffsets: dw 820, 840, 860, 880, 900, 920 ; top row locations 
enemynum: equ ( $ - enemyTopOffsets ) / 2 ; constant for enemy count [6] 
enemycounttop: dw enemynum 
enemyBottomOffsets: dw 1300, 1320, 1340, 1360, 1380, 1400 ; bottom row locations 
enemyTopAttr: db 0x0C, 0x0C, 0x0E, 0x0C, 0x0C 
enemyBottomAttr: db 0x0C, 0x0E, 0x0C, 0x0E, 0x0C 
enemytick: dw 0 
firstloweralive: dw 0 
firstupperalive: dw 0 
firstupperalivecol: dw 0 
lastuppoffset: dw 0 
lastlowoffset: dw 0 
lastuppoffsetcol: dw 0 
upperenemystatus: dw 1 
lowerenemystatus: dw 1 
random_seed: dw 0ACE1h 

; movement , timer & game state flags 
directionofmov: dw 1 ; 1 means right , 0 means left 
blinktick: dw 0 ; counts up to 36 ticks (~2 seconds) for blinking stars 
starredrawtick: dw 0 ; counts up to 91 ticks (~5 seconds) to redraw erased stars 
gametimetick: dw 0 ; counts up to 18 ticks (~1 second) for bottom gold timer 
gameseconds: dw 0 ; elapsed gameplay seconds (0 to 59) 
gameminutes: dw 0 ; elapsed gameplay minutes (0 to 99) 
gameRunning: db 1 
hasesccome: dw 0 ; 1 means esc pressed in int 9 hook 
gamePaused: dw 0 ; 1 means paused (exit screen open) 
shouldexit: dw 0 ; 1 means user pressed Y on exit screen 
gameover: dw 0 ; 1 means game ended 
gamewon: dw 0 ; 1 means all enemies destroyed , 0 means lost 

; intro screen strings 
intro_title: db '=== BAJWA SHOOTER ===' 
intro_title_len: equ $ - intro_title 
intro_sub: db 'SPACE SHOOTER - COAL PROJECT' 
intro_sub_len: equ $ - intro_sub 
intro_memhdr: db 'Group Members:' 
intro_memhdr_len: equ $ - intro_memhdr 
intro_mem1: db '1. Yousaf Azam                 Roll No: 25L-2031' 
intro_mem1_len: equ $ - intro_mem1 
intro_mem2: db '2. Muhammad Usman Farid Babar  Roll No: 25L-2028' 
intro_mem2_len: equ $ - intro_mem2 
intro_sem: db 'Semester: Fall 2026' 
intro_sem_len: equ $ - intro_sem 
intro_ctrl: db 'Controls: Left/Right Move | Space Fire | ESC Exit' 
intro_ctrl_len: equ $ - intro_ctrl 
intro_score: db 'Scoring: Top Row = 20 pts | Bottom Row = 10 pts' 
intro_score_len: equ $ - intro_score 
intro_prompt: db 'Press any key to start...' 
intro_prompt_len: equ $ - intro_prompt 

; exit screen strings 
exit_msg: db 'Are you sure you want to exit the game?' 
exit_msg_len: equ $ - exit_msg 
exit_opt: db 'Press Y to Exit   |   Press N to Resume' 
exit_opt_len: equ $ - exit_opt 

; end screen strings 
end_win: db 'YOU WIN! ALL ENEMIES DESTROYED' 
end_win_len: equ $ - end_win 
end_lose: db 'GAME OVER' 
end_lose_len: equ $ - end_lose 
end_exit: db 'GAME EXITED' 
end_exit_len: equ $ - end_exit 
end_score_msg: db 'Final Score: ' 
end_score_len: equ $ - end_score_msg 
end_thanks: db 'Thanks for playing Bajwa Shooter!' 
end_thanks_len: equ $ - end_thanks 
end_prompt: db 'Press any key to exit to DOS...' 
end_prompt_len: equ $ - end_prompt 

; backup buffer for pause/resume (2000 words = 4000 bytes) 
screenbuf: times 2000 dw 0 


; ---------------------------------------------------- background theme & hud ----------------------------------------------------

clrscreen:
; clears the entire 80x25 text screen by writing space char (0x0720) to video memory
; concept is pointing es:di to 0xb800:0 and using rep stosw 2000 times
push ax 
push cx 
push di 
push es 
pushf 

mov ax , 0xb800 
mov es , ax ; opening vedio mem in es 
mov ax , 0x0720 ; space ascii and normal attr 
mov cx , 2000 ; 2000 chars on the entire screen 
mov di , 0 

cld ; set flag direction 
rep stosw ; repeatedly put space across screen 

popf 
pop es 
pop di 
pop cx 
pop ax 
ret 


drawStarsnormal:
; draws 24 normal grey background stars at the coordinates given in starX and starY
; formula used is offset = (80 * y + x) * 2 , then we write dark grey '.' (0x082E)
; +4 has starY array , +6 has starX array
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov bx , [bp + 4] ; starY array 
mov si , [bp + 6] ; starX array 
mov cx , normalstarlen ; 24 normal stars 
mov ax , 0xb800 
mov es , ax 

drawing_normal_star:
mov ax , 80 
mul byte [bx] ; 80 * y 
xor dx , dx 
mov dl , [si] ; load 1 byte x cord into dl 
add ax , dx ; adding x cord 
shl ax , 1 ; multiply by 2 for exact video offset 
mov di , ax 
mov ax , 0x082E ; dark grey attr and ascii . 
mov [es:di] , ax 
add si , 1 ; next star x cord 
add bx , 1 ; next star y cord 
loop drawing_normal_star 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 4 ; for starX and starY 


drawStarsblink:
; draws 10 blinking background stars and saves every calculated offset into blinkoffset array
; saving offsets lets updateBlinkstars toggle their brightness later without recalculating x and y
; +4 has blinkY array , +6 has blinkX array
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov bx , [bp + 4] ; blinkY array 
mov si , [bp + 6] ; blinkX array 
mov cx , blinkstarlen ; 10 blinking stars 
mov ax , 0xb800 
mov es , ax 
mov di , 0 

drawing_blink_star:
mov ax , 80 
mul byte [bx] ; 80 * y 
xor dx , dx 
mov dl , [si] ; load 1 byte x cord 
add ax , dx ; adding x cord 
shl ax , 1 ; byte offset 
mov [blinkoffset + di] , ax ; storing calc offset for later blinking 
push di 
mov di , ax 
mov ax , 0x082E ; dark grey . 
mov [es:di] , ax 
pop di 
add di , 2 ; next offset slot 
add si , 1 ; next x cord 
add bx , 1 ; next y cord 
loop drawing_blink_star 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 4 ; for blinkX and blinkY 


drawStarscolor:
; draws 6 colored background stars using separate x , y and color attribute arrays
; calculates each star offset with (80 * y + x) * 2 and pairs '.' with its attr byte from colorAttr
; +4 has colorY array , +6 has colorX array , +8 has colorAttr array
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov bx , [bp + 4] ; colorY array 
mov si , [bp + 6] ; colorX array 
mov di , [bp + 8] ; attr array 
mov cx , colorstarlen ; 6 colored stars 
mov ax , 0xb800 
mov es , ax 

drawing_color_star:
mov ax , 80 
mul byte [bx] ; 80 * y 
xor dx , dx 
mov dl , [si] ; x cord 
add ax , dx 
shl ax , 1 
mov dx , ax 
mov ah , [di] ; attr byte 
mov al , 0x2E ; . 
push di 
mov di , dx 
mov [es:di] , ax 
pop di 
add di , 1 ; next attr 
add si , 1 ; next x cord 
add bx , 1 ; next y cord 
loop drawing_color_star 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 6 ; for colorAttr , colorX and colorY 


updateBlinkstars:
; toggles all 10 blinking stars between bright white (0F) and dark grey (08) using blinkstate flag
; only updates a cell if it has '.' or blank space so enemies , bullets , or bombs are never overwritten
; +4 has blinkoffset array
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov si , [bp + 4] ; point si to blinkoffset array 
mov ax , 0xb800 
mov es , ax 
mov cx , blinkstarlen ; 10 blinking stars 

cmp byte [blinkstate] , 1 ; 1 means alrdy bright , 0 means dim 
je blink_off 

blink_on:
mov di , [si] 
cmp byte [es:di] , 0x2E ; check if star '.' is still at this loc 
je draw_star_on 
cmp byte [es:di] , 0x20 ; if empty space (enemy passed over) restore the star 
jne skip_blink_on 
draw_star_on:
mov word [es:di] , 0x0F2E ; bright white attr (0F) and '.' char 
skip_blink_on:
add si , 2 ; next star offset 
loop blink_on 
mov byte [blinkstate] , 1 ; mark stars bright 
jmp blink_done 

blink_off:
mov di , [si] 
cmp byte [es:di] , 0x2E ; check if star '.' is still at this loc 
je draw_star_off 
cmp byte [es:di] , 0x20 ; if empty space restore dim star 
jne skip_blink_off 
draw_star_off:
mov word [es:di] , 0x082E ; dark grey attr (08) and '.' char 
skip_blink_off:
add si , 2 ; next star offset 
loop blink_off 
mov byte [blinkstate] , 0 ; mark stars dim 

blink_done:
popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 2 ; for blinkoffset array 


redraw_all_stars:
; restores any normal , blinking , or colored stars erased when enemies , bullets , or bombs move over them
; called every ~5 seconds (91 timer ticks) and checks if the screen cell is blank space (0x20) first
; only empty cells get redrawn so active sprites never get a dot painted on top of them
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov ax , 0xb800 
mov es , ax ; point es to video memory 

; ----- 1. redraw any erased normal grey stars -----
mov si , starX ; normal star x cords 
mov bx , starY ; normal star y cords 
mov cx , normalstarlen ; 24 normal stars 
redraw_normal_loop:
mov ax , 80 
mul byte [bx] ; 80 * y 
xor dx , dx 
mov dl , [si] ; load 1 byte x cord 
add ax , dx 
shl ax , 1 ; convert to video byte offset 
mov di , ax 
cmp byte [es:di] , 0x20 ; only redraw if cell is currently blank space 
jne skip_redraw_normal 
mov word [es:di] , 0x082E ; restore dark grey '.' 
skip_redraw_normal:
add si , 1 ; next x cord 
add bx , 1 ; next y cord 
loop redraw_normal_loop 

; ----- 2. redraw any erased blinking stars matching current blinkstate -----
mov si , blinkoffset ; saved offsets of the 10 blinking stars 
mov cx , blinkstarlen 
mov ax , 0x082E ; default dim grey '.' 
cmp byte [blinkstate] , 1 ; check if blinking stars are bright rn 
jne redraw_blink_loop 
mov ax , 0x0F2E ; bright white '.' if blinkstate is 1 
redraw_blink_loop:
mov di , [si] ; load star offset 
cmp byte [es:di] , 0x20 ; only redraw if cell is blank space 
jne skip_redraw_blink 
mov [es:di] , ax ; restore blinking star 
skip_redraw_blink:
add si , 2 ; next word offset 
loop redraw_blink_loop 

; ----- 3. redraw any erased colored stars -----
push bp ; save bp so we can walk colorAttr array 
mov si , colorX ; color star x cords 
mov bx , colorY ; color star y cords 
mov bp , colorAttr ; color star attributes 
mov cx , colorstarlen ; 6 colored stars 
redraw_color_loop:
mov ax , 80 
mul byte [bx] ; 80 * y 
xor dx , dx 
mov dl , [si] ; x cord 
add ax , dx 
shl ax , 1 ; video byte offset 
mov di , ax 
cmp byte [es:di] , 0x20 ; only redraw if cell is blank space 
jne skip_redraw_color 
mov ah , [ds:bp] ; load star color attr (ds override bec bp defaults to ss) 
mov al , 0x2E ; '.' char 
mov [es:di] , ax ; restore colored star 
skip_redraw_color:
add bp , 1 ; next attr 
add si , 1 ; next x cord 
add bx , 1 ; next y cord 
loop redraw_color_loop 
pop bp ; restore original bp 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
ret 


draw_ground:
; draws the top play-area border on row 2 (offset 320) and bottom ground line on row 22 (offset 3520)
; fills all 80 columns on both rows with grey underscore char (0x085F) using rep stosw
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov ax , 0xb800 
mov es , ax 
mov cx , 80 
mov ax , 0x085F ; greyish foreground and _ char 
mov di , 3520 ; row 22 first col 
cld 
rep stosw 
mov cx , 80 
mov di , 320 ; row 2 first col (below HUD) 
cld 
rep stosw 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
ret 


draw_hud:
; draws the top status bar labels on row 1: Score: at left , Bajwa Shooter in center , lives: at right
; uses lodsb and stosw loops with matching color attributes for each hud tag
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov ax , 0xb800 
mov es , ax 

cld 
mov di , 160 ; row 1 col 0 
mov si , scoretag ; Score: label 
mov cx , scoretaglen 
drawing_score_label:
lodsb 
mov ah , 0x0E ; bright yellow 
stosw 
loop drawing_score_label 

mov di , 290 ; row 1 col 65 
mov si , lifetag ; lives: label 
mov cx , lifetaglen 
drawing_life_label:
lodsb 
mov ah , 0x0B ; bright cyan 
stosw 
loop drawing_life_label 

mov di , [nameInd] ; row 1 col 32 (offset 224) 
mov si , gamename ; Bajwa Shooter label 
mov cx , gamenamelen 
drawing_game_label:
lodsb 
mov ah , 0x0D ; bright magenta 
stosw 
loop drawing_game_label 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
ret 


draw_game_timer:
; draws the gold elapsed timer ('Time: MM:SS') on row 23 right below the ground line the ship rests on
; divides minutes and seconds by 10 (al = tens , ah = ones) so both numbers always stay 2 digits wide
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov ax , 0xb800 
mov es , ax ; point es to video memory 
mov di , 3748 ; row 23 col 34 -> (23 * 80 + 34) * 2 , centered below row 22 ground line 
mov si , timertag ; 'Time: ' label 
mov cx , timertaglen 
mov ah , 0x0E ; gold attribute 
cld 
draw_timer_tag_loop:
lodsb ; load next char of 'Time: ' 
stosw ; write char in gold 
loop draw_timer_tag_loop 

; print 2-digit minutes (MM) in gold 
mov ax , [gameminutes] ; load minutes (0..99) 
mov bl , 10 ; 8-bit div splits tens into al and ones into ah 
div bl 
add al , 0x30 ; convert tens digit to ascii 
add ah , 0x30 ; convert ones digit to ascii 
mov dh , 0x0E ; gold attribute 
mov dl , al ; tens digit of minutes 
mov [es:di] , dx 
add di , 2 
mov dl , ah ; ones digit of minutes 
mov [es:di] , dx 
add di , 2 

; print ':' separator in gold 
mov word [es:di] , 0x0E3A ; gold ':' 
add di , 2 

; print 2-digit seconds (SS) in gold 
mov ax , [gameseconds] ; load seconds (0..59) 
mov bl , 10 ; split tens into al and ones into ah 
div bl 
add al , 0x30 ; convert tens digit to ascii 
add ah , 0x30 ; convert ones digit to ascii 
mov dh , 0x0E ; gold attribute 
mov dl , al ; tens digit of seconds 
mov [es:di] , dx 
add di , 2 
mov dl , ah ; ones digit of seconds 
mov [es:di] , dx 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
ret 


draw_bg_theme:
; draws the complete space theme (clear screen , row 2 & 22 borders , all 3 star types , top title)
; reused by intro_screen and end_screen so every screen matches the gameplay visual theme
push ax 
push cx 
push si 
push di 
push es 
pushf 

call clrscreen ; clear screen to black 
call draw_ground ; draw row 2 and row 22 border lines 

mov ax , starX 
push ax 
mov ax , starY 
push ax 
call drawStarsnormal ; draw 24 normal grey stars 

mov ax , blinkX 
push ax 
mov ax , blinkY 
push ax 
call drawStarsblink ; draw 10 blinking stars 

mov ax , colorAttr 
push ax 
mov ax , colorX 
push ax 
mov ax , colorY 
push ax 
call drawStarscolor ; draw 6 colored stars 

; draw top centered 'Bajwa Shooter' label on row 1 
mov ax , 0xb800 
mov es , ax 
mov di , [nameInd] ; row 1 centered offset (224) 
mov si , gamename 
mov cx , gamenamelen 
cld 
draw_theme_title:
lodsb 
mov ah , 0x0D ; bright magenta matching draw_hud 
stosw 
loop draw_theme_title 

popf 
pop es 
pop di 
pop si 
pop cx 
pop ax 
ret 


; ---------------------------------------------------- display & buffer helpers ----------------------------------------------------

printstr:
; prints a string at any x , y screen position using lodsb and stosw
; computes starting video offset via (80 * y + x) * 2 and writes cx chars with the given attribute
; +4 has length , +6 has string offset , +8 has attr , +10 has y pos , +12 has x pos
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov ax , 0xb800 
mov es , ax ; point es to video base 
mov al , 80 ; columns per row 
mul byte [bp+10] ; 80 * y position 
add ax , [bp+12] ; add x position 
shl ax , 1 ; turn into byte offset 
mov di , ax ; point di to required screen location 

mov si , [bp+6] ; point si to string 
mov cx , [bp+4] ; load length of string in cx 
mov ah , [bp+8] ; load attribute byte in ah 
cld ; auto increment mode 

printstr_nextchar:
lodsb ; load next char of string in al 
stosw ; print char and attr pair on screen 
loop printstr_nextchar ; repeat for whole string 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 10 ; for 5 parameters pushed on stack 


printnum_at:
; prints an unsigned decimal number at a given x , y location on screen
; concept is divide by 10 repeatedly and push ascii digits on stack so lifo prints them left to right
; +4 has number , +6 has attr , +8 has y pos , +10 has x pos
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov ax , 0xb800 
mov es , ax ; point es to video base 
mov al , 80 ; columns per row 
mul byte [bp+8] ; 80 * y position 
add ax , [bp+10] ; add x position 
shl ax , 1 ; byte offset 
mov di , ax ; di points to screen location 

mov ax , [bp+4] ; load number to print in ax 
mov bx , 10 ; base 10 for decimal division 
mov cx , 0 ; digit count starts at 0 

printnum_nextdigit:
xor dx , dx ; zero upper half of dividend before div 
div bx ; divide by 10 , quotient in ax , remainder in dx 
add dl , 0x30 ; convert digit into ascii value 
push dx ; save ascii digit on stack 
inc cx ; increment count of digits 
cmp ax , 0 ; is quotient zero 
jne printnum_nextdigit ; if not zero divide again 

mov ah , [bp+6] ; load attribute in ah 
printnum_nextpos:
pop dx ; remove a digit from the stack 
mov al , dl ; put ascii char in al 
mov [es:di] , ax ; print char and attr on screen 
add di , 2 ; move to next screen location 
loop printnum_nextpos ; repeat for all digits on stack 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 8 ; for 4 parameters (x , y , attr , num) 


update_score_hud:
; refreshes the numeric score displayed on row 1 right after the 'Score:' label (col 7)
; passes x = 7 , y = 1 , yellow attr 0x0E , and current score variable to printnum_at
push ax 
pushf 

mov ax , 7 ; x pos right after 'Score:' 
push ax 
mov ax , 1 ; y pos (row 1 where draw_hud puts scoretag) 
push ax 
mov ax , 0x0E ; bright yellow matching scoretag 
push ax 
push word [score] ; push current score 
call printnum_at 

popf 
pop ax 
ret 


draw_panel:
; draws a framed rectangular box using + , - , | and clears any background stars inside it
; uses bitwise masking on the border attribute (and 0xF0 , or 0x07) to match the box background color
; +4 has border attr , +6 has height , +8 has width , +10 has top y , +12 has left x
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov ax , 0xb800 
mov es , ax ; point es to video memory 
mov al , 80 ; columns per row 
mul byte [bp+10] ; 80 * top y 
add ax , [bp+12] ; add left x 
shl ax , 1 ; convert to byte offset 
mov di , ax ; di points to top left corner 
cld ; auto increment mode 

; draw top border row (+---+) 
push di 
mov ah , [bp+4] ; border attr 
mov al , '+' 
stosw 
mov cx , [bp+8] ; width 
sub cx , 2 ; exclude corners 
mov al , '-' 
rep stosw 
mov al , '+' 
stosw 
pop di 
add di , 160 ; next row 

; draw middle rows (|   |) 
mov bx , [bp+6] ; height 
sub bx , 2 ; exclude top and bottom borders 

panel_mid_row:
push di 
mov ah , [bp+4] 
mov al , '|' 
stosw 
mov cx , [bp+8] 
sub cx , 2 ; inner width 
mov ah , [bp+4] ; extract background bits from border attr 
and ah , 0xF0 ; keep background color only 
or ah , 0x07 ; normal light grey foreground 
mov al , 0x20 ; space to clear stars inside panel 
rep stosw 
mov ah , [bp+4] 
mov al , '|' 
stosw 
pop di 
add di , 160 ; next row 
dec bx 
jnz panel_mid_row 

; draw bottom border row (+---+) 
mov ah , [bp+4] 
mov al , '+' 
stosw 
mov cx , [bp+8] 
sub cx , 2 
mov al , '-' 
rep stosw 
mov al , '+' 
stosw 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 10 ; for 5 parameters (x , y , w , h , attr) 


save_screen:
; copies all 2000 words of video memory (0xb800:0) into screenbuf using rep movsw
; called before drawing exit_screen so pressing N brings back the exact frozen game screen
push ax 
push cx 
push si 
push di 
push ds 
push es 
pushf 

push cs 
pop es ; point es to our segment where screenbuf lives 
mov di , screenbuf ; destination is screenbuf array 
mov ax , 0xb800 
mov ds , ax ; point ds to video memory 
xor si , si ; top left of video memory 
mov cx , 2000 ; 2000 words on screen 
cld 
rep movsw ; copy screen into screenbuf 

popf 
pop es 
pop ds 
pop di 
pop si 
pop cx 
pop ax 
ret 


restore_screen:
; copies all 2000 saved words from screenbuf back to video memory (0xb800:0) using rep movsw
; called when user presses N on exit_screen to resume gameplay exactly where it stopped
push ax 
push cx 
push si 
push di 
push ds 
push es 
pushf 

push cs 
pop ds ; point ds to our segment where screenbuf lives 
mov si , screenbuf ; source is screenbuf 
mov ax , 0xb800 
mov es , ax ; point es to video memory 
xor di , di ; top left of screen 
mov cx , 2000 ; 2000 words on screen 
cld 
rep movsw ; copy saved screen back to video memory 

popf 
pop es 
pop ds 
pop di 
pop si 
pop cx 
pop ax 
ret 


; ---------------------------------------------------- player , blinking & hearts ----------------------------------------------------

draw_player:
; draws the 2-row 5-col player ship directly to video memory around playerY (upper) and playerleftX (lower)
; upper row draws '!/^\!' and lower row draws '/|=|\' in yellow , cyan , and bright white
; +4 has playerY , +6 has playerrightX , +8 has playerleftX
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov si , [bp + 4] ; y location of the player 
mov di , [si] 
mov ax , 0xb800 
mov es , ax 
mov word [es:di - 4] , 0x0E21 ; engine flames ! 
mov word [es:di - 2] , 0x0B2F ; / cyan colored 
mov word [es:di] , 0x0F5E ; ^ bright white 
mov word [es:di + 2] , 0x0B5C ; \ cyan colored 
mov word [es:di + 4] , 0x0E21 ; ! 

mov si , [bp + 8] ; left X of the ship 
mov di , [si] 
mov word [es:di] , 0x0B2F ; / cyan body 
mov word [es:di + 2] , 0x0B7C ; | hull cyan colored 
mov word [es:di + 4] , 0x0F3D ; = bright white 
mov word [es:di + 6] , 0x0B7C ; | cyan colored hull 
mov word [es:di + 8] , 0x0B5C ; \ cyan colored body 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 6 ; 6 for playerY , playerrightX and playerleftX 


remove_player:
; erases both rows of the player ship by writing blank spaces (0x0720) to all 10 ship cells
; called before moving the ship left/right and when blinking the ship off after a bomb hit
; +4 has playerY , +6 has playerrightX , +8 has playerleftX
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

; clearing of upper body 
mov si , [bp + 4] ; y location of the player 
mov di , [si] 
mov ax , 0xb800 
mov es , ax 
mov word [es:di - 4] , 0x0720 ; clean ! 
mov word [es:di - 2] , 0x0720 ; clean / 
mov word [es:di] , 0x0720 ; clean ^ 
mov word [es:di + 2] , 0x0720 ; clean \ 
mov word [es:di + 4] , 0x0720 ; clean ! 

; clearing of lower body 
mov si , [bp + 8] ; left X of the ship 
mov di , [si] 
mov word [es:di] , 0x0720 ; clears / 
mov word [es:di + 2] , 0x0720 ; clears | 
mov word [es:di + 4] , 0x0720 ; clears = 
mov word [es:di + 6] , 0x0720 ; clears | 
mov word [es:di + 8] , 0x0720 ; clears \ 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 6 ; for playerY , playerrightX and playerleftX 


blink_player:
; alternates between remove_player and draw_player using playerblinkstate so the ship flashes on hit
; forces draw_player on the final toggle (count == 1) so moving mid-blink never leaves the ship hidden
; +4 has playerY , +6 has playerrightX , +8 has playerleftX
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

cmp word [playerblinkcount] , 0 ; check if any blink toggles remain 
je blink_player_done 

cmp word [playerblinkcount] , 1 ; on last toggle always redraw ship so it ends visible 
je show_player_now 

cmp word [playerblinkstate] , 1 ; 0 means visible rn , 1 means hidden rn 
je show_player_now 

hide_player_now:
mov ax , [bp + 8] ; playerleftX 
push ax 
mov ax , [bp + 6] ; playerrightX 
push ax 
mov ax , [bp + 4] ; playerY 
push ax 
call remove_player ; erase player ship 
mov word [playerblinkstate] , 1 ; mark hidden 
jmp finish_blink_step 

show_player_now:
mov ax , [bp + 8] ; playerleftX 
push ax 
mov ax , [bp + 6] ; playerrightX 
push ax 
mov ax , [bp + 4] ; playerY 
push ax 
call draw_player ; redraw player ship 
mov word [playerblinkstate] , 0 ; mark visible 

finish_blink_step:
dec word [playerblinkcount] ; one blink toggle completed 

blink_player_done:
popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 6 ; for playerY , playerrightX and playerleftX 


draw_hearts:
; draws the player's starting lives as bright red hearts (0x0C03) on row 1 right after 'lives:'
; uses livesoffset (304) and rep stosw for playerlives count
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov ax , 0xb800 
mov es , ax ; point es to video base 
mov di , [livesoffset] ; offset right after 'lives:' (304) 
mov cx , [playerlives] ; number of hearts to draw [3 at start] 
cmp cx , 0 
je draw_hearts_done 

mov ax , 0x0C03 ; bright red attr (0C) and ascii heart (03) 
cld 
rep stosw ; draw hearts side by side 

draw_hearts_done:
popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
ret 


drop_heart_player:
; reduces playerlives by 1 when hit by an enemy bomb and erases the rightmost heart on the hud
; if lives remain it starts 3 full blinks (6 toggles) , otherwise it sets gamewon = 0 and gameover = 1
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

cmp word [playerlives] , 0 ; safety check so lives never go below 0 
je drop_heart_done 

dec word [playerlives] ; reduce player hearts by 1 

; calculate offset of rightmost heart to erase: livesoffset + (playerlives * 2) 
mov di , [livesoffset] 
mov ax , [playerlives] 
shl ax , 1 ; multiply by 2 bytes per screen cell 
add di , ax 

mov ax , 0xb800 
mov es , ax 
mov word [es:di] , 0x0720 ; erase dropped heart 

cmp word [playerlives] , 0 ; check if all hearts are gone 
je player_out_of_hearts 

; still alive so trigger 3 full blinks (6 toggles) 
mov word [playerblinkcount] , 6 
mov word [playerblinktick] , 0 
mov word [playerblinkstate] , 0 
jmp drop_heart_done 

player_out_of_hearts:
mov word [gamewon] , 0 ; player lost 
mov word [gameover] , 1 ; end the game 

drop_heart_done:
popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
ret 


; ---------------------------------------------------- enemies ----------------------------------------------------

draw_enemies:
; draws both rows of 6 enemies using their sprite strings and per-character attribute arrays
; skips any enemy whose offset is -1 (already destroyed) so dead enemies never get redrawn
; +4 has bottom enemies offsets , +6 has top enemies offsets
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov ax , 0xb800 
mov es , ax 

mov bx , [bp + 6] ; array of top enemy offsets 
mov cx , enemynum ; 6 enemies 
cld 
push bp ; save bp so we can reuse it for attr pointer 
drawing_enemy_upper:
mov si , enemyTopSprite 
mov di , [bx] 
cmp di , -1 ; skip dead enemy 
je skip_draw_dead_upp 
push cx 
mov cx , enemylen 
mov bp , enemyTopAttr 
drawing_enemy_upp1:
lodsb 
mov ah , [ds:bp] 
stosw 
add bp , 1 
loop drawing_enemy_upp1 
pop cx 
skip_draw_dead_upp:
add bx , 2 ; next offset 
loop drawing_enemy_upper 
pop bp 

mov bx , [bp + 4] ; array of bottom enemy offsets 
mov cx , enemynum 

push bp 
drawing_enemy_lower:
mov si , enemyBottomSprite 
mov di , [bx] 
cmp di , -1 ; skip dead enemy 
je skip_draw_dead_low 
push cx 
mov cx , enemylen 
mov bp , enemyBottomAttr 
drawing_enemy_low1:
lodsb 
mov ah , [ds:bp] ; ds override because bp defaults to ss 
stosw 
add bp , 1 
loop drawing_enemy_low1 
pop cx 
skip_draw_dead_low:
add bx , 2 
loop drawing_enemy_lower 
pop bp 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 4 ; for bottom and top offset arrays 


remove_enemies:
; clears every alive enemy in both rows by writing 5 spaces (0x0720) at each valid offset
; called right before shifting enemy offsets left , right , or down so no trails remain
; +4 has bottom offsets , +6 has top offsets
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov ax , 0xb800 
mov es , ax 

mov bx , [bp + 6] ; top offsets array 
mov cx , enemynum 
remove_every_enemy_upp:
mov si , [bx] 
cmp si , -1 
je skip_remove_dead_upp 
mov di , si 
push cx 
mov cx , enemylen 
cld 
remove_each_upp:
mov ax , 0x0720 
stosw 
loop remove_each_upp 
pop cx 
skip_remove_dead_upp:
add bx , 2 
loop remove_every_enemy_upp 

mov bx , [bp + 4] ; bottom offsets array 
mov cx , enemynum 
remove_every_enemy_low:
mov si , [bx] 
cmp si , -1 
je skip_remove_dead_low 
mov di , si 
push cx 
mov cx , enemylen 
cld 
remove_each_low:
mov ax , 0x0720 
stosw 
loop remove_each_low 
pop cx 
skip_remove_dead_low:
add bx , 2 
loop remove_every_enemy_low 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 4 ; for top and bottom offset arrays 


move_enemies:
; moves enemy formation horizontally until the leading alive enemy touches col 0 or col 79
; uses offset mod 160 (dx == 0 for left edge , dx == 150 for right edge) to drop 1 row and reverse
; +4 has bottom offsets , +6 has top offsets
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov si , [bp+6] ; upper offsets row 
mov cx , enemynum 
checkenemyindfirst:
mov ax , [si] 
cmp ax , -1 ; dead enemy so check next 
jne save_upp_offset 
add si , 2 
dec cx 
cmp cx , 0 
jne checkenemyindfirst 
mov word [upperenemystatus] , 0 ; all enemies in upper row are dead 
jmp choose_only_lower 

save_upp_offset:
mov word [firstupperalive] , ax 

mov si , [bp+4] ; lower offsets row 
mov cx , enemynum 
checkenemyindfirstlower:
mov ax , [si] 
cmp ax , -1 
jne save_low_offset 
add si , 2 
dec cx 
cmp cx , 0 
jne checkenemyindfirstlower 
mov word [lowerenemystatus] , 0 ; all enemies in lower row are dead 
jmp choose_only_upper 

save_low_offset:
mov word [firstloweralive] , ax 

aliveenemyatthisloc:
mov ax , [firstupperalive] 
xor dx , dx 
mov bx , 160 
div bx 
mov word [firstupperalivecol] , dx ; col offset of leftmost top enemy 
mov ax , [firstloweralive] 
xor dx , dx 
mov bx , 160 
div bx ; col offset of leftmost bottom enemy 
cmp dx , [firstupperalivecol] 
jb lowerenemyhaslead 
mov dx , [firstupperalivecol] 
lowerenemyhaslead:
cmp dx , 0 ; if 0 means formation hit left edge 
je leftedgehit 
jmp checkrightedge 

choose_only_upper:
mov ax , [firstupperalive] 
xor dx , dx 
mov bx , 160 
div bx 
cmp dx , 0 
je leftedgehit 
jmp checkrightedge 

choose_only_lower:
mov si , [bp+4] 
mov cx , enemynum 
checkindfirstlower:
mov ax , [si] 
cmp ax , -1 
jne only_foundaliveatlower 
add si , 2 
dec cx 
cmp cx , 0 
jne checkindfirstlower 
jmp enemymoved ; no enemy alive 

only_foundaliveatlower:
mov bx , 160 
xor dx , dx 
div bx 
cmp dx , 0 
je leftedgehit 
jmp checkrightedge 

leftedgehit:
mov ax , enemyTopOffsets 
push ax 
mov ax , enemyBottomOffsets 
push ax 
call remove_enemies 
mov word [directionofmov] , 1 ; going right from now 
mov di , [bp+6] 
mov cx , enemynum 
lowenemyrowupperleft:
cmp word [di] , -1 
je skip_dead_leftedge_upp 
add word [di] , 160 ; drop 1 row 
skip_dead_leftedge_upp:
add di , 2 
loop lowenemyrowupperleft 
mov di , [bp+4] 
mov cx , enemynum 
lowenemyrowlowerleft:
cmp word [di] , -1 
je skip_dead_leftedge_low 
add word [di] , 160 ; drop 1 row 
skip_dead_leftedge_low:
add di , 2 
loop lowenemyrowlowerleft 
jmp move_enemies_right_edge 

checkrightedge:
mov bx , [bp+6] 
mov di , enemynum 
shl di , 1 
sub di , 2 ; last index 
add bx , di 
mov cx , enemynum 

checkenemyindlast:
mov ax , [bx] 
cmp ax , -1 
jne save_last_upp_offset 
sub bx , 2 
dec cx 
cmp cx , 0 
jne checkenemyindlast 
jmp choose_only_lower_last 

save_last_upp_offset:
mov word [lastuppoffset] , ax 

mov bx , [bp+4] 
mov di , enemynum 
shl di , 1 
sub di , 2 
add bx , di 
mov cx , enemynum 

checkenemyindlastlow:
mov ax , [bx] 
cmp ax , -1 
jne save_last_low_offset 
sub bx , 2 
dec cx 
cmp cx , 0 
jne checkenemyindlastlow 
jmp choose_only_upper_last 

save_last_low_offset:
mov word [lastlowoffset] , ax 

lastaliveenemythisloc:
mov ax , [lastuppoffset] 
xor dx , dx 
mov bx , 160 
div bx 
mov word [lastuppoffsetcol] , dx 
mov ax , [lastlowoffset] 
xor dx , dx 
mov bx , 160 
div bx 
cmp dx , [lastuppoffsetcol] 
ja lastlowhaslead 
mov dx , [lastuppoffsetcol] 
lastlowhaslead:
cmp dx , 150 ; 150 + 8 bytes sprite = 158 (last col) 
je rightedgehit 
jmp checkdirectionmov 

choose_only_upper_last:
mov ax , [lastuppoffset] 
xor dx , dx 
mov bx , 160 
div bx 
cmp dx , 150 
je rightedgehit 
jmp checkdirectionmov 

choose_only_lower_last:
mov bx , [bp+4] 
mov di , enemynum 
shl di , 1 
sub di , 2 
add bx , di 
mov cx , enemynum 

checkindlastlow:
mov ax , [bx] 
cmp ax , -1 
jne only_lastfoundalive_lower 
sub bx , 2 
dec cx 
cmp cx , 0 
jne checkindlastlow 
jmp enemymoved 

only_lastfoundalive_lower:
xor dx , dx 
mov bx , 160 
div bx 
cmp dx , 150 
je rightedgehit 
jmp checkdirectionmov 

rightedgehit:
mov ax , enemyTopOffsets 
push ax 
mov ax , enemyBottomOffsets 
push ax 
call remove_enemies 
mov word [directionofmov] , 0 ; going left from now 
mov di , [bp+6] 
mov cx , enemynum 
lowenemyrowupperright:
cmp word [di] , -1 
je skip_dead_rightedge_upp 
add word [di] , 160 ; drop 1 row 
skip_dead_rightedge_upp:
add di , 2 
loop lowenemyrowupperright 
mov di , [bp+4] 
mov cx , enemynum 
lowenemyrowlowerright:
cmp word [di] , -1 
je skip_dead_rightedge_low 
add word [di] , 160 ; drop 1 row 
skip_dead_rightedge_low:
add di , 2 
loop lowenemyrowlowerright 
jmp move_enemies_left_edge 

checkdirectionmov:
cmp word [directionofmov] , 1 ; 1 = right , 0 = left 
je move_enemies_right 
jmp move_enemies_left 

move_enemies_right:
mov ax , enemyTopOffsets 
push ax 
mov ax , enemyBottomOffsets 
push ax 
call remove_enemies 

move_enemies_right_edge:
mov di , [bp+6] 
mov cx , enemynum 
movoffsetsrightupp:
cmp word [di] , -1 
je skip_move_dead_upp_right 
add word [di] , 2 
skip_move_dead_upp_right:
add di , 2 
loop movoffsetsrightupp 

mov di , [bp+4] 
mov cx , enemynum 
movoffsetsrightlow:
cmp word [di] , -1 
je skip_move_dead_low_right 
add word [di] , 2 
skip_move_dead_low_right:
add di , 2 
loop movoffsetsrightlow 

mov ax , [bp+6] 
push ax 
mov ax , [bp+4] 
push ax 
call draw_enemies 
jmp enemymoved 

move_enemies_left:
mov ax , enemyTopOffsets 
push ax 
mov ax , enemyBottomOffsets 
push ax 
call remove_enemies 

move_enemies_left_edge:
mov di , [bp+6] 
mov cx , enemynum 
movoffsetsleftupp:
cmp word [di] , -1 
je skip_move_dead_upp_left 
sub word [di] , 2 
skip_move_dead_upp_left:
add di , 2 
loop movoffsetsleftupp 

mov di , [bp+4] 
mov cx , enemynum 
movoffsetsleftlow:
cmp word [di] , -1 
je skip_move_dead_low_left 
sub word [di] , 2 
skip_move_dead_low_left:
add di , 2 
loop movoffsetsleftlow 

mov ax , [bp+6] 
push ax 
mov ax , [bp+4] 
push ax 
call draw_enemies 
jmp enemymoved 

enemymoved:
popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 4 ; for 2 offsets arrays 


; ---------------------------------------------------- collision detection ----------------------------------------------------

enemy_collision_detection:
; compares active bullet offset against every 5-cell body of alive enemies in bottom and top rows
; on hit it awards +10 pts (bottom) or +20 pts (top) , marks enemy -1 , clears bullet , and updates hud
; +4 has bullet offset , +6 bottom row , +8 top row of enemies
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov si , [bp+6] ; bottom enemies array 
mov di , [bp+4] ; bullet offset 
mov cx , enemynum 
compare_all_enemies_low:
mov ax , [si] 
cmp ax , -1 
je skip_deadenemy_check_low 
push cx 
mov cx , enemylen 
check_collisionfor_entirebody_low:
cmp di , ax 
je enemycollision_detected_low 
add ax , 2 
loop check_collisionfor_entirebody_low 
pop cx 
skip_deadenemy_check_low:
add si , 2 ; next offset 
loop compare_all_enemies_low 

mov si , [bp+8] ; top enemies array 
mov cx , enemynum 
compare_all_enemies_upp:
mov ax , [si] 
cmp ax , -1 
je skip_deadenemy_check_upp 
push cx 
mov cx , enemylen 
check_collisionfor_entirebody_upp:
cmp di , ax 
je enemycollision_detected_upp 
add ax , 2 
loop check_collisionfor_entirebody_upp 
pop cx 
skip_deadenemy_check_upp:
add si , 2 ; next offset 
loop compare_all_enemies_upp 

jmp no_collision_detected 

enemycollision_detected_low:
pop cx ; pop inner loop counter 
add word [score] , 10 ; tweak: bottom row enemy gives 10 points 
jmp finish_enemy_kill 

enemycollision_detected_upp:
pop cx ; pop inner loop counter 
add word [score] , 20 ; tweak: top row enemy gives 20 points 

finish_enemy_kill:
mov ax , [si] ; enemy offset to erase 
push ax 
mov word [si] , -1 ; mark enemy dead in offsets array 
call kill_enemy 
push di 
call remove_bullet 
mov word [isbulletactive] , 0 ; bullet is gone so player can fire again 
call update_score_hud ; refresh score displayed on HUD 

no_collision_detected:
popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 6 ; for 3 parameters 


kill_enemy:
; erases a single destroyed enemy sprite (5 cells wide) from video memory using stosw
; +4 has enemy offset
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov ax , 0xb800 
mov es , ax 
mov di , [bp + 4] 
mov cx , enemylen 
mov ax , 0x0720 ; cleaning 
cld 
remove_enemy_sprite:
stosw 
loop remove_enemy_sprite 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 2 ; for enemy offset 


player_enemy_collision:
; checks if all enemies are dead (sets gamewon = 1) or if any enemy entered the row 19 danger zone
; once in danger zone it checks collision with player ship or reaching ship row (offset 3200) to end game
; +4 has bottom arr , +6 has top arr
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

checkifenemyisaliveinlastrow:
mov si , [bp+4] ; bottom offsets 
mov cx , enemynum 
checkall_last:
mov ax , [si] 
cmp ax , -1 
je skipthis_last 
cmp ax , 3040 ; starting offset of row 19 danger zone 
jae enemyhas_entered_dangerzone 
jmp no_dangerzone 

skipthis_last:
add si , 2 
dec cx 
cmp cx , 0 
jne checkall_last 

checkifenemyisaliveintoprow:
mov si , [bp+6] ; top offsets 
mov cx , enemynum 
checkall_top:
mov ax , [si] 
cmp ax , -1 
je skipthis_top 
cmp ax , 3040 ; starting offset of row 19 danger zone 
jae enemyhas_entered_dangerzone 
jmp no_dangerzone 

skipthis_top:
add si , 2 
dec cx 
cmp cx , 0 
jne checkall_top 
jmp all_enemy_dead 

enemyhas_entered_dangerzone:
mov si , [bp+4] ; bottom enemies 
mov di , [playerY] 
mov bx , [playerleftX] 
mov dx , [playerrightX] 
mov cx , enemynum 

compare_player_enemies_low:
mov ax , [si] 
cmp ax , -1 
je skip_deadenemyplayer_check_low 
cmp ax , 3200 ; reached ship's row (row 20 starts at 3200) 
jb check_body_low_start 
jmp enemyhas_hitboundry 
check_body_low_start:
push cx 
mov cx , enemylen 
check_collisionfor_entirebodyplayer_low:
cmp di , ax 
je playerenemy_collision_detected 
cmp bx , ax 
je playerenemy_collision_detected 
cmp dx , ax 
je playerenemy_collision_detected 
add ax , 2 
loop check_collisionfor_entirebodyplayer_low 
pop cx 
skip_deadenemyplayer_check_low:
add si , 2 
loop compare_player_enemies_low 

mov si , [bp+6] ; top enemies 
mov cx , enemynum 
compare_player_enemies_upp:
mov ax , [si] 
cmp ax , -1 
je skip_deadenemyplayer_check_upp 
cmp ax , 3200 ; reached ship's row (row 20 starts at 3200) 
jae enemyhas_hitboundry 
push cx 
mov cx , enemylen 
check_collisionfor_entirebodyplayer_upp:
cmp di , ax 
je playerenemy_collision_detected 
cmp bx , ax 
je playerenemy_collision_detected 
cmp dx , ax 
je playerenemy_collision_detected 
add ax , 2 
loop check_collisionfor_entirebodyplayer_upp 
pop cx 
skip_deadenemyplayer_check_upp:
add si , 2 
loop compare_player_enemies_upp 

jmp no_dangerzone 

enemyhas_hitboundry:
mov word [gamewon] , 0 ; player lost 
mov word [gameover] , 1 
jmp playerenemy_collision_done 

playerenemy_collision_detected:
pop cx ; pop inner loop cx 
mov word [gamewon] , 0 ; player lost 
mov word [gameover] , 1 
jmp playerenemy_collision_done 

all_enemy_dead:
mov word [gamewon] , 1 ; all enemies destroyed -> player wins 
mov word [gameover] , 1 

no_dangerzone:
playerenemy_collision_done:
popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 4 ; for 2 offset arrays 


; ---------------------------------------------------- bomb & LCG random ----------------------------------------------------

draw_bomb:
; spawns an enemy bomb one row below the center of the firing enemy (offset + 4 + 160)
; sets isbombactive = 1 , saves bomboffset , and writes the red '*' sprite to video memory
; +4 has offset of the enemy who fired the bomb
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov word [isbombactive] , 1 
mov di , [bp+4] ; offset of the enemy 
add di , 4 ; center of the enemy 
add di , 160 ; next line below enemy 
mov word [bomboffset] , di ; save bomb offset 
mov ax , 0xb800 
mov es , ax 
cld 
mov ah , [bombattr] 
mov al , [bombchar] 
stosw ; draw the bomb 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 2 ; for enemy offset 


remove_bomb:
; erases the falling enemy bomb at its previous location by writing space (0x0720)
; +4 has bomb offset
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov di , [bp+4] ; bomb offset 
mov ax , 0xb800 
mov es , ax 
cld 
mov ax , 0x0720 ; cleaning 
stosw 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 2 ; for bomb offset 


move_bomb:
; clears previous bomb position , advances it down 1 row (+160) , and checks collision with player
; deactivates the bomb if it hits the player ship or reaches the row 22 ground line (offset 3520)
; +4 has bomb offset
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov ax , [bp+4] 
push ax 
call remove_bomb ; clear previous loc 

mov di , [bp+4] ; bomb offset 
add di , 160 ; next line down 
push di 
call bomb_collision 
cmp word [bombcollisionflag] , 1 
je collision_occured 

cmp di , 3520 ; row 22 ground boundary 
jae bomb_hasreached_floor 

mov word [bomboffset] , di ; store new offset 
mov ax , 0xb800 
mov es , ax 
mov ah , [bombattr] 
mov al , [bombchar] 
cld 
stosw 
jmp bomb_moved 

bomb_hasreached_floor:
collision_occured:
mov word [isbombactive] , 0 ; bomb is gone 
mov word [bombcollisionflag] , 0 ; reset collision flag 

bomb_moved:
popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 2 ; for bomb offset 


bomb_collision:
; compares bomb offset against all 5 upper cells (row 20) and all 5 lower cells (row 21) of the ship
; detects both vertical hits from above and sideways hits when the player moves into a falling bomb
; +4 has bomb offset
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov di , [bp+4] ; bomb offset 
mov ax , [playerY] ; top center of ship 
sub ax , 4 ; leftmost upper ship cell 
mov cx , enemylen ; 5 cells wide on upper row 

checkallupper_sprite:
cmp di , ax 
je bomb_player_collision_detected 
add ax , 2 ; next upper cell 
loop checkallupper_sprite 

mov ax , [playerleftX] ; leftmost lower ship cell 
mov cx , enemylen ; check all 5 cells on lower row too (covers sideways hits) 

checkalllower_sprite:
cmp di , ax 
je bomb_player_collision_detected 
add ax , 2 ; next lower cell 
loop checkalllower_sprite 

jmp no_bombplayer_collision 

bomb_player_collision_detected:
mov word [bombcollisionflag] , 1 
call drop_heart_player ; remove 1 heart , blink ship , and check gameover 

no_bombplayer_collision:
popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 2 ; for bomb offset 


drop_bomb:
; picks a random alive enemy from the bottom-most row using generate_random (LCG) and drops a bomb
; scans up to 6 slots wrapping around bottom row first , then top row if bottom row is completely dead
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

; first try bottom row starting from random LCG index 
mov bx , enemyBottomOffsets 
call generate_random ; dx has random index 0-5 
mov cx , enemynum ; max 6 attempts 
scan_bottom_bomb:
mov di , dx 
shl di , 1 ; index * 2 for word offset 
mov ax , [bx + di] 
cmp ax , -1 
jne found_bomb_shooter ; alive enemy found in bottom row 
inc dx 
cmp dx , enemynum 
jb next_bottom_bomb 
xor dx , dx ; wrap around to index 0 
next_bottom_bomb:
loop scan_bottom_bomb 

; if all bottom enemies are dead , top row is now the bottom-most row 
mov bx , enemyTopOffsets 
call generate_random ; dx has random index 0-5 
mov cx , enemynum ; max 6 attempts 
scan_top_bomb:
mov di , dx 
shl di , 1 
mov ax , [bx + di] 
cmp ax , -1 
jne found_bomb_shooter ; alive enemy found in top row 
inc dx 
cmp dx , enemynum 
jb next_top_bomb 
xor dx , dx ; wrap around to index 0 
next_top_bomb:
loop scan_top_bomb 
jmp bomb_dropped ; all enemies are dead 

found_bomb_shooter:
push ax ; enemy offset 
call draw_bomb 

bomb_dropped:
popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 


generate_random:
; LCG (Linear Congruential Generator) with formula Xn+1 = (25173 * Xn + 13849) % 65536
; updates random_seed and takes remainder mod 6 so dx returns a pseudo-random enemy index (0 to 5)
push bx 
push ax 

mov ax , [random_seed] 
mov bx , 25173 
mul bx 

add ax , 13849 
mov [random_seed] , ax 

xor dx , dx 
mov bx , 6 ; range 0 - 5 
div bx ; remainder in dx is 0 to 5 

pop ax 
pop bx 
ret 


; ---------------------------------------------------- bullets ----------------------------------------------------

move_bullet:
; clears the old bullet and moves it up 1 row (-160) while keeping row 2 border and HUD untouched
; once offset is below 640 (row 3) it removes the bullet and resets isbulletactive = 0
; +4 has bullet offset
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov si , [bp+4] ; current bullet offset 
cmp si , 640 ; row 3 is offsets 480..638 ; below 640 means next step would hit row 2 border (320) 
jb lastcolumn_reached ; end bullet life cleanly before touching row 2 or HUD 

mov ax , [bulletoffset] 
push ax 
call remove_bullet ; clear previous bullet loc 

sub si , 160 ; move up 1 row 
mov [bulletoffset] , si 
mov di , si 
mov ax , 0xb800 
mov es , ax 
mov ax , 0x0F21 ; bright white '!' 
mov [es:di] , ax 
jmp bulletmoved 

lastcolumn_reached:
mov word [isbulletactive] , 0 ; bullet finished so player can fire again 
mov ax , [bulletoffset] 
push ax 
call remove_bullet ; erase bullet from row 3 cleanly 

bulletmoved:
popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 2 ; for bullet offset 


draw_bullet:
; fires a new player bullet one row directly above the ship's top center (playerY - 160)
; saves the new offset in bulletoffset and draws bright white '!' (0x0F21) on screen
; +4 has playerY offset
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov si , [bp+4] ; player y location 
sub si , 160 ; previous line 
mov [bulletoffset] , si ; save bullet offset 
mov di , si 
mov ax , 0xb800 
mov es , ax 
mov ax , 0x0F21 ; bright white '!' 
mov [es:di] , ax 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 2 ; for playerY 


remove_bullet:
; clears the player bullet from video memory by writing space (0x0720) at its offset
; +4 has bullet offset
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov si , [bp+4] 
mov di , si 
mov ax , 0xb800 
mov es , ax 
mov ax , 0x0720 
mov [es:di] , ax 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 2 ; for bullet offset 


; ---------------------------------------------------- phase 3 common screens ----------------------------------------------------

intro_screen:
; displays game name , group members , roll nos , semester , controls , and row scoring rules
; reuses project.asm starfield and border theme inside a cyan panel and waits for a key via int 16h
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

call draw_bg_theme ; draw starfield and row 2 / row 22 borders 

; draw cyan-framed panel in center (x=10 , y=4 , w=60 , h=17) 
mov ax , 10 
push ax 
mov ax , 4 
push ax 
mov ax , 60 
push ax 
mov ax , 17 
push ax 
mov ax , 0x0B ; bright cyan border on black 
push ax 
call draw_panel 

; print game name 
mov ax , 29 ; x pos 
push ax 
mov ax , 6 ; y pos 
push ax 
mov ax , 0x0D ; bright magenta 
push ax 
mov ax , intro_title 
push ax 
mov ax , intro_title_len 
push ax 
call printstr 

; print subtitle 
mov ax , 26 ; x pos 
push ax 
mov ax , 7 ; y pos 
push ax 
mov ax , 0x0B ; bright cyan 
push ax 
mov ax , intro_sub 
push ax 
mov ax , intro_sub_len 
push ax 
call printstr 

; print group members heading 
mov ax , 15 ; x pos 
push ax 
mov ax , 9 ; y pos 
push ax 
mov ax , 0x0E ; bright yellow 
push ax 
mov ax , intro_memhdr 
push ax 
mov ax , intro_memhdr_len 
push ax 
call printstr 

; print member 1 
mov ax , 15 ; x pos 
push ax 
mov ax , 10 ; y pos 
push ax 
mov ax , 0x0F ; bright white 
push ax 
mov ax , intro_mem1 
push ax 
mov ax , intro_mem1_len 
push ax 
call printstr 

; print member 2 
mov ax , 15 ; x pos 
push ax 
mov ax , 11 ; y pos 
push ax 
mov ax , 0x0F ; bright white 
push ax 
mov ax , intro_mem2 
push ax 
mov ax , intro_mem2_len 
push ax 
call printstr 

; print semester (Fall 2026) 
mov ax , 30 ; x pos 
push ax 
mov ax , 13 ; y pos 
push ax 
mov ax , 0x0E ; bright yellow 
push ax 
mov ax , intro_sem 
push ax 
mov ax , intro_sem_len 
push ax 
call printstr 

; print controls line 
mov ax , 15 ; x pos 
push ax 
mov ax , 15 ; y pos 
push ax 
mov ax , 0x07 ; light grey 
push ax 
mov ax , intro_ctrl 
push ax 
mov ax , intro_ctrl_len 
push ax 
call printstr 

; print row scoring rule (top row 20 pts , bottom row 10 pts) 
mov ax , 16 ; x pos 
push ax 
mov ax , 16 ; y pos 
push ax 
mov ax , 0x0B ; bright cyan 
push ax 
mov ax , intro_score 
push ax 
mov ax , intro_score_len 
push ax 
call printstr 

; print blinking press any key prompt 
mov ax , 27 ; x pos 
push ax 
mov ax , 18 ; y pos 
push ax 
mov ax , 0x8A ; blinking bright green 
push ax 
mov ax , intro_prompt 
push ax 
mov ax , intro_prompt_len 
push ax 
call printstr 

mov ah , 0 ; bios keyboard service 0 - get keystroke 
int 0x16 ; wait for any key 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
ret 


exit_screen:
; triggered when ESC is detected in int 9 hook (game is already paused by movementisr)
; backs up screen , draws exit confirmation box , and reads Y/N via software interrupt int 16h
; Y sets shouldexit = 1 (shows score and exits) while N restores the saved screen and resumes gameplay
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

call save_screen ; save current frozen gameplay screen 

; draw blue dialog box in center (x=14 , y=9 , w=52 , h=7) 
mov ax , 14 
push ax 
mov ax , 9 
push ax 
mov ax , 52 
push ax 
mov ax , 7 
push ax 
mov ax , 0x1B ; bright cyan border on blue 
push ax 
call draw_panel 

; print exit question 
mov ax , 20 ; x pos 
push ax 
mov ax , 11 ; y pos 
push ax 
mov ax , 0x1E ; bright yellow on blue 
push ax 
mov ax , exit_msg 
push ax 
mov ax , exit_msg_len 
push ax 
call printstr 

; print Y / N options 
mov ax , 20 ; x pos 
push ax 
mov ax , 13 ; y pos 
push ax 
mov ax , 0x1F ; bright white on blue 
push ax 
mov ax , exit_opt 
push ax 
mov ax , exit_opt_len 
push ax 
call printstr 

wait_exit_answer:
mov ah , 0 ; bios keyboard service 0 - get keystroke 
int 0x16 ; read Y/N via software interrupt (movementisr chains while paused) 

cmp al , 'y' 
je confirm_exit_yes 
cmp al , 'Y' 
je confirm_exit_yes 

cmp al , 'n' 
je confirm_exit_no 
cmp al , 'N' 
je confirm_exit_no 

jmp wait_exit_answer ; ignore keys other than Y or N 

confirm_exit_yes:
mov word [shouldexit] , 1 ; break out of game_loop to show end_screen with final score 
jmp exit_screen_done 

confirm_exit_no:
call restore_screen ; put exact gameplay screen back 
mov word [hasesccome] , 0 ; clear esc flag 
mov word [gamePaused] , 0 ; resume timer and keyboard hook 

exit_screen_done:
popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
ret 


end_screen:
; shows win , game over , or game exited banner along with the final decimal score before returning to dos
; reuses project.asm starfield theme , waits for any key via int 16h , then clears the screen cleanly
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

call draw_bg_theme ; draw same space background theme 

; draw cyan-framed end panel (x=14 , y=6 , w=52 , h=12) 
mov ax , 14 
push ax 
mov ax , 6 
push ax 
mov ax , 52 
push ax 
mov ax , 12 
push ax 
mov ax , 0x0B ; bright cyan border on black 
push ax 
call draw_panel 

cmp word [shouldexit] , 1 ; user chose Y on exit screen 
je show_exited_banner 

cmp word [gamewon] , 1 ; player destroyed all enemies 
je show_win_banner 

; player lost (0 lives or enemies reached player row) 
mov ax , 35 ; x pos 
push ax 
mov ax , 8 ; y pos 
push ax 
mov ax , 0x0C ; bright red 
push ax 
mov ax , end_lose 
push ax 
mov ax , end_lose_len 
push ax 
call printstr 
jmp show_final_score 

show_win_banner:
mov ax , 25 ; x pos 
push ax 
mov ax , 8 ; y pos 
push ax 
mov ax , 0x0A ; bright green 
push ax 
mov ax , end_win 
push ax 
mov ax , end_win_len 
push ax 
call printstr 
jmp show_final_score 

show_exited_banner:
mov ax , 34 ; x pos 
push ax 
mov ax , 8 ; y pos 
push ax 
mov ax , 0x0B ; bright cyan 
push ax 
mov ax , end_exit 
push ax 
mov ax , end_exit_len 
push ax 
call printstr 

show_final_score:
mov ax , 31 ; x pos 
push ax 
mov ax , 11 ; y pos 
push ax 
mov ax , 0x0E ; bright yellow 
push ax 
mov ax , end_score_msg 
push ax 
mov ax , end_score_len 
push ax 
call printstr 

mov ax , 44 ; x pos right after 'Final Score: ' 
push ax 
mov ax , 11 ; y pos 
push ax 
mov ax , 0x0F ; bright white 
push ax 
push word [score] ; push final score 
call printnum_at 

mov ax , 23 ; x pos 
push ax 
mov ax , 13 ; y pos 
push ax 
mov ax , 0x0D ; bright magenta 
push ax 
mov ax , end_thanks 
push ax 
mov ax , end_thanks_len 
push ax 
call printstr 

mov ax , 24 ; x pos 
push ax 
mov ax , 15 ; y pos 
push ax 
mov ax , 0x07 ; normal light grey 
push ax 
mov ax , end_prompt 
push ax 
mov ax , end_prompt_len 
push ax 
call printstr 

mov ah , 0 ; bios keyboard service 0 - wait for any key 
int 0x16 ; hold end screen so user can read final score 

call clrscreen ; leave screen clean when returning to dos 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
ret 


; ---------------------------------------------------- phase 3 isrs (int 8 & int 9) ----------------------------------------------------

bullettimerisr:
; timer hardware isr (int 8 , ~18.2 ticks/sec) driving enemies , ship blink , bullet , bombs , stars , and clock
; blinks stars every 2 sec (36 ticks) , redraws erased stars every 5 sec (91 ticks) , and updates gold clock every 1 sec (18 ticks)
; freezes completely when gamePaused = 1 or gameover = 1 and chains to oldtimer
push ax 
push ds 
push cs 
pop ds ; point ds to our segment 

cmp word [cs:gamePaused] , 1 ; if paused on exit screen freeze all game updates 
jne timer_check_gameover 
jmp bulletintdone 

timer_check_gameover:
cmp word [cs:gameover] , 1 ; if game ended stop updating 
jne bulletisrtaskperform 
jmp bulletintdone 

bulletisrtaskperform:
; ----- 1. enemy movement -----
inc word [cs:enemytick] 
cmp word [cs:enemytick] , 3 ; enemy movement speed 
jne checkblinksection 

mov word [cs:enemytick] , 0 
mov ax , enemyTopOffsets 
push ax 
mov ax , enemyBottomOffsets 
push ax 
call move_enemies 

mov ax , enemyTopOffsets 
push ax 
mov ax , enemyBottomOffsets 
push ax 
call player_enemy_collision 

cmp word [cs:gameover] , 1 
jne checkblinksection 
jmp bulletintdone 

; ----- 2. player hit blink -----
checkblinksection:
cmp word [cs:playerblinkcount] , 0 ; check if player is blinking after losing a heart 
je checkbulletsection 

inc word [cs:playerblinktick] 
cmp word [cs:playerblinktick] , 2 ; toggle every 2 ticks (~110 ms) 
jne checkbulletsection 

mov word [cs:playerblinktick] , 0 
mov ax , playerleftX 
push ax 
mov ax , playerrightX 
push ax 
mov ax , playerY 
push ax 
call blink_player 

; ----- 3. player bullet movement & enemy hit -----
checkbulletsection:
cmp word [cs:isbulletactive] , 1 
jne bombtimerarea 

inc word [cs:bullettick] 
cmp word [cs:bullettick] , 1 
jne bombtimerarea 

mov word [cs:bullettick] , 0 
mov ax , [cs:bulletoffset] 
push ax 
call move_bullet 

cmp word [cs:isbulletactive] , 1 ; skip collision if bullet just ended before row 2 
jne bombtimerarea 

mov ax , enemyTopOffsets 
push ax 
mov ax , enemyBottomOffsets 
push ax 
mov ax , [cs:bulletoffset] 
push ax 
call enemy_collision_detection 

; ----- 4. enemy bomb spawn every ~3 seconds (54 ticks) -----
bombtimerarea:
inc word [cs:bombtimertick] 
cmp word [cs:bombtimertick] , 54 ; ~3 seconds at 18.2 Hz 
jne check_bomb_movement 

mov word [cs:bombtimertick] , 0 
cmp word [cs:isbombactive] , 1 ; dont spawn if a bomb is alrdy falling 
je check_bomb_movement 

call drop_bomb 

; ----- 5. active bomb movement -----
check_bomb_movement:
cmp word [cs:isbombactive] , 1 
jne check_star_blink 

inc word [cs:bombtick] 
cmp word [cs:bombtick] , 3 ; bomb falling speed 
jne check_star_blink 

mov word [cs:bombtick] , 0 
mov ax , [cs:bomboffset] 
push ax 
call move_bomb 

; ----- 6. background stars blinking continuously every ~2 seconds (36 ticks) -----
check_star_blink:
inc word [cs:blinktick] ; increment star blink tick counter 
cmp word [cs:blinktick] , 36 ; 18.2 ticks/sec * 2 sec = ~36 ticks 
jb check_star_redraw 

mov word [cs:blinktick] , 0 ; reset 2 second timer so stars keep blinking forever 
mov ax , blinkoffset 
push ax 
call updateBlinkstars ; reuse Usman's blink star toggle logic 

; ----- 7. redraw all erased stars every ~5 seconds (91 ticks) -----
check_star_redraw:
inc word [cs:starredrawtick] ; increment 5 second star redraw counter 
cmp word [cs:starredrawtick] , 91 ; 18.2 ticks/sec * 5 sec = ~91 ticks 
jb check_game_clock 

mov word [cs:starredrawtick] , 0 ; reset 5 second star redraw timer 
call redraw_all_stars ; restore any stars wiped by enemies , bullets , or bombs 

; ----- 8. update bottom gold elapsed timer every ~1 second (18 ticks) -----
check_game_clock:
inc word [cs:gametimetick] ; increment 1 second clock tick counter 
cmp word [cs:gametimetick] , 18 ; ~1 second at 18.2 Hz 
jb bulletintdone 

mov word [cs:gametimetick] , 0 ; reset 1 second tick counter 
inc word [cs:gameseconds] ; advance elapsed seconds 
cmp word [cs:gameseconds] , 60 ; check if a full minute passed 
jb update_clock_display 

mov word [cs:gameseconds] , 0 ; wrap seconds back to 00 
cmp word [cs:gameminutes] , 99 ; cap minutes at 99 so 2-digit div never overflows 
jae update_clock_display 
inc word [cs:gameminutes] ; advance elapsed minutes 

update_clock_display:
call draw_game_timer ; refresh gold 'Time: MM:SS' under the ground line 

bulletintdone:
pop ds 
pop ax 
jmp far [cs:oldtimer] ; chain to original bios timer isr (sends EOI) 


movementisr:
; keyboard hardware isr (int 9) reading scan codes from port 0x60 for Left , Right , Space , and ESC
; also checks bomb_collision after moving left/right so sideways hits register immediately
; when gamePaused = 1 or gameover = 1 it chains directly to oldisr so bios int 16h can read Y/N cleanly
push ax 
push ds 
push cs 
pop ds ; point ds to our segment during int 9 

cmp word [cs:gamePaused] , 1 ; if exit screen is open let bios handle keys for int 16h 
jne kb_check_gameover 
jmp kb_chain_old 

kb_check_gameover:
cmp word [cs:gameover] , 1 ; if game ended let bios handle keys for end screen 
jne performtask 
jmp kb_chain_old 

performtask:
in al , 0x60 ; read scan code from keyboard port 

cmp al , 0x4B ; left arrow 
jne kb_check_right 
jmp moveLeft ; near jump avoids short-jump out-of-range error 

kb_check_right:
cmp al , 0x4D ; right arrow 
jne kb_check_space 
jmp moveRight 

kb_check_space:
cmp al , 0x39 ; spacebar 
jne kb_check_esc 
jmp fire_bullet 

kb_check_esc:
cmp al , 0x01 ; ESC key 
jne kb_not_ours 
jmp escpressed 

kb_not_ours:
jmp kb_done 

escpressed:
mov word [cs:hasesccome] , 1 ; signal game_loop to open exit_screen 
mov word [cs:gamePaused] , 1 ; pause timer and chain future keys to bios for Y/N 
jmp kb_done 

fire_bullet:
cmp word [cs:isbulletactive] , 1 ; tweak: only 1 bullet allowed on screen at a time 
jne nobulletrn 
jmp kb_done 

nobulletrn:
mov word [cs:isbulletactive] , 1 
mov ax , [cs:playerY] 
push ax 
call draw_bullet 
jmp kb_done 

moveLeft:
mov ax , [cs:playerleftX] 
cmp ax , 3360 ; left boundry of row 21 
ja do_moveLeft 
jmp kb_done 

do_moveLeft:
mov ax , playerleftX 
push ax 
mov ax , playerrightX 
push ax 
mov ax , playerY 
push ax 
call remove_player 
sub word [cs:playerrightX] , 2 
sub word [cs:playerleftX] , 2 
sub word [cs:playerY] , 2 
mov ax , playerleftX 
push ax 
mov ax , playerrightX 
push ax 
mov ax , playerY 
push ax 
call draw_player 
mov word [cs:playerblinkstate] , 0 ; keep blink state in sync since ship was just drawn 
jmp kb_check_sideways_bomb ; check if ship just slid sideways into a falling bomb 

moveRight:
mov ax , [cs:playerrightX] 
cmp ax , 3518 ; right boundry of row 21 
jb do_moveRight 
jmp kb_done 

do_moveRight:
mov ax , playerleftX 
push ax 
mov ax , playerrightX 
push ax 
mov ax , playerY 
push ax 
call remove_player 
add word [cs:playerrightX] , 2 
add word [cs:playerleftX] , 2 
add word [cs:playerY] , 2 
mov ax , playerleftX 
push ax 
mov ax , playerrightX 
push ax 
mov ax , playerY 
push ax 
call draw_player 
mov word [cs:playerblinkstate] , 0 ; keep blink state in sync since ship was just drawn 

kb_check_sideways_bomb:
cmp word [cs:isbombactive] , 1 ; only check if an enemy bomb is currently on screen 
jne kb_done 
mov ax , [cs:bomboffset] ; pass current bomb offset to bomb_collision 
push ax 
call bomb_collision ; check all 10 ship cells for a sideways bomb hit 
cmp word [cs:bombcollisionflag] , 1 ; did the player ship hit the bomb 
jne kb_done 
mov word [cs:isbombactive] , 0 ; deactivate bomb so it cant double-hit or erase ship next tick 
mov word [cs:bombcollisionflag] , 0 ; reset collision flag 

kb_done:
mov al , 0x20 
out 0x20 , al ; send EOI to PIC 
pop ds 
pop ax 
iret 

kb_chain_old:
pop ds 
pop ax 
jmp far [cs:oldisr] ; chain to original bios int 9 so int 16h works 


; ---------------------------------------------------- setup , loop , hook & unhook ----------------------------------------------------

init_game:
; draws the complete initial gameplay screen after intro_screen finishes
; sets up hud , score , 3 hearts , borders , bottom gold timer , all 3 star types , player , and 12 enemies
push ax 
pushf 

call clrscreen ; clear intro screen 
call draw_hud ; draw Score: , Bajwa Shooter , lives: on row 1 
call update_score_hud ; draw initial score 0 
call draw_hearts ; draw initial 3 red hearts 
call draw_ground ; draw row 2 top border and row 22 ground line 
call draw_game_timer ; draw initial gold 'Time: 00:00' on row 23 below ground line 

mov ax , starX 
push ax 
mov ax , starY 
push ax 
call drawStarsnormal ; draw 24 normal grey stars 

mov ax , blinkX 
push ax 
mov ax , blinkY 
push ax 
call drawStarsblink ; draw 10 blinking stars and save their offsets 

mov ax , colorAttr 
push ax 
mov ax , colorX 
push ax 
mov ax , colorY 
push ax 
call drawStarscolor ; draw 6 colored stars 

mov ax , playerleftX 
push ax 
mov ax , playerrightX 
push ax 
mov ax , playerY 
push ax 
call draw_player ; draw player ship at bottom center 

mov ax , enemyTopOffsets 
push ax 
mov ax , enemyBottomOffsets 
push ax 
call draw_enemies ; draw 2 rows of 6 enemies 

popf 
pop ax 
ret 


hook_interrupts:
; saves the original int 8 and int 9 IVT vectors into oldtimer and oldisr for clean exit later
; disables interrupts with cli while writing our custom isr addresses into IVT , then re-enables with sti
push ax 
push es 
pushf 

xor ax , ax 
mov es , ax ; point es to IVT base 

mov ax , [es:9*4] 
mov [oldisr] , ax ; save offset of old int 9 
mov ax , [es:9*4+2] 
mov [oldisr+2] , ax ; save segment of old int 9 

mov ax , [es:8*4] 
mov [oldtimer] , ax ; save offset of old int 8 
mov ax , [es:8*4+2] 
mov [oldtimer+2] , ax ; save segment of old int 8 

cli ; disable interrupts while updating IVT 
mov word [es:9*4] , movementisr 
mov [es:9*4+2] , cs 
mov word [es:8*4] , bullettimerisr 
mov [es:8*4+2] , cs 
sti ; enable interrupts 

popf 
pop es 
pop ax 
ret 


unhook_interrupts:
; restores the original bios int 8 and int 9 vectors back into the IVT inside a cli/sti block
; ensures the dos command prompt and other programs run normally after our game terminates
push ax 
push es 
pushf 

xor ax , ax 
mov es , ax ; point es to IVT base 

cli ; disable interrupts while restoring IVT 
mov byte [gameRunning] , 0 
mov ax , [oldisr] 
mov [es:9*4] , ax 
mov ax , [oldisr+2] 
mov [es:9*4+2] , ax 

mov ax , [oldtimer] 
mov [es:8*4] , ax 
mov ax , [oldtimer+2] 
mov [es:8*4+2] , ax 
sti ; enable interrupts 

popf 
pop es 
pop ax 
ret 


game_loop:
; polls hasesccome and gameover flags continuously while gameplay runs inside the hooked interrupts
; opens exit_screen from main context (never inside an isr) so bios int 16h reads Y/N safely
push ax 
pushf 

infloop:
cmp word [hasesccome] , 1 ; check if ESC was pressed in movementisr 
jne check_gameover_flag 

call exit_screen ; pause game and ask Y/N via int 16h 
cmp word [shouldexit] , 1 ; did user confirm exit with Y 
je break_game_loop 

check_gameover_flag:
cmp word [gameover] , 1 ; check if game ended (win or loss) 
je break_game_loop 

jmp infloop 

break_game_loop:
mov word [gamePaused] , 1 ; freeze updates before unhooking and end screen 

popf 
pop ax 
ret 


; ---------------------------------------------------- main ----------------------------------------------------

start:
; main is strictly a sequence of function calls as required by project instructions 
call intro_screen ; intro screen with game name , group members , roll nos , Fall 2026 
call init_game ; static screen , hud , score , hearts , gold timer , stars , player , enemies 
call hook_interrupts ; hook int 8 (timer) and int 9 (keyboard) 
call game_loop ; gameplay loop + ESC exit confirmation (Y/N) 
call unhook_interrupts ; restore original int 8 and int 9 vectors cleanly 
call end_screen ; show win/loss/exited banner and final score before exit 

mov ax , 0x4c00 ; terminate program and return cleanly to dos 
int 0x21