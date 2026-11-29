[org 0x0100] 
jmp start 

; ---------------------------------------------------- declarations ----------------------------------------------------

; background stars scaled from project.asm into 320x200 VGA coordinates (x * 4 , y * 8) 
starX: dw  20,  56,  92, 136, 184, 228 
       dw 272, 304,  36, 116, 164, 252 
       dw  68, 148, 204, 292,  12,  80 
       dw 176, 240, 312,  48, 128, 216 
normalstarlen: equ ( $ - starX ) / 2 

starY: dw  32,  40,  24,  56,  32,  48 
       dw  64,  40,  88,  80, 104,  96 
       dw 120,  72, 128, 112, 136,  96 
       dw 144,  80, 128,  56, 112,  72 

blinkX: dw  32, 108, 192, 280,  64 
        dw 156, 244,  16, 208, 296 
blinkstarlen: equ ( $ - blinkX ) / 2 

blinkY: dw  48,  32,  64,  88, 104 
        dw 128,  32,  72, 136, 112 
blinkoffset: dw 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 
blinkstate: db 0 ; state of blinking stars 1 for bright white and 0 for dim grey 

colorX: dw  76, 172, 260, 124, 224,  44 
colorstarlen: equ ( $ - colorX ) / 2 
colorY: dw  48,  24,  72, 128, 104, 144 
colorAttr: db 0x0B, 0x09, 0x0E 
           db 0x0D, 0x0C, 0x0B 

; hud labels (40-col text grid in VGA Mode 13h) 
scoretag: db 'SCORE:' 
scoretaglen: equ $ - scoretag 
lifetag: db 'LIVES:' 
lifetaglen: equ $ - lifetag 
gamename: db 'BAJWA SHOOTER' 
gamenamelen: equ $ - gamename 
timertag: db 'TIME:' 
timertaglen: equ $ - timertag 

; player pixel coordinates (18x12 ship resting above y = 176 ground line) 
playerX: dw 151 ; centered horizontally (151..168) 
playerY: dw 162 ; fixed vertical position (162..173) 
oldisr: dd 0 ; original int 9 vector 
oldtimer: dd 0 ; original int 8 vector 

; player blink , hearts & score 
playerblinkcount: dw 0 ; number of hide/show toggles left (6 = 3 full blinks) 
playerblinktick: dw 0 ; timer tick counter for ship blink speed 
playerblinkstate: dw 0 ; 0 means visible , 1 means hidden 
playerlives: dw 3 ; starting player hearts (3) 
score: dw 0 ; current player score (10 bottom row , 20 top row) 

; player bullet (2x6 pixels) 
bulletX: dw 0 
bulletY: dw 0 
bullettick: dw 0 
isbulletactive: dw 0 ; tweak: only 1 player bullet on screen at a time 

; enemy bomb (4x6 pixels) 
bombX: dw 0 
bombY: dw 0 
isbombactive: dw 0 
bombtick: dw 0 
bombtimertick: dw 0 ; counts up to 54 ticks (~3 seconds) 
bombcollisionflag: dw 0 ; 0 means no collision , 1 means collision 

; enemies (2 rows of 6 pixel-art 16x10 aliens ; -1 in X array means dead) 
enemyTopX: dw 72, 104, 136, 168, 200, 232 
enemynum: equ ( $ - enemyTopX ) / 2 
enemyBottomX: dw 72, 104, 136, 168, 200, 232 
enemyTopY: dw 32 ; shared y cord of top row 
enemyBottomY: dw 54 ; shared y cord of bottom row 
enemytick: dw 0 
random_seed: dw 0ACE1h 

; movement , timer & game state flags 
directionofmov: dw 1 ; 1 means right , 0 means left 
blinktick: dw 0 ; counts up to 36 ticks (~2 seconds) for blinking stars 
starredrawtick: dw 0 ; counts up to 91 ticks (~5 seconds) to redraw erased stars 
gametimetick: dw 0 ; counts up to 18 ticks (~1 second) for bottom gold timer 
gameseconds: dw 0 ; elapsed seconds (0..59) 
gameminutes: dw 0 ; elapsed minutes (0..99) 
hasesccome: dw 0 ; 1 means esc pressed in int 9 hook 
gamePaused: dw 0 ; 1 means paused (exit screen open) 
shouldexit: dw 0 ; 1 means user pressed Y on exit screen 
gameover: dw 0 ; 1 means game ended 
gamewon: dw 0 ; 1 means all enemies destroyed , 0 means lost 

; intro screen strings (sized cleanly for Mode 13h 40-column text grid) 
intro_title: db '=== BAJWA SHOOTER ===' 
intro_title_len: equ $ - intro_title 
intro_sub: db 'SPACE SHOOTER - COAL PROJECT' 
intro_sub_len: equ $ - intro_sub 
intro_memhdr: db 'Group Members:' 
intro_memhdr_len: equ $ - intro_memhdr 
intro_mem1: db '1. Yousaf Azam       (25L-2031)' 
intro_mem1_len: equ $ - intro_mem1 
intro_mem2: db '2. Muhammad Usman Farid Babar' 
intro_mem2_len: equ $ - intro_mem2 
intro_mem2_roll: db '   Roll No: 25L-2028' 
intro_mem2_roll_len: equ $ - intro_mem2_roll 
intro_sem: db 'Semester: Fall 2026' 
intro_sem_len: equ $ - intro_sem 
intro_ctrl1: db 'Left/Right: Move | Space: Fire' 
intro_ctrl1_len: equ $ - intro_ctrl1 
intro_ctrl2: db 'ESC: Pause / Exit' 
intro_ctrl2_len: equ $ - intro_ctrl2 
intro_score: db 'Top Row: 20 pts | Bot Row: 10 pts' 
intro_score_len: equ $ - intro_score 
intro_prompt: db 'Press any key to start...' 
intro_prompt_len: equ $ - intro_prompt 

; exit screen strings 
exit_msg: db 'Are you sure you want to exit the game?' 
exit_msg_len: equ $ - exit_msg 
exit_opt: db 'Press Y to Exit  |  Press N to Resume' 
exit_opt_len: equ $ - exit_opt 

; end screen strings 
end_win: db 'YOU WIN! ALL ENEMIES DESTROYED' 
end_win_len: equ $ - end_win 
end_lose: db 'GAME OVER' 
end_lose_len: equ $ - end_lose 
end_exit: db 'GAME EXITED' 
end_exit_len: equ $ - end_exit 
end_score_msg: db 'Final Score:' 
end_score_len: equ $ - end_score_msg 
end_time_msg: db 'Time Played:' 
end_time_len: equ $ - end_time_msg 
end_thanks: db 'Thanks for playing Bajwa Shooter!' 
end_thanks_len: equ $ - end_thanks 
end_prompt: db 'Press any key to exit to DOS...' 
end_prompt_len: equ $ - end_prompt 

; 5x7 pixel bitmap font for digits 0-9 and ':' (index 10) for ISR-safe direct VGA rendering 
font_digits:
db 0x0E, 0x11, 0x13, 0x15, 0x19, 0x11, 0x0E ; 0 
db 0x04, 0x0C, 0x04, 0x04, 0x04, 0x04, 0x0E ; 1 
db 0x0E, 0x11, 0x01, 0x06, 0x08, 0x10, 0x1F ; 2 
db 0x0E, 0x11, 0x01, 0x06, 0x01, 0x11, 0x0E ; 3 
db 0x02, 0x06, 0x0A, 0x12, 0x1F, 0x02, 0x02 ; 4 
db 0x1F, 0x10, 0x1E, 0x01, 0x01, 0x11, 0x0E ; 5 
db 0x06, 0x08, 0x10, 0x1E, 0x11, 0x11, 0x0E ; 6 
db 0x1F, 0x01, 0x02, 0x04, 0x08, 0x08, 0x08 ; 7 
db 0x0E, 0x11, 0x11, 0x0E, 0x11, 0x11, 0x0E ; 8 
db 0x0E, 0x11, 0x11, 0x0F, 0x01, 0x02, 0x0C ; 9 
db 0x00, 0x04, 0x04, 0x00, 0x04, 0x04, 0x00 ; : (index 10) 

; 7x7 red heart bitmap 
heart_sprite:
db 0x00, 0x0C, 0x0C, 0x00, 0x0C, 0x0C, 0x00 
db 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C 
db 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C 
db 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C 
db 0x00, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x00 
db 0x00, 0x00, 0x0C, 0x0C, 0x0C, 0x00, 0x00 
db 0x00, 0x00, 0x00, 0x0C, 0x00, 0x00, 0x00 

; 18x12 player starfighter bitmap (cyan hull , white core , yellow lasers/thrusters) 
player_sprite:
db 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x0F, 0x0F, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00 
db 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x0F, 0x0F, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00 
db 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x0B, 0x0F, 0x0F, 0x0B, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00 
db 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x0B, 0x0F, 0x0F, 0x0B, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00 
db 0x00, 0x00, 0x0E, 0x00, 0x00, 0x00, 0x0B, 0x0B, 0x0F, 0x0F, 0x0B, 0x0B, 0x00, 0x00, 0x00, 0x0E, 0x00, 0x00 
db 0x00, 0x00, 0x0E, 0x00, 0x00, 0x0B, 0x0B, 0x0B, 0x0F, 0x0F, 0x0B, 0x0B, 0x0B, 0x00, 0x00, 0x0E, 0x00, 0x00 
db 0x00, 0x00, 0x0B, 0x00, 0x0B, 0x0B, 0x0B, 0x0B, 0x0F, 0x0F, 0x0B, 0x0B, 0x0B, 0x0B, 0x00, 0x0B, 0x00, 0x00 
db 0x00, 0x00, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x00, 0x00 
db 0x00, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x0F, 0x0F, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x00 
db 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x0F, 0x0F, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B 
db 0x0B, 0x0B, 0x0B, 0x00, 0x00, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x0B, 0x00, 0x00, 0x0B, 0x0B, 0x0B 
db 0x00, 0x00, 0x0E, 0x00, 0x00, 0x00, 0x00, 0x0E, 0x00, 0x00, 0x0E, 0x00, 0x00, 0x00, 0x00, 0x0E, 0x00, 0x00 

; 16x10 top row alien bitmap (20 pts - crimson red with gold eyes) 
enemy_top_sprite:
db 0x00, 0x00, 0x0C, 0x0C, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x0C, 0x0C, 0x00, 0x00 
db 0x00, 0x00, 0x00, 0x0C, 0x0C, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x0C, 0x0C, 0x00, 0x00, 0x00 
db 0x00, 0x00, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x00, 0x00 
db 0x00, 0x0C, 0x0C, 0x0C, 0x0E, 0x0E, 0x0C, 0x0C, 0x0C, 0x0C, 0x0E, 0x0E, 0x0C, 0x0C, 0x0C, 0x00 
db 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C 
db 0x0C, 0x0C, 0x00, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x00, 0x0C, 0x0C 
db 0x0C, 0x0C, 0x00, 0x0C, 0x0C, 0x00, 0x00, 0x0E, 0x0E, 0x00, 0x00, 0x0C, 0x0C, 0x00, 0x0C, 0x0C 
db 0x00, 0x00, 0x00, 0x0C, 0x0C, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x0C, 0x0C, 0x00, 0x00, 0x00 
db 0x00, 0x00, 0x0C, 0x0C, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x0C, 0x0C, 0x00, 0x00 
db 0x00, 0x0C, 0x0C, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x0C, 0x0C, 0x00 

; 16x10 bottom row alien bitmap (10 pts - bright green with gold eyes) 
enemy_bot_sprite:
db 0x00, 0x00, 0x00, 0x00, 0x00, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x00, 0x00, 0x00, 0x00, 0x00 
db 0x00, 0x00, 0x00, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x00, 0x00, 0x00 
db 0x00, 0x00, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x00, 0x00 
db 0x00, 0x0A, 0x0A, 0x0A, 0x0E, 0x0E, 0x0A, 0x0A, 0x0A, 0x0A, 0x0E, 0x0E, 0x0A, 0x0A, 0x0A, 0x00 
db 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A 
db 0x00, 0x00, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x00, 0x00 
db 0x00, 0x0A, 0x0A, 0x0A, 0x00, 0x00, 0x0A, 0x0A, 0x0A, 0x0A, 0x00, 0x00, 0x0A, 0x0A, 0x0A, 0x00 
db 0x0A, 0x0A, 0x0A, 0x00, 0x00, 0x00, 0x0A, 0x0A, 0x0A, 0x0A, 0x00, 0x00, 0x00, 0x0A, 0x0A, 0x0A 
db 0x0A, 0x0A, 0x00, 0x00, 0x00, 0x00, 0x00, 0x0A, 0x0A, 0x00, 0x00, 0x00, 0x00, 0x00, 0x0A, 0x0A 
db 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x0A, 0x0A, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00 

; 2x6 player laser bolt bitmap 
bullet_sprite:
db 0x0E, 0x0E 
db 0x0F, 0x0F 
db 0x0F, 0x0F 
db 0x0F, 0x0F 
db 0x0B, 0x0B 
db 0x0B, 0x0B 

; 4x6 enemy bomb bitmap 
bomb_sprite:
db 0x00, 0x0C, 0x0C, 0x00 
db 0x0C, 0x0E, 0x0E, 0x0C 
db 0x0C, 0x0E, 0x0E, 0x0C 
db 0x00, 0x0C, 0x0C, 0x00 
db 0x00, 0x0E, 0x0E, 0x00 
db 0x00, 0x0C, 0x0C, 0x00 


; ---------------------------------------------------- vga mode & graphics primitives ----------------------------------------------------

init_vga_mode:
; switches display into VGA Mode 13h (320x200 pixels , 256 colors , linear video segment 0xA000)
; uses BIOS video service AH = 00h , AL = 13h via int 0x10
push ax 
pushf 

mov ax , 0x0013 ; mode 13h (320x200 256-color graphics) 
int 0x10 ; call bios video interrupt 

popf 
pop ax 
ret 


restore_text_mode:
; switches display back to standard 80x25 color text mode (mode 03h) before terminating
; ensures the DOSBox command prompt looks normal after our VGA game exits
push ax 
pushf 

mov ax , 0x0003 ; mode 03h (80x25 text mode) 
int 0x10 ; call bios video interrupt 

popf 
pop ax 
ret 


clrscreen:
; clears all 64000 pixels (32000 words) of VGA Mode 13h video memory at 0xA000 to black (0x0000)
; uses rep stosw in auto-increment mode for instant full-screen clear
push ax 
push cx 
push di 
push es 
pushf 

mov ax , 0xA000 
mov es , ax ; point es to VGA framebuffer segment 
xor di , di ; start at pixel (0 , 0) 
xor ax , ax ; color 0x00 (black) for both bytes 
mov cx , 32000 ; 320 * 200 = 64000 bytes = 32000 words 
cld 
rep stosw ; wipe entire VGA screen to black 

popf 
pop es 
pop di 
pop cx 
pop ax 
ret 


clear_rect:
; fills a rectangular pixel region (x , y , width , height) in VGA memory with a solid color byte
; used for erasing sprites , drawing horizontal border lines , and filling UI panel backgrounds
; +4 has color , +6 has height , +8 has width , +10 has y , +12 has x
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push di 
push es 
pushf 

mov ax , 0xA000 
mov es , ax ; point es to VGA video memory 
mov ax , [bp+10] ; y cord 
mov bx , 320 
mul bx ; ax = y * 320 
add ax , [bp+12] ; ax = y * 320 + x 
mov di , ax ; di points to top-left pixel of rectangle 

mov bx , [bp+6] ; height (number of pixel rows) 
mov dx , 320 
sub dx , [bp+8] ; row stride = 320 - width 
mov al , [bp+4] ; fill color byte 
cld 

clear_rect_row:
mov cx , [bp+8] ; width in pixels 
rep stosb ; fill one horizontal pixel row 
add di , dx ; advance di to start of next scanline 
dec bx ; decrement remaining rows 
jnz clear_rect_row 

popf 
pop es 
pop di 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 10 ; for 5 parameters (x , y , w , h , color) 


draw_sprite:
; blits a width x height byte bitmap from memory directly into VGA memory at (x , y)
; uses rep movsb per scanline and adds (320 - width) to di to step cleanly down each row
; +4 has sprite offset , +6 has height , +8 has width , +10 has y , +12 has x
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

mov ax , 0xA000 
mov es , ax ; point es to VGA framebuffer 
mov ax , [bp+10] ; y cord 
mov bx , 320 
mul bx ; ax = y * 320 
add ax , [bp+12] ; ax = y * 320 + x 
mov di , ax ; destination top-left pixel 

mov si , [bp+4] ; source sprite bitmap offset 
mov bx , [bp+6] ; height in rows 
mov dx , 320 
sub dx , [bp+8] ; stride to next scanline = 320 - width 
cld 

draw_sprite_row:
mov cx , [bp+8] ; width in pixels 
rep movsb ; copy one scanline of pixels to VGA memory 
add di , dx ; move di down to next row 
dec bx 
jnz draw_sprite_row 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 10 ; for 5 parameters (x , y , w , h , sprite_ptr) 


draw_panel:
; draws a solid-filled rectangular panel with a 2-pixel colored border on top , bottom , left , and right
; clears any stars behind the panel so intro , exit , and end screens stay crisp and readable
; +4 has fill color , +6 has border color , +8 has height , +10 has width , +12 has y , +14 has x
push bp 
mov bp , sp 
push ax 
push bx 
pushf 

; fill interior with background color 
push word [bp+14] ; x 
push word [bp+12] ; y 
push word [bp+10] ; width 
push word [bp+8] ; height 
push word [bp+4] ; fill color 
call clear_rect 

; top border (2 px thick) 
push word [bp+14] 
push word [bp+12] 
push word [bp+10] 
mov ax , 2 
push ax 
push word [bp+6] ; border color 
call clear_rect 

; bottom border (2 px thick) 
push word [bp+14] 
mov ax , [bp+12] 
add ax , [bp+8] 
sub ax , 2 ; y + height - 2 
push ax 
push word [bp+10] 
mov ax , 2 
push ax 
push word [bp+6] 
call clear_rect 

; left border (2 px thick) 
push word [bp+14] 
push word [bp+12] 
mov ax , 2 
push ax 
push word [bp+8] 
push word [bp+6] 
call clear_rect 

; right border (2 px thick) 
mov ax , [bp+14] 
add ax , [bp+10] 
sub ax , 2 ; x + width - 2 
push ax 
push word [bp+12] 
mov ax , 2 
push ax 
push word [bp+8] 
push word [bp+6] 
call clear_rect 

popf 
pop bx 
pop ax 
pop bp 
ret 12 ; for 6 parameters 


printstr_vga:
; prints a string on the 40x25 Mode 13h text grid using BIOS int 0x10 service 13h (from ch 8 ex 8.2)
; only called in main context (intro , init_game , exit , end screens) so BIOS calls stay ISR-safe
; +4 has length , +6 has string offset , +8 has VGA color , +10 has row (0..24) , +12 has col (0..39)
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push si 
push es 
pushf 

mov dl , [bp+12] ; text column (0..39) 
mov dh , [bp+10] ; text row (0..24) 
mov bl , [bp+8] ; VGA 256-color foreground index 
mov bh , 0 ; display page 0 
mov si , [bp+6] ; string offset 
mov cx , [bp+4] ; string length 

push bp ; save stack frame bp before loading string offset into bp 
push cs 
pop es ; es = segment of string 
mov bp , si ; es:bp points to string 
mov ax , 0x1300 ; service 13h , subservice 00h (leave cursor unchanged) 
int 0x10 ; call bios video service 
pop bp ; restore stack frame bp 

popf 
pop es 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 10 ; for 5 parameters 


draw_digit_vga:
; renders one 5x7 pixel digit ('0'-'9' or ':' at index 10) directly to VGA memory at (x , y)
; writes black (0x00) for clear bits and a 1-pixel right gap so updated HUD digits overwrite cleanly
; +4 has digit index (0..10) , +6 has color , +8 has y , +10 has x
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

mov ax , 0xA000 
mov es , ax ; point es to VGA video memory 
mov ax , [bp+8] ; y cord 
mov bx , 320 
mul bx ; ax = y * 320 
add ax , [bp+10] ; ax = y * 320 + x 
mov di , ax ; top-left pixel of digit 

mov ax , [bp+4] ; digit index (0..10) 
mov bx , 7 ; 7 bytes per glyph in font_digits 
mul bx 
mov si , font_digits 
add si , ax ; si points to glyph row 0 

mov bx , 7 ; 7 pixel rows tall 
digit_row_loop:
mov al , [si] ; load 5-bit row bitmap 
inc si 
mov dl , 0x10 ; start mask at bit 4 (leftmost pixel) 
mov cx , 5 ; 5 pixel columns wide 
digit_col_loop:
test al , dl ; check if this pixel bit is set (ch 4 bit testing) 
jz digit_pixel_off 
mov ah , [bp+6] ; foreground color 
mov [es:di] , ah ; draw lit pixel 
jmp digit_next_col 
digit_pixel_off:
mov byte [es:di] , 0x00 ; clear background pixel to black 
digit_next_col:
inc di ; next pixel column 
shr dl , 1 ; shift bit mask right 
loop digit_col_loop 

mov byte [es:di] , 0x00 ; 1-pixel black spacing between digits 
add di , 315 ; advance to start of next scanline (320 - 5) 
dec bx 
jnz digit_row_loop 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 8 ; for 4 parameters (x , y , color , digit) 


printnum_vga:
; prints an unsigned decimal number directly to VGA memory at (x , y) using draw_digit_vga
; divides by 10 and pushes remainders onto the stack so LIFO prints digits left-to-right (ch 6 ex 6.3)
; +4 has number , +6 has color , +8 has y , +10 has x
push bp 
mov bp , sp 
push ax 
push bx 
push cx 
push dx 
push di 
pushf 

mov ax , [bp+4] ; number to print 
mov bx , 10 ; decimal base 
mov cx , 0 ; digit counter 

vga_num_divloop:
xor dx , dx ; clear upper dividend before div 
div bx ; quotient in ax , remainder in dx 
push dx ; save digit on stack 
inc cx ; increment digit count 
cmp ax , 0 
jne vga_num_divloop 

mov di , [bp+10] ; starting x pixel position 
vga_num_printloop:
pop dx ; pop next digit (most significant first) 
push di ; x pos 
push word [bp+8] ; y pos 
push word [bp+6] ; color 
push dx ; digit (0..9) 
call draw_digit_vga 
add di , 6 ; move 6 pixels right for next digit 
loop vga_num_printloop 

popf 
pop di 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 8 ; for 4 parameters (x , y , color , num) 


save_exit_area:
; backs up the 56-scanline horizontal band (y = 72..127 , 8960 words) into exitbuf using rep movsw
; called before drawing exit_screen so pressing N restores the exact paused VGA frame
push ax 
push cx 
push si 
push di 
push ds 
push es 
pushf 

push cs 
pop es ; es points to our segment where exitbuf lives 
mov di , exitbuf ; destination buffer 
mov ax , 0xA000 
mov ds , ax ; ds points to VGA framebuffer 
mov si , 23040 ; starting pixel offset = 72 * 320 
mov cx , 8960 ; 56 rows * 320 bytes / 2 = 8960 words 
cld 
rep movsw ; copy band from VGA memory to exitbuf 

popf 
pop es 
pop ds 
pop di 
pop si 
pop cx 
pop ax 
ret 


restore_exit_area:
; copies the 8960 saved words from exitbuf back to VGA memory (y = 72..127) via rep movsw
; called when user presses N on exit_screen to resume gameplay without losing a single pixel
push ax 
push cx 
push si 
push di 
push ds 
push es 
pushf 

push cs 
pop ds ; ds points to our segment where exitbuf lives 
mov si , exitbuf ; source buffer 
mov ax , 0xA000 
mov es , ax ; es points to VGA framebuffer 
mov di , 23040 ; destination offset = 72 * 320 
mov cx , 8960 ; 8960 words 
cld 
rep movsw ; copy saved band back to VGA screen 

popf 
pop es 
pop ds 
pop di 
pop si 
pop cx 
pop ax 
ret 


; ---------------------------------------------------- background starfield , borders & hud ----------------------------------------------------

drawStarsnormal:
; draws 24 normal grey pixel stars at (starX , starY) directly into VGA memory
; calculates each pixel offset as y * 320 + x and writes dark grey (0x08)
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

mov bx , [bp+4] ; starY word array 
mov si , [bp+6] ; starX word array 
mov cx , normalstarlen ; 24 normal stars 
mov ax , 0xA000 
mov es , ax 

drawing_normal_star:
mov ax , [bx] ; load y cord 
mov dx , 320 
mul dx ; ax = y * 320 
add ax , [si] ; add x cord 
mov di , ax 
mov byte [es:di] , 0x08 ; dark grey star pixel 
add si , 2 ; next word x cord 
add bx , 2 ; next word y cord 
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
; draws 10 blinking pixel stars and saves their precomputed VGA offsets into blinkoffset
; storing offsets lets updateBlinkstars toggle brightness every 2 seconds without multiplying again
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

mov bx , [bp+4] ; blinkY array 
mov si , [bp+6] ; blinkX array 
mov cx , blinkstarlen ; 10 blinking stars 
mov ax , 0xA000 
mov es , ax 
xor di , di ; index into blinkoffset array 

drawing_blink_star:
mov ax , [bx] ; load y cord 
mov dx , 320 
mul dx ; ax = y * 320 
add ax , [si] ; add x cord 
mov [blinkoffset + di] , ax ; save offset for later blinking 
push di 
mov di , ax 
mov byte [es:di] , 0x08 ; initial dim grey star pixel 
pop di 
add di , 2 ; next offset slot 
add si , 2 ; next x cord 
add bx , 2 ; next y cord 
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
; draws 6 colored pixel stars using colorX , colorY , and colorAttr arrays
; computes y * 320 + x for each star and writes its matching VGA palette color byte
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

mov bx , [bp+4] ; colorY array 
mov si , [bp+6] ; colorX array 
mov di , [bp+8] ; colorAttr byte array 
mov cx , colorstarlen ; 6 colored stars 
mov ax , 0xA000 
mov es , ax 

drawing_color_star:
mov ax , [bx] ; load y cord 
mov dx , 320 
mul dx ; ax = y * 320 
add ax , [si] ; add x cord 
mov dx , ax ; save pixel offset in dx 
mov al , [di] ; load star color byte 
push di 
mov di , dx 
mov [es:di] , al ; plot colored star pixel 
pop di 
add di , 1 ; next color byte 
add si , 2 ; next x cord 
add bx , 2 ; next y cord 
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
; toggles all 10 blinking stars between bright white (0x0F) and dark grey (0x08) every 2 seconds
; checks that the pixel is black , grey , or white first so sprites passing over stars are never stained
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

mov si , [bp+4] ; point si to blinkoffset array 
mov ax , 0xA000 
mov es , ax 
mov cx , blinkstarlen ; 10 blinking stars 

cmp byte [blinkstate] , 1 ; 1 means currently bright , 0 means dim 
je blink_off 

blink_on:
mov di , [si] 
mov al , [es:di] ; read current pixel color 
cmp al , 0x08 ; dim star 
je set_star_bright 
cmp al , 0x00 ; empty black space (sprite passed over) 
jne skip_blink_on 
set_star_bright:
mov byte [es:di] , 0x0F ; make star bright white 
skip_blink_on:
add si , 2 
loop blink_on 
mov byte [blinkstate] , 1 ; mark state bright 
jmp blink_done 

blink_off:
mov di , [si] 
mov al , [es:di] ; read current pixel color 
cmp al , 0x0F ; bright star 
je set_star_dim 
cmp al , 0x00 ; empty black space 
jne skip_blink_off 
set_star_dim:
mov byte [es:di] , 0x08 ; make star dim grey 
skip_blink_off:
add si , 2 
loop blink_off 
mov byte [blinkstate] , 0 ; mark state dim 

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
; restores any normal , blinking , or colored star pixels erased when enemies , bullets , or bombs pass over
; called every ~5 seconds (91 timer ticks) and only writes if the target pixel is black (0x00)
push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

mov ax , 0xA000 
mov es , ax 

; 1. redraw erased normal grey stars 
mov si , starX 
mov bx , starY 
mov cx , normalstarlen 
redraw_normal_loop:
mov ax , [bx] 
mov dx , 320 
mul dx 
add ax , [si] 
mov di , ax 
cmp byte [es:di] , 0x00 ; only restore if pixel is currently black 
jne skip_redraw_normal 
mov byte [es:di] , 0x08 ; restore dark grey star 
skip_redraw_normal:
add si , 2 
add bx , 2 
loop redraw_normal_loop 

; 2. redraw erased blinking stars matching current blinkstate 
mov si , blinkoffset 
mov cx , blinkstarlen 
mov al , 0x08 ; default dim grey 
cmp byte [blinkstate] , 1 
jne redraw_blink_loop 
mov al , 0x0F ; bright white if blinkstate == 1 
redraw_blink_loop:
mov di , [si] 
cmp byte [es:di] , 0x00 ; only restore if pixel is black 
jne skip_redraw_blink 
mov [es:di] , al 
skip_redraw_blink:
add si , 2 
loop redraw_blink_loop 

; 3. redraw erased colored stars 
push bp ; save bp to walk colorAttr byte array 
mov si , colorX 
mov bx , colorY 
mov bp , colorAttr 
mov cx , colorstarlen 
redraw_color_loop:
mov ax , [bx] 
mov dx , 320 
mul dx 
add ax , [si] 
mov di , ax 
cmp byte [es:di] , 0x00 ; only restore if pixel is black 
jne skip_redraw_color 
mov al , [ds:bp] ; load star color (ds override bec bp defaults to ss) 
mov [es:di] , al 
skip_redraw_color:
add bp , 1 
add si , 2 
add bx , 2 
loop redraw_color_loop 
pop bp 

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
; draws the top play-area border line at y = 18..19 and the bottom ground line at y = 176..177
; both lines span all 320 pixels in dark grey (0x08) matching the project.asm layout
push ax 
pushf 

; top border below HUD (y = 18 , height = 2) 
mov ax , 0 
push ax 
mov ax , 18 
push ax 
mov ax , 320 
push ax 
mov ax , 2 
push ax 
mov ax , 0x08 ; dark grey 
push ax 
call clear_rect 

; bottom ground line under ship (y = 176 , height = 2) 
mov ax , 0 
push ax 
mov ax , 176 
push ax 
mov ax , 320 
push ax 
mov ax , 2 
push ax 
mov ax , 0x08 ; dark grey 
push ax 
call clear_rect 

popf 
pop ax 
ret 


draw_hud:
; draws static HUD labels on row 1 (SCORE: , BAJWA SHOOTER , LIVES:) and row 23 (TIME: in gold)
; called once during init_game before interrupts are hooked so BIOS int 0x10 is completely safe
push ax 
pushf 

; SCORE: at col 0 , row 1 (yellow) 
mov ax , 0 
push ax 
mov ax , 1 
push ax 
mov ax , 0x0E 
push ax 
mov ax , scoretag 
push ax 
mov ax , scoretaglen 
push ax 
call printstr_vga 

; BAJWA SHOOTER centered at col 13 , row 1 (magenta) 
mov ax , 13 
push ax 
mov ax , 1 
push ax 
mov ax , 0x0D 
push ax 
mov ax , gamename 
push ax 
mov ax , gamenamelen 
push ax 
call printstr_vga 

; LIVES: at col 29 , row 1 (cyan) 
mov ax , 29 
push ax 
mov ax , 1 
push ax 
mov ax , 0x0B 
push ax 
mov ax , lifetag 
push ax 
mov ax , lifetaglen 
push ax 
call printstr_vga 

; TIME: centered below ground line at col 14 , row 23 (gold) 
mov ax , 14 
push ax 
mov ax , 23 
push ax 
mov ax , 0x0E ; gold 
push ax 
mov ax , timertag 
push ax 
mov ax , timertaglen 
push ax 
call printstr_vga 

popf 
pop ax 
ret 


update_score_hud:
; clears the score digit area right after SCORE: (x = 50 , y = 8) and prints current score in gold
; uses direct VGA pixel font so it runs safely inside hardware timer interrupt
push ax 
pushf 

; clear up to 5 digits (30x7 pixels) to black 
mov ax , 50 
push ax 
mov ax , 8 
push ax 
mov ax , 30 
push ax 
mov ax , 7 
push ax 
mov ax , 0x00 
push ax 
call clear_rect 

; draw numeric score in bright yellow/gold 
mov ax , 50 
push ax 
mov ax , 8 
push ax 
mov ax , 0x0E 
push ax 
push word [score] 
call printnum_vga 

popf 
pop ax 
ret 


draw_game_timer:
; draws the gold elapsed clock (MM:SS) at (x = 156 , y = 184) right after 'TIME:' below the ground line
; splits minutes and seconds into tens (al) and ones (ah) via div 10 and renders directly to VGA memory
push ax 
push bx 
push dx 
pushf 

; draw tens and ones of minutes (MM) 
mov ax , [gameminutes] 
mov bl , 10 
div bl ; al = tens , ah = ones 
xor dx , dx 
mov dl , al ; tens digit 
push ax ; save ah (ones digit) 
mov ax , 156 ; x pos right after 'TIME:' 
push ax 
mov ax , 184 ; row 23 (y = 23 * 8) 
push ax 
mov ax , 0x0E ; gold 
push ax 
push dx 
call draw_digit_vga 

pop ax ; restore ah (ones digit) 
xor dx , dx 
mov dl , ah 
mov ax , 162 ; next digit (+6 px) 
push ax 
mov ax , 184 
push ax 
mov ax , 0x0E 
push ax 
push dx 
call draw_digit_vga 

; draw ':' separator (font index 10) 
mov ax , 168 
push ax 
mov ax , 184 
push ax 
mov ax , 0x0E 
push ax 
mov ax , 10 ; ':' glyph 
push ax 
call draw_digit_vga 

; draw tens and ones of seconds (SS) 
mov ax , [gameseconds] 
mov bl , 10 
div bl ; al = tens , ah = ones 
xor dx , dx 
mov dl , al 
push ax ; save ah 
mov ax , 174 
push ax 
mov ax , 184 
push ax 
mov ax , 0x0E 
push ax 
push dx 
call draw_digit_vga 

pop ax 
xor dx , dx 
mov dl , ah 
mov ax , 180 
push ax 
mov ax , 184 
push ax 
mov ax , 0x0E 
push ax 
push dx 
call draw_digit_vga 

popf 
pop dx 
pop bx 
pop ax 
ret 


draw_bg_theme:
; draws the shared VGA space background theme (black clear , top/bottom borders , stars , top title)
; reused across intro_screen and end_screen so every screen shares the same look
push ax 
pushf 

call clrscreen 
call draw_ground 

mov ax , starX 
push ax 
mov ax , starY 
push ax 
call drawStarsnormal 

mov ax , blinkX 
push ax 
mov ax , blinkY 
push ax 
call drawStarsblink 

mov ax , colorAttr 
push ax 
mov ax , colorX 
push ax 
mov ax , colorY 
push ax 
call drawStarscolor 

; top centered BAJWA SHOOTER title on row 1 
mov ax , 13 
push ax 
mov ax , 1 
push ax 
mov ax , 0x0D ; magenta 
push ax 
mov ax , gamename 
push ax 
mov ax , gamenamelen 
push ax 
call printstr_vga 

popf 
pop ax 
ret 


; ---------------------------------------------------- player , blinking & hearts ----------------------------------------------------

draw_player:
; draws the 18x12 pixel-art player starfighter at current (playerX , playerY)
; wraps draw_sprite so all callers stay clean and readable
push ax 
pushf 

push word [playerX] 
push word [playerY] 
mov ax , 18 ; width 
push ax 
mov ax , 12 ; height 
push ax 
mov ax , player_sprite 
push ax 
call draw_sprite 

popf 
pop ax 
ret 


remove_player:
; erases the 18x12 player ship area at current (playerX , playerY) by filling it with black (0x00)
; called before sliding left/right and during hit-blink hide frames
push ax 
pushf 

push word [playerX] 
push word [playerY] 
mov ax , 18 ; width 
push ax 
mov ax , 12 ; height 
push ax 
mov ax , 0x00 ; black 
push ax 
call clear_rect 

popf 
pop ax 
ret 


blink_player:
; alternates between remove_player and draw_player using playerblinkstate so the ship flashes on hit
; forces draw_player on the final toggle (count == 1) so moving mid-blink never leaves the ship invisible
push ax 
pushf 

cmp word [playerblinkcount] , 0 
je blink_player_done 

cmp word [playerblinkcount] , 1 ; always end visible on last toggle 
je show_player_now 

cmp word [playerblinkstate] , 1 ; 0 = visible rn , 1 = hidden rn 
je show_player_now 

hide_player_now:
call remove_player 
mov word [playerblinkstate] , 1 ; mark hidden 
jmp finish_blink_step 

show_player_now:
call draw_player 
mov word [playerblinkstate] , 0 ; mark visible 

finish_blink_step:
dec word [playerblinkcount] ; one blink toggle completed 

blink_player_done:
popf 
pop ax 
ret 


draw_hearts:
; draws the player's current lives as 7x7 red pixel hearts right after 'LIVES:' (x = 284 , 294 , 304)
; loops playerlives times advancing x by 10 pixels per heart
push ax 
push bx 
push cx 
pushf 

mov cx , [playerlives] 
cmp cx , 0 
je draw_hearts_done 

mov bx , 284 ; starting x cord for heart #1 
draw_hearts_loop:
push bx ; x pos 
mov ax , 8 ; y pos (row 1) 
push ax 
mov ax , 7 ; width 
push ax 
mov ax , 7 ; height 
push ax 
mov ax , heart_sprite 
push ax 
call draw_sprite 
add bx , 10 ; next heart 10 px right 
loop draw_hearts_loop 

draw_hearts_done:
popf 
pop cx 
pop bx 
pop ax 
ret 


drop_heart_player:
; deducts 1 life on bomb hit and erases the rightmost red heart at x = 284 + (playerlives * 10)
; triggers 3 ship blinks (6 toggles) if lives remain , otherwise sets gamewon = 0 and gameover = 1
push ax 
push bx 
push dx 
pushf 

cmp word [playerlives] , 0 ; safety check so lives never underflow 
je drop_heart_done 

dec word [playerlives] ; reduce lives (3->2 , 2->1 , 1->0) 

; erase rightmost heart: x = 284 + (playerlives * 10) 
mov ax , [playerlives] 
mov bx , 10 
mul bx 
add ax , 284 ; exact x cord of heart to clear 

push ax ; x 
mov ax , 8 ; y 
push ax 
mov ax , 7 ; width 
push ax 
mov ax , 7 ; height 
push ax 
mov ax , 0x00 ; black 
push ax 
call clear_rect 

cmp word [playerlives] , 0 ; check if out of lives 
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
pop dx 
pop bx 
pop ax 
ret 


; ---------------------------------------------------- enemies ----------------------------------------------------

draw_enemies:
; draws both rows of 6 pixel-art 16x10 aliens (crimson top row , green bottom row)
; skips any slot whose X value is -1 (already destroyed)
push ax 
push bx 
push cx 
pushf 

; top row enemies 
mov bx , enemyTopX 
mov cx , enemynum 
draw_top_enemies_loop:
mov ax , [bx] 
cmp ax , -1 ; dead enemy 
je skip_draw_top_enemy 
push ax ; x 
push word [enemyTopY] ; y 
mov ax , 16 ; width 
push ax 
mov ax , 10 ; height 
push ax 
mov ax , enemy_top_sprite 
push ax 
call draw_sprite 
skip_draw_top_enemy:
add bx , 2 
loop draw_top_enemies_loop 

; bottom row enemies 
mov bx , enemyBottomX 
mov cx , enemynum 
draw_bot_enemies_loop:
mov ax , [bx] 
cmp ax , -1 ; dead enemy 
je skip_draw_bot_enemy 
push ax ; x 
push word [enemyBottomY] ; y 
mov ax , 16 ; width 
push ax 
mov ax , 10 ; height 
push ax 
mov ax , enemy_bot_sprite 
push ax 
call draw_sprite 
skip_draw_bot_enemy:
add bx , 2 
loop draw_bot_enemies_loop 

popf 
pop cx 
pop bx 
pop ax 
ret 


remove_enemies:
; clears every alive 16x10 alien in both rows to black before shifting the formation
; skips dead slots (-1) so unnecessary clears are avoided
push ax 
push bx 
push cx 
pushf 

; clear top row 
mov bx , enemyTopX 
mov cx , enemynum 
rem_top_enemies_loop:
mov ax , [bx] 
cmp ax , -1 
je skip_rem_top_enemy 
push ax ; x 
push word [enemyTopY] ; y 
mov ax , 16 ; width 
push ax 
mov ax , 10 ; height 
push ax 
mov ax , 0x00 ; black 
push ax 
call clear_rect 
skip_rem_top_enemy:
add bx , 2 
loop rem_top_enemies_loop 

; clear bottom row 
mov bx , enemyBottomX 
mov cx , enemynum 
rem_bot_enemies_loop:
mov ax , [bx] 
cmp ax , -1 
je skip_rem_bot_enemy 
push ax ; x 
push word [enemyBottomY] ; y 
mov ax , 16 ; width 
push ax 
mov ax , 10 ; height 
push ax 
mov ax , 0x00 ; black 
push ax 
call clear_rect 
skip_rem_bot_enemy:
add bx , 2 
loop rem_bot_enemies_loop 

popf 
pop cx 
pop bx 
pop ax 
ret 


move_enemies:
; marches the alien formation 4 pixels sideways per step , dropping 8 pixels and reversing at screen edges
; finds rightmost alive X when moving right (edge >= 300) and leftmost alive X when moving left (edge <= 4)
push ax 
push bx 
push cx 
push dx 
push si 
pushf 

call remove_enemies ; erase all alive aliens at old positions 

cmp word [directionofmov] , 1 ; 1 = moving right , 0 = moving left 
je check_right_movement 
jmp check_left_movement 

check_right_movement:
; find max X across all alive enemies in both rows 
mov dx , 0 ; dx holds max X found so far 
mov si , enemyTopX 
mov cx , enemynum 
find_max_top:
mov ax , [si] 
cmp ax , -1 
je next_max_top 
cmp ax , dx 
jbe next_max_top 
mov dx , ax 
next_max_top:
add si , 2 
loop find_max_top 

mov si , enemyBottomX 
mov cx , enemynum 
find_max_bot:
mov ax , [si] 
cmp ax , -1 
je next_max_bot 
cmp ax , dx 
jbe next_max_bot 
mov dx , ax 
next_max_bot:
add si , 2 
loop find_max_bot 

cmp dx , 300 ; right edge reached (300 + 16 = 316) 
jae hit_right_edge 

; shift all alive enemies 4 px right 
mov si , enemyTopX 
mov cx , enemynum 
shift_right_top:
cmp word [si] , -1 
je next_sr_top 
add word [si] , 4 
next_sr_top:
add si , 2 
loop shift_right_top 

mov si , enemyBottomX 
mov cx , enemynum 
shift_right_bot:
cmp word [si] , -1 
je next_sr_bot 
add word [si] , 4 
next_sr_bot:
add si , 2 
loop shift_right_bot 
jmp finish_move_enemies 

hit_right_edge:
add word [enemyTopY] , 8 ; drop formation down 8 pixels 
add word [enemyBottomY] , 8 
mov word [directionofmov] , 0 ; reverse direction to left 
jmp finish_move_enemies 

check_left_movement:
; find min X across all alive enemies in both rows 
mov dx , 320 ; dx holds min X found so far 
mov si , enemyTopX 
mov cx , enemynum 
find_min_top:
mov ax , [si] 
cmp ax , -1 
je next_min_top 
cmp ax , dx 
jae next_min_top 
mov dx , ax 
next_min_top:
add si , 2 
loop find_min_top 

mov si , enemyBottomX 
mov cx , enemynum 
find_min_bot:
mov ax , [si] 
cmp ax , -1 
je next_min_bot 
cmp ax , dx 
jae next_min_bot 
mov dx , ax 
next_min_bot:
add si , 2 
loop find_min_bot 

cmp dx , 4 ; left edge reached 
jbe hit_left_edge 

; shift all alive enemies 4 px left 
mov si , enemyTopX 
mov cx , enemynum 
shift_left_top:
cmp word [si] , -1 
je next_sl_top 
sub word [si] , 4 
next_sl_top:
add si , 2 
loop shift_left_top 

mov si , enemyBottomX 
mov cx , enemynum 
shift_left_bot:
cmp word [si] , -1 
je next_sl_bot 
sub word [si] , 4 
next_sl_bot:
add si , 2 
loop shift_left_bot 
jmp finish_move_enemies 

hit_left_edge:
add word [enemyTopY] , 8 ; drop formation down 8 pixels 
add word [enemyBottomY] , 8 
mov word [directionofmov] , 1 ; reverse direction to right 

finish_move_enemies:
call draw_enemies ; redraw formation at new positions 

popf 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
ret 


; ---------------------------------------------------- collision detection ----------------------------------------------------

enemy_collision_detection:
; checks bounding-box overlap between the 2x6 player bullet and every alive 16x10 alien
; bottom row kill gives +10 pts , top row kill gives +20 pts , clears both sprites , and updates score HUD
push ax 
push bx 
push cx 
push si 
pushf 

; ----- 1. check bottom row (+10 pts) -----
mov si , enemyBottomX 
mov bx , [enemyBottomY] 
mov cx , enemynum 
check_bot_hit_loop:
mov ax , [si] ; enemy X 
cmp ax , -1 
je next_bot_hit 

; check X overlap: bulletX + 2 > enemyX AND bulletX < enemyX + 16 
mov ax , [bulletX] 
add ax , 2 
cmp ax , [si] 
jbe next_bot_hit 
mov ax , [si] 
add ax , 16 
cmp [bulletX] , ax 
jae next_bot_hit 

; check Y overlap: bulletY + 6 > enemyY AND bulletY < enemyY + 10 
mov ax , [bulletY] 
add ax , 6 
cmp ax , bx 
jbe next_bot_hit 
mov ax , bx 
add ax , 10 
cmp [bulletY] , ax 
jae next_bot_hit 

; hit bottom enemy! 
add word [score] , 10 ; tweak: bottom row worth 10 points 
jmp kill_hit_enemy 

next_bot_hit:
add si , 2 
loop check_bot_hit_loop 

; ----- 2. check top row (+20 pts) -----
mov si , enemyTopX 
mov bx , [enemyTopY] 
mov cx , enemynum 
check_top_hit_loop:
mov ax , [si] ; enemy X 
cmp ax , -1 
je next_top_hit 

; check X overlap 
mov ax , [bulletX] 
add ax , 2 
cmp ax , [si] 
jbe next_top_hit 
mov ax , [si] 
add ax , 16 
cmp [bulletX] , ax 
jae next_top_hit 

; check Y overlap 
mov ax , [bulletY] 
add ax , 6 
cmp ax , bx 
jbe next_top_hit 
mov ax , bx 
add ax , 10 
cmp [bulletY] , ax 
jae next_top_hit 

; hit top enemy! 
add word [score] , 20 ; tweak: top row worth 20 points 
jmp kill_hit_enemy 

next_top_hit:
add si , 2 
loop check_top_hit_loop 
jmp no_enemy_hit 

kill_hit_enemy:
; erase destroyed 16x10 alien at ([si] , bx) 
push word [si] ; enemy X 
push bx ; enemy Y 
mov ax , 16 
push ax 
mov ax , 10 
push ax 
mov ax , 0x00 ; black 
push ax 
call clear_rect 

mov word [si] , -1 ; mark enemy dead 
call remove_bullet ; erase bullet 
mov word [isbulletactive] , 0 ; player can fire again 
call update_score_hud ; refresh score on top HUD 

no_enemy_hit:
popf 
pop si 
pop cx 
pop bx 
pop ax 
ret 


player_enemy_collision:
; checks if all 12 aliens are destroyed (player wins) or if any alive alien reached the player ship's row
; sets gamewon = 1 on victory and gamewon = 0 on invasion loss , setting gameover = 1 in either case
push ax 
push cx 
push si 
pushf 

; check if any bottom-row enemy is still alive 
mov si , enemyBottomX 
mov cx , enemynum 
check_bot_alive:
cmp word [si] , -1 
jne bot_row_has_alive 
add si , 2 
loop check_bot_alive 
jmp check_top_alive_start 

bot_row_has_alive:
mov ax , [enemyBottomY] 
add ax , 10 ; bottom edge of bottom-row enemies 
cmp ax , [playerY] ; reached ship's row (y = 162) 
jae invasion_loss 
jmp pe_collision_done 

check_top_alive_start:
mov si , enemyTopX 
mov cx , enemynum 
check_top_alive:
cmp word [si] , -1 
jne top_row_has_alive 
add si , 2 
loop check_top_alive 

; all 12 enemies are dead -> victory! 
mov word [gamewon] , 1 
mov word [gameover] , 1 
jmp pe_collision_done 

top_row_has_alive:
mov ax , [enemyTopY] 
add ax , 10 ; bottom edge of top-row enemies 
cmp ax , [playerY] ; reached ship's row 
jae invasion_loss 
jmp pe_collision_done 

invasion_loss:
mov word [gamewon] , 0 
mov word [gameover] , 1 

pe_collision_done:
popf 
pop si 
pop cx 
pop ax 
ret 


; ---------------------------------------------------- bomb & LCG random ----------------------------------------------------

draw_bomb:
; spawns a 4x6 enemy bomb right below the center of the firing alien at (enemyX + 6 , enemyY + 10)
; sets isbombactive = 1 , saves bombX/bombY , and draws bomb_sprite
; +4 has enemyY , +6 has enemyX
push bp 
mov bp , sp 
push ax 
pushf 

mov word [isbombactive] , 1 
mov ax , [bp+6] ; enemy X 
add ax , 6 ; center 4px bomb under 16px enemy 
mov [bombX] , ax 
mov ax , [bp+4] ; enemy Y 
add ax , 10 ; directly below 10px tall enemy 
mov [bombY] , ax 

push word [bombX] 
push word [bombY] 
mov ax , 4 ; width 
push ax 
mov ax , 6 ; height 
push ax 
mov ax , bomb_sprite 
push ax 
call draw_sprite 

popf 
pop ax 
pop bp 
ret 4 ; for enemyX and enemyY 


remove_bomb:
; erases the 4x6 enemy bomb at current (bombX , bombY) with black (0x00)
push ax 
pushf 

push word [bombX] 
push word [bombY] 
mov ax , 4 
push ax 
mov ax , 6 
push ax 
mov ax , 0x00 
push ax 
call clear_rect 

popf 
pop ax 
ret 


bomb_collision:
; checks full AABB overlap between the 4x6 bomb and the 18x12 player ship (handles both top and sideways hits)
; sets bombcollisionflag = 1 and calls drop_heart_player when an overlap is detected
push ax 
pushf 

; bombX + 4 > playerX 
mov ax , [bombX] 
add ax , 4 
cmp ax , [playerX] 
jbe no_bomb_hit 

; bombX < playerX + 18 
mov ax , [playerX] 
add ax , 18 
cmp [bombX] , ax 
jae no_bomb_hit 

; bombY + 6 > playerY 
mov ax , [bombY] 
add ax , 6 
cmp ax , [playerY] 
jbe no_bomb_hit 

; bombY < playerY + 12 
mov ax , [playerY] 
add ax , 12 
cmp [bombY] , ax 
jae no_bomb_hit 

; collision detected! 
mov word [bombcollisionflag] , 1 
call drop_heart_player ; remove 1 heart , blink ship , check gameover 

no_bomb_hit:
popf 
pop ax 
ret 


move_bomb:
; clears the old bomb , advances bombY down 4 pixels , and checks collision with player or ground (y = 176)
; deactivates the bomb if it hits the ship or reaches the ground line
push ax 
pushf 

call remove_bomb ; clear old bomb 
add word [bombY] , 4 ; drop bomb down 4 pixels 

call bomb_collision ; check vertical collision with ship 
cmp word [bombcollisionflag] , 1 
je bomb_end_life 

mov ax , [bombY] 
add ax , 6 ; bottom edge of bomb 
cmp ax , 176 ; ground line at y = 176 
jae bomb_end_life 

; draw bomb at new loc 
push word [bombX] 
push word [bombY] 
mov ax , 4 
push ax 
mov ax , 6 
push ax 
mov ax , bomb_sprite 
push ax 
call draw_sprite 
jmp move_bomb_done 

bomb_end_life:
mov word [isbombactive] , 0 
mov word [bombcollisionflag] , 0 

move_bomb_done:
popf 
pop ax 
ret 


drop_bomb:
; picks a random alive enemy from the bottom-most row using generate_random (LCG) and drops a bomb
; scans up to 6 slots wrapping around bottom row first , then top row if bottom row is completely cleared
push ax 
push bx 
push cx 
push dx 
push di 
pushf 

; try bottom row first 
mov bx , enemyBottomX 
call generate_random ; dx = random index 0..5 
mov cx , enemynum 
scan_bot_bomb:
mov di , dx 
shl di , 1 ; index * 2 for word array 
mov ax , [bx + di] 
cmp ax , -1 
jne shoot_from_bot 
inc dx 
cmp dx , enemynum 
jb next_bot_bomb 
xor dx , dx ; wrap to 0 
next_bot_bomb:
loop scan_bot_bomb 

; bottom row all dead -> scan top row 
mov bx , enemyTopX 
call generate_random 
mov cx , enemynum 
scan_top_bomb:
mov di , dx 
shl di , 1 
mov ax , [bx + di] 
cmp ax , -1 
jne shoot_from_top 
inc dx 
cmp dx , enemynum 
jb next_top_bomb 
xor dx , dx 
next_top_bomb:
loop scan_top_bomb 
jmp drop_bomb_done ; no alive enemies 

shoot_from_bot:
push ax ; enemy X 
push word [enemyBottomY] ; enemy Y 
call draw_bomb 
jmp drop_bomb_done 

shoot_from_top:
push ax ; enemy X 
push word [enemyTopY] ; enemy Y 
call draw_bomb 

drop_bomb_done:
popf 
pop di 
pop dx 
pop cx 
pop bx 
pop ax 
ret 


generate_random:
; LCG (Linear Congruential Generator): Xn+1 = (25173 * Xn + 13849) % 65536
; updates random_seed and returns a pseudo-random enemy index (0 to 5) in DX
push bx 
push ax 

mov ax , [random_seed] 
mov bx , 25173 
mul bx 
add ax , 13849 
mov [random_seed] , ax 

xor dx , dx 
mov bx , 6 ; range 0..5 
div bx ; remainder in dx 

pop ax 
pop bx 
ret 


; ---------------------------------------------------- bullets ----------------------------------------------------

draw_bullet:
; spawns the 2x6 player laser bolt right above the center nose of the ship (playerX + 8 , playerY - 6)
; saves bulletX/bulletY and draws bullet_sprite directly to VGA memory
push ax 
pushf 

mov ax , [playerX] 
add ax , 8 ; center of 18px ship 
mov [bulletX] , ax 
mov ax , [playerY] 
sub ax , 6 ; right above ship tip 
mov [bulletY] , ax 

push word [bulletX] 
push word [bulletY] 
mov ax , 2 
push ax 
mov ax , 6 
push ax 
mov ax , bullet_sprite 
push ax 
call draw_sprite 

popf 
pop ax 
ret 


remove_bullet:
; erases the 2x6 player laser bolt at current (bulletX , bulletY) with black (0x00)
push ax 
pushf 

push word [bulletX] 
push word [bulletY] 
mov ax , 2 
push ax 
mov ax , 6 
push ax 
mov ax , 0x00 
push ax 
call clear_rect 

popf 
pop ax 
ret 


move_bullet:
; clears previous bullet and moves it up 6 pixels while ending cleanly below the y = 18..19 top border
; once bulletY < 26 it erases the bullet and resets isbulletactive = 0 so the HUD stays untouched
push ax 
pushf 

call remove_bullet ; clear previous bullet loc 

cmp word [bulletY] , 26 ; next step (-6) would cross y = 20 into top border / HUD 
jb bullet_end_top 

sub word [bulletY] , 6 ; move bullet up 6 pixels 
push word [bulletX] 
push word [bulletY] 
mov ax , 2 
push ax 
mov ax , 6 
push ax 
mov ax , bullet_sprite 
push ax 
call draw_sprite 
jmp move_bullet_done 

bullet_end_top:
mov word [isbulletactive] , 0 ; bullet ended so player can fire again 

move_bullet_done:
popf 
pop ax 
ret 


; ---------------------------------------------------- phase 3 common screens ----------------------------------------------------

intro_screen:
; displays game name , group members , roll nos , Fall 2026 , controls , and row scoring inside a VGA panel
; reuses the starfield and border theme and waits for any keystroke via BIOS int 0x16
push ax 
pushf 

call draw_bg_theme ; draw starfield , borders , and top title 

; cyan-bordered black panel (x = 8 , y = 26 , w = 304 , h = 146) 
mov ax , 8 
push ax 
mov ax , 26 
push ax 
mov ax , 304 
push ax 
mov ax , 146 
push ax 
mov ax , 0x0B ; cyan border 
push ax 
mov ax , 0x00 ; black fill 
push ax 
call draw_panel 

; title 
mov ax , 9 ; col 
push ax 
mov ax , 4 ; row 
push ax 
mov ax , 0x0D ; magenta 
push ax 
mov ax , intro_title 
push ax 
mov ax , intro_title_len 
push ax 
call printstr_vga 

; subtitle 
mov ax , 6 
push ax 
mov ax , 5 
push ax 
mov ax , 0x0B ; cyan 
push ax 
mov ax , intro_sub 
push ax 
mov ax , intro_sub_len 
push ax 
call printstr_vga 

; group members header 
mov ax , 3 
push ax 
mov ax , 7 
push ax 
mov ax , 0x0E ; yellow 
push ax 
mov ax , intro_memhdr 
push ax 
mov ax , intro_memhdr_len 
push ax 
call printstr_vga 

; member 1 
mov ax , 3 
push ax 
mov ax , 8 
push ax 
mov ax , 0x0F ; white 
push ax 
mov ax , intro_mem1 
push ax 
mov ax , intro_mem1_len 
push ax 
call printstr_vga 

; member 2 name 
mov ax , 3 
push ax 
mov ax , 9 
push ax 
mov ax , 0x0F ; white 
push ax 
mov ax , intro_mem2 
push ax 
mov ax , intro_mem2_len 
push ax 
call printstr_vga 

; member 2 roll number 
mov ax , 3 
push ax 
mov ax , 10 
push ax 
mov ax , 0x0F ; white 
push ax 
mov ax , intro_mem2_roll 
push ax 
mov ax , intro_mem2_roll_len 
push ax 
call printstr_vga 

; semester (Fall 2026) 
mov ax , 10 
push ax 
mov ax , 12 
push ax 
mov ax , 0x0E ; yellow 
push ax 
mov ax , intro_sem 
push ax 
mov ax , intro_sem_len 
push ax 
call printstr_vga 

; controls line 1 
mov ax , 5 
push ax 
mov ax , 14 
push ax 
mov ax , 0x07 ; light grey 
push ax 
mov ax , intro_ctrl1 
push ax 
mov ax , intro_ctrl1_len 
push ax 
call printstr_vga 

; controls line 2 
mov ax , 11 
push ax 
mov ax , 15 
push ax 
mov ax , 0x07 ; light grey 
push ax 
mov ax , intro_ctrl2 
push ax 
mov ax , intro_ctrl2_len 
push ax 
call printstr_vga 

; row scoring rule (top 20 pts , bottom 10 pts) 
mov ax , 3 
push ax 
mov ax , 17 
push ax 
mov ax , 0x0B ; cyan 
push ax 
mov ax , intro_score 
push ax 
mov ax , intro_score_len 
push ax 
call printstr_vga 

; start prompt 
mov ax , 7 
push ax 
mov ax , 19 
push ax 
mov ax , 0x0A ; bright green 
push ax 
mov ax , intro_prompt 
push ax 
mov ax , intro_prompt_len 
push ax 
call printstr_vga 

mov ah , 0 ; bios keyboard service 0 - wait for any key 
int 0x16 

popf 
pop ax 
ret 


exit_screen:
; triggered when ESC is pressed in movementisr (game is already paused and int 9 is chaining to BIOS)
; backs up the center VGA band , draws blue confirmation banner , and reads Y/N using int 0x16
; Y sets shouldexit = 1 to show final score and exit , N restores the saved band and resumes gameplay
push ax 
pushf 

call save_exit_area ; backup scanlines y = 72..127 into exitbuf 

; fill full-width blue dialog band (x = 0 , y = 72 , w = 320 , h = 56) 
mov ax , 0 
push ax 
mov ax , 72 
push ax 
mov ax , 320 
push ax 
mov ax , 56 
push ax 
mov ax , 0x01 ; blue fill 
push ax 
call clear_rect 

; cyan top border of dialog band (y = 72..73) 
mov ax , 0 
push ax 
mov ax , 72 
push ax 
mov ax , 320 
push ax 
mov ax , 2 
push ax 
mov ax , 0x0B ; bright cyan 
push ax 
call clear_rect 

; cyan bottom border of dialog band (y = 126..127) 
mov ax , 0 
push ax 
mov ax , 126 
push ax 
mov ax , 320 
push ax 
mov ax , 2 
push ax 
mov ax , 0x0B ; bright cyan 
push ax 
call clear_rect 

; print exact exit question at col 0 , row 11 (39 chars fits cleanly in 40 cols) 
mov ax , 0 
push ax 
mov ax , 11 
push ax 
mov ax , 0x0E ; bright yellow text over blue band 
push ax 
mov ax , exit_msg 
push ax 
mov ax , exit_msg_len 
push ax 
call printstr_vga 

; print Y / N options at col 1 , row 13 
mov ax , 1 
push ax 
mov ax , 13 
push ax 
mov ax , 0x0F ; bright white text over blue band 
push ax 
mov ax , exit_opt 
push ax 
mov ax , exit_opt_len 
push ax 
call printstr_vga 

wait_exit_answer:
mov ah , 0 ; bios keyboard service 0 - get keystroke 
int 0x16 ; read Y/N via software interrupt 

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
mov word [shouldexit] , 1 ; exit game_loop to display final score on end_screen 
jmp exit_screen_done 

confirm_exit_no:
call restore_exit_area ; restore exact paused VGA pixels 
mov word [hasesccome] , 0 ; clear esc flag 
mov word [gamePaused] , 0 ; resume timer and keyboard hook 

exit_screen_done:
popf 
pop ax 
ret 


end_screen:
; shows win , game over , or game exited banner along with final score and elapsed time before exit
; reuses the VGA space theme , waits for any key via int 0x16 , then clears the screen cleanly
push ax 
push bx 
push dx 
pushf 

call draw_bg_theme ; draw same starfield and border theme 

; cyan-bordered black end panel (x = 16 , y = 40 , w = 288 , h = 112) 
mov ax , 16 
push ax 
mov ax , 40 
push ax 
mov ax , 288 
push ax 
mov ax , 112 
push ax 
mov ax , 0x0B ; cyan border 
push ax 
mov ax , 0x00 ; black fill 
push ax 
call draw_panel 

cmp word [shouldexit] , 1 ; user pressed Y on exit screen 
je show_exited_banner 

cmp word [gamewon] , 1 ; all enemies destroyed 
je show_win_banner 

; lost (0 lives or enemies reached ship) 
mov ax , 15 ; col 
push ax 
mov ax , 7 ; row 
push ax 
mov ax , 0x0C ; red 
push ax 
mov ax , end_lose 
push ax 
mov ax , end_lose_len 
push ax 
call printstr_vga 
jmp show_final_stats 

show_win_banner:
mov ax , 5 
push ax 
mov ax , 7 
push ax 
mov ax , 0x0A ; bright green 
push ax 
mov ax , end_win 
push ax 
mov ax , end_win_len 
push ax 
call printstr_vga 
jmp show_final_stats 

show_exited_banner:
mov ax , 14 
push ax 
mov ax , 7 
push ax 
mov ax , 0x0B ; cyan 
push ax 
mov ax , end_exit 
push ax 
mov ax , end_exit_len 
push ax 
call printstr_vga 

show_final_stats:
; Final Score: label at col 10 , row 10 
mov ax , 10 
push ax 
mov ax , 10 
push ax 
mov ax , 0x0E ; gold 
push ax 
mov ax , end_score_msg 
push ax 
mov ax , end_score_len 
push ax 
call printstr_vga 

; numeric final score at x = 184 , y = 80 
mov ax , 184 
push ax 
mov ax , 80 
push ax 
mov ax , 0x0F ; white 
push ax 
push word [score] 
call printnum_vga 

; Time Played: label at col 10 , row 12 
mov ax , 10 
push ax 
mov ax , 12 
push ax 
mov ax , 0x0E ; gold 
push ax 
mov ax , end_time_msg 
push ax 
mov ax , end_time_len 
push ax 
call printstr_vga 

; elapsed MM:SS at x = 184 , y = 96 
mov ax , [gameminutes] 
mov bl , 10 
div bl 
xor dx , dx 
mov dl , al 
push ax 
mov ax , 184 
push ax 
mov ax , 96 
push ax 
mov ax , 0x0F 
push ax 
push dx 
call draw_digit_vga 

pop ax 
xor dx , dx 
mov dl , ah 
mov ax , 190 
push ax 
mov ax , 96 
push ax 
mov ax , 0x0F 
push ax 
push dx 
call draw_digit_vga 

mov ax , 196 
push ax 
mov ax , 96 
push ax 
mov ax , 0x0F 
push ax 
mov ax , 10 ; ':' 
push ax 
call draw_digit_vga 

mov ax , [gameseconds] 
mov bl , 10 
div bl 
xor dx , dx 
mov dl , al 
push ax 
mov ax , 202 
push ax 
mov ax , 96 
push ax 
mov ax , 0x0F 
push ax 
push dx 
call draw_digit_vga 

pop ax 
xor dx , dx 
mov dl , ah 
mov ax , 208 
push ax 
mov ax , 96 
push ax 
mov ax , 0x0F 
push ax 
push dx 
call draw_digit_vga 

; closing message 
mov ax , 3 
push ax 
mov ax , 14 
push ax 
mov ax , 0x0D ; magenta 
push ax 
mov ax , end_thanks 
push ax 
mov ax , end_thanks_len 
push ax 
call printstr_vga 

; exit prompt 
mov ax , 4 
push ax 
mov ax , 16 
push ax 
mov ax , 0x07 ; light grey 
push ax 
mov ax , end_prompt 
push ax 
mov ax , end_prompt_len 
push ax 
call printstr_vga 

mov ah , 0 ; bios keyboard service 0 - wait for any key 
int 0x16 

call clrscreen 

popf 
pop dx 
pop bx 
pop ax 
ret 


; ---------------------------------------------------- phase 3 isrs (int 8 & int 9) ----------------------------------------------------

bullettimerisr:
; timer hardware isr (int 8 , ~18.2 ticks/sec) driving enemies , ship blink , bullet , bombs , stars , and clock
; blinks stars every 2 sec (36 ticks) , redraws erased stars every 5 sec (91 ticks) , updates gold clock every 1 sec
; freezes completely when gamePaused = 1 or gameover = 1 and chains to oldtimer
push ax 
push ds 
push cs 
pop ds ; point ds to our segment 

cmp word [cs:gamePaused] , 1 
jne timer_check_gameover 
jmp bulletintdone 

timer_check_gameover:
cmp word [cs:gameover] , 1 
jne bulletisrtaskperform 
jmp bulletintdone 

bulletisrtaskperform:
; ----- 1. enemy formation movement -----
inc word [cs:enemytick] 
cmp word [cs:enemytick] , 3 ; enemy movement speed 
je do_enemy_move 
jmp checkblinksection 

do_enemy_move:
mov word [cs:enemytick] , 0 
call move_enemies 
call player_enemy_collision 
cmp word [cs:gameover] , 1 
jne checkblinksection 
jmp bulletintdone 

; ----- 2. player hit blink -----
checkblinksection:
cmp word [cs:playerblinkcount] , 0 
jne do_player_blink_tick 
jmp checkbulletsection 

do_player_blink_tick:
inc word [cs:playerblinktick] 
cmp word [cs:playerblinktick] , 2 ; toggle every 2 ticks (~110 ms) 
je do_player_blink 
jmp checkbulletsection 

do_player_blink:
mov word [cs:playerblinktick] , 0 
call blink_player 

; ----- 3. player bullet movement & enemy hit -----
checkbulletsection:
cmp word [cs:isbulletactive] , 1 
je do_bullet_tick 
jmp bombtimerarea 

do_bullet_tick:
inc word [cs:bullettick] 
cmp word [cs:bullettick] , 1 
je do_bullet_move 
jmp bombtimerarea 

do_bullet_move:
mov word [cs:bullettick] , 0 
call move_bullet 
cmp word [cs:isbulletactive] , 1 ; skip hit check if bullet just hit top border 
je do_bullet_hit_check 
jmp bombtimerarea 

do_bullet_hit_check:
call enemy_collision_detection 

; ----- 4. enemy bomb spawn every ~3 seconds (54 ticks) -----
bombtimerarea:
inc word [cs:bombtimertick] 
cmp word [cs:bombtimertick] , 54 ; ~3 seconds at 18.2 Hz 
je do_bomb_spawn_check 
jmp check_bomb_movement 

do_bomb_spawn_check:
mov word [cs:bombtimertick] , 0 
cmp word [cs:isbombactive] , 1 ; dont spawn if a bomb is already falling 
jne do_bomb_spawn 
jmp check_bomb_movement 

do_bomb_spawn:
call drop_bomb 

; ----- 5. active bomb movement -----
check_bomb_movement:
cmp word [cs:isbombactive] , 1 
je do_bomb_tick 
jmp check_star_blink 

do_bomb_tick:
inc word [cs:bombtick] 
cmp word [cs:bombtick] , 2 ; bomb falling speed 
je do_bomb_move 
jmp check_star_blink 

do_bomb_move:
mov word [cs:bombtick] , 0 
call move_bomb 

; ----- 6. background stars blinking continuously every ~2 seconds (36 ticks) -----
check_star_blink:
inc word [cs:blinktick] 
cmp word [cs:blinktick] , 36 ; ~2 seconds 
jae do_star_blink 
jmp check_star_redraw 

do_star_blink:
mov word [cs:blinktick] , 0 
mov ax , blinkoffset 
push ax 
call updateBlinkstars 

; ----- 7. redraw all erased stars every ~5 seconds (91 ticks) -----
check_star_redraw:
inc word [cs:starredrawtick] 
cmp word [cs:starredrawtick] , 91 ; ~5 seconds 
jae do_star_redraw 
jmp check_game_clock 

do_star_redraw:
mov word [cs:starredrawtick] , 0 
call redraw_all_stars 

; ----- 8. update gold elapsed timer every ~1 second (18 ticks) -----
check_game_clock:
inc word [cs:gametimetick] 
cmp word [cs:gametimetick] , 18 ; ~1 second 
jae do_clock_tick 
jmp bulletintdone 

do_clock_tick:
mov word [cs:gametimetick] , 0 
inc word [cs:gameseconds] 
cmp word [cs:gameseconds] , 60 
jb update_clock_display 

mov word [cs:gameseconds] , 0 
cmp word [cs:gameminutes] , 99 
jae update_clock_display 
inc word [cs:gameminutes] 

update_clock_display:
call draw_game_timer 

bulletintdone:
pop ds 
pop ax 
jmp far [cs:oldtimer] ; chain to original bios timer isr (sends EOI) 


movementisr:
; keyboard hardware isr (int 9) reading scan codes from port 0x60 for Left , Right , Space , and ESC
; checks bomb_collision immediately after sideways moves so sliding into a bomb registers right away
; chains straight to oldisr when paused or gameover so BIOS int 0x16 reads Y/N cleanly
push ax 
push ds 
push cs 
pop ds ; point ds to our segment during int 9 

cmp word [cs:gamePaused] , 1 
jne kb_check_gameover 
jmp kb_chain_old 

kb_check_gameover:
cmp word [cs:gameover] , 1 
jne performtask 
jmp kb_chain_old 

performtask:
in al , 0x60 ; read scan code from keyboard port 

cmp al , 0x4B ; left arrow 
jne kb_check_right 
jmp moveLeft 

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
cmp word [cs:isbulletactive] , 1 ; tweak: only 1 player bullet on screen at a time 
jne nobulletrn 
jmp kb_done 

nobulletrn:
mov word [cs:isbulletactive] , 1 
call draw_bullet 
jmp kb_done 

moveLeft:
cmp word [cs:playerX] , 6 ; left play boundary 
jae do_moveLeft 
jmp kb_done 

do_moveLeft:
call remove_player 
sub word [cs:playerX] , 6 ; slide 6 pixels left 
call draw_player 
mov word [cs:playerblinkstate] , 0 ; ship is visible now 
jmp kb_check_sideways_bomb 

moveRight:
cmp word [cs:playerX] , 296 ; right play boundary (296 + 18 = 314) 
jbe do_moveRight 
jmp kb_done 

do_moveRight:
call remove_player 
add word [cs:playerX] , 6 ; slide 6 pixels right 
call draw_player 
mov word [cs:playerblinkstate] , 0 ; ship is visible now 

kb_check_sideways_bomb:
cmp word [cs:isbombactive] , 1 ; check if a bomb is currently falling 
jne kb_done 
call bomb_collision ; check full 18x12 ship box against bomb 
cmp word [cs:bombcollisionflag] , 1 
jne kb_done 
call remove_bomb ; wipe any bomb pixels sticking out beside ship 
call draw_player ; redraw clean intact ship before blink starts 
mov word [cs:isbombactive] , 0 ; deactivate bomb so it cant double-hit 
mov word [cs:bombcollisionflag] , 0 ; reset flag 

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
; draws the complete VGA gameplay screen after intro_screen finishes
; initializes HUD , score , 3 pixel hearts , borders , gold bottom timer , starfield , ship , and 12 aliens
push ax 
pushf 

call clrscreen 
call draw_hud 
call update_score_hud 
call draw_hearts 
call draw_ground 
call draw_game_timer 

mov ax , starX 
push ax 
mov ax , starY 
push ax 
call drawStarsnormal 

mov ax , blinkX 
push ax 
mov ax , blinkY 
push ax 
call drawStarsblink 

mov ax , colorAttr 
push ax 
mov ax , colorX 
push ax 
mov ax , colorY 
push ax 
call drawStarscolor 

call draw_player 
call draw_enemies 

popf 
pop ax 
ret 


hook_interrupts:
; saves the original int 8 and int 9 IVT vectors into oldtimer and oldisr for clean exit later
; disables interrupts with cli while installing our custom handlers , then re-enables with sti
push ax 
push es 
pushf 

xor ax , ax 
mov es , ax ; point es to IVT base 

mov ax , [es:9*4] 
mov [oldisr] , ax 
mov ax , [es:9*4+2] 
mov [oldisr+2] , ax 

mov ax , [es:8*4] 
mov [oldtimer] , ax 
mov ax , [es:8*4+2] 
mov [oldtimer+2] , ax 

cli 
mov word [es:9*4] , movementisr 
mov [es:9*4+2] , cs 
mov word [es:8*4] , bullettimerisr 
mov [es:8*4+2] , cs 
sti 

popf 
pop es 
pop ax 
ret 


unhook_interrupts:
; restores the original bios int 8 and int 9 vectors back into the IVT inside a cli/sti block
; ensures the DOSBox command prompt and other programs run normally after termination
push ax 
push es 
pushf 

xor ax , ax 
mov es , ax ; point es to IVT base 

cli 
mov ax , [oldisr] 
mov [es:9*4] , ax 
mov ax , [oldisr+2] 
mov [es:9*4+2] , ax 

mov ax , [oldtimer] 
mov [es:8*4] , ax 
mov ax , [oldtimer+2] 
mov [es:8*4+2] , ax 
sti 

popf 
pop es 
pop ax 
ret 


game_loop:
; polls hasesccome and gameover flags while gameplay executes inside hooked int 8 and int 9 handlers
; launches exit_screen from main context (never inside an ISR) so BIOS int 0x16 reads Y/N safely
push ax 
pushf 

infloop:
cmp word [hasesccome] , 1 
jne check_gameover_flag 

call exit_screen ; pause and ask Y/N via int 0x16 
cmp word [shouldexit] , 1 
je break_game_loop 

check_gameover_flag:
cmp word [gameover] , 1 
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
call init_vga_mode ; enter VGA Mode 13h (320x200 , 256-color) 
call intro_screen ; intro screen with game name , group members , roll nos , Fall 2026 
call init_game ; static screen , HUD , score , hearts , gold timer , stars , ship , aliens 
call hook_interrupts ; hook int 8 (timer) and int 9 (keyboard) 
call game_loop ; gameplay loop + ESC exit confirmation (Y/N) 
call unhook_interrupts ; restore original int 8 and int 9 vectors cleanly 
call end_screen ; show win/loss/exited banner , final score , and time played 
call restore_text_mode ; return to standard 80x25 text mode cleanly 

mov ax , 0x4c00 ; terminate program and return to DOS 
int 0x21 


; ---------------------------------------------------- exit dialog pixel backup buffer ----------------------------------------------------
; placed at end of file (8960 words = 17920 bytes for scanlines y = 72..127) so code stays compact 
exitbuf: times 8960 dw 0