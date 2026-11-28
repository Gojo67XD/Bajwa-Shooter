[org 0x0100] 
jmp start 

; ---------------------------------------------------- background theme  ----------------------------------------------------

clrscreen:
; clears the entire 80x25 text screen using rep stosw (reused from project.asm & ch 7 ex 7.1)
; parameters: none
; registers changed: none (all saved and restored)
push ax 
push cx 
push di 
push es 
pushf 

mov ax , 0xb800 
mov es , ax ; opening vedio mem in es 
mov ax , 0x0720 ; moving space ascii and normal attr into ax 
mov cx , 2000 ; 2000 chars on the entire screen 
mov di , 0 

cld ; set flag direction 
rep stosw ; repetedly putting the content of ax at di 

popf 
pop es 
pop di 
pop cx 
pop ax 
ret 


drawStarsnormal:
; draws 24 normal grey background stars (reused from project.asm)
; +4 has starY array , +6 has starX array
; registers changed: none (all saved and restored)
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
; calculating cord of star 
mov ax , 80 
mul byte [bx] ; 80 * y 
xor dx , dx ; moving 0 in dx 
mov dl , [si] ; load 1 byte x cord into dl 
add ax , dx ; adding x cord 
shl ax , 1 ; now ax has exact cord of star 
mov di , ax 
mov ax , 0x082E ; moving the star attr and ascii of . 
mov [es:di] , ax 
add si , 1 ; moving si to next star x cord 
add bx , 1 ; moving bx to next star y cord 
loop drawing_normal_star ; drawing 24 normal stars 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 4 ; 4 for removing the starX and starY array from stack 


drawStarsblink:
; draws 10 blinking background stars and saves their offsets in blinkoffset (reused from project.asm)
; +4 has blinkY array , +6 has blinkX array
; registers changed: none (all saved and restored)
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
; calculating cord of star 
mov ax , 80 
mul byte [bx] ; 80 * y 
xor dx , dx ; moving 0 in dx 
mov dl , [si] ; load 1 byte x cord into dl 
add ax , dx ; adding x cord 
shl ax , 1 ; now ax has exact cord of star 
mov [blinkoffset + di] , ax ; storing the calc off in the offset array 
push di ; saving di 
mov di , ax 
mov ax , 0x082E ; moving the star attr and ascii of . 
mov [es:di] , ax 
pop di 
add di , 2 ; moving di for next star offset 
add si , 1 ; moving si to next star x cord 
add bx , 1 ; moving bx to next star y cord 
loop drawing_blink_star ; drawing 10 blinks 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 4 ; 4 for removing blinkX and blinkY array from stack 


drawStarscolor:
; draws 6 colored background stars 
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
mov cx , colorstarlen ; 6 coloring stars 
mov ax , 0xb800 
mov es , ax 

drawing_color_star:
; calculating cord of star 
mov ax , 80 
mul byte [bx] ; 80 * y 
xor dx , dx ; moving 0 in dx 
mov dl , [si] ; load 1 byte x cord into dl 
add ax , dx ; adding x cord 
shl ax , 1 ; now ax has exact cord of star 
mov dx , ax ; storing ax 
mov ah , [di] ; moving attr in ah 
mov al , 0x2E ; . 
push di ; saving di 
mov di , dx ; cords 
mov [es:di] , ax 
pop di ; array is back in di 
add di , 1 ; mov it to next attr 
add si , 1 ; moving si to next star x cord 
add bx , 1 ; moving bx to next star y cord 
loop drawing_color_star ; drawing 6 colored stars 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 6 ; 6 for removing colorX , colorY and attr array from stack 


updateBlinkstars:
; toggles blinking stars between bright white (0F) and dark grey (08) 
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

mov si , [bp + 4] ; pointing si to offsets array 
mov ax , 0xb800 
mov es , ax 
mov cx , blinkstarlen ; for 10 stars 

cmp byte [blinkstate] , 1 ; cmp if state is 1 or 0 , 1 means alrdy blinking 
je blink_off ; means blink should be off as they r alrdy blinking 

blink_on:
mov di , [si] 
mov byte [es:di+1] , 0x0F ; mov 0F to higher bits (attr) 
add si , 2 ; mov si to next star offset 
loop blink_on ; do for all stars 
mov byte [blinkstate] , 1 ; blink is now on 
jmp blink_done 

blink_off:
mov di , [si] 
mov byte [es:di+1] , 0x08 ; turn the blink off 
add si , 2 
loop blink_off ; do for all stars 
mov byte [blinkstate] , 0 ; blink is now off 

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
ret 2 ; 2 for the offset array 


draw_ground:
; draws the top border on row 2 and bottom ground line on row 22 
; parameters: none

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
mov di , 320 ; 2nd row 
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


draw_bg_theme:

push ax 
push cx 
push si 
push di 
push es 
pushf 

call clrscreen ; clear entire screen to black 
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

; draw top centered 'Bajwa Shooter' label on row 1 just like draw_hud 
mov ax , 0xb800 
mov es , ax 
mov di , [nameInd] ; row 1 centered offset (224) 
mov si , gamename 
mov cx , gamenamelen 
cld 
draw_theme_title:
lodsb ; load next char of game name 
mov ah , 0x0D ; bright magenta matching project.asm 
stosw 
loop draw_theme_title 

popf 
pop es 
pop di 
pop si 
pop cx 
pop ax 
ret 


; ----------------------------------------------------  display & buffer helpers ----------------------------------------------------

printstr:
; prints a string at desired x , y location on screen 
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
mov al , 80 ; load columns per row in al 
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
loop printstr_nextchar ; repeat for the whole string 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 10 ; 10 for 5 parameters pushed on stack 


printnum_at:
; prints an unsigned decimal number at x , y location 
; +4 has number , +6 has attr , +8 has y pos , +10 has x pos
; concept is divide by 10 , push ascii digits on stack so lifo prints them left to right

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
shl ax , 1 ; multiply by 2 for byte offset 
mov di , ax ; di now points to start screen offset 

mov ax , [bp+4] ; load number to print in ax 
mov bx , 10 ; use base 10 for decimal division 
mov cx , 0 ; initialize count of digits to 0 

printnum_nextdigit:
xor dx , dx ; zero upper half of dividend before div 
div bx ; divide by 10 , quotient in ax , remainder in dx 
add dl , 0x30 ; convert digit into ascii value 
push dx ; save ascii digit on stack 
inc cx ; increment count of digits 
cmp ax , 0 ; check if quotient is zero 
jne printnum_nextdigit ; if not zero divide again 

mov ah , [bp+6] ; load desired attribute in ah 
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
ret 8 ; 8 for 4 parameters (x , y , attr , num) 


draw_panel:
; draws a framed rectangular box using + , - , | and clears its inside over the starfield 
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
mov di , ax ; di points to top left corner of panel 
cld ; auto increment mode 

; draw top border row (+---+) 
push di ; save start of row 
mov ah , [bp+4] ; load border attribute 
mov al , '+' ; top left corner char 
stosw 
mov cx , [bp+8] ; load panel width 
sub cx , 2 ; exclude left and right corners 
mov al , '-' ; horizontal border char 
rep stosw ; draw top horizontal line 
mov al , '+' ; top right corner char 
stosw 
pop di ; restore start of row 
add di , 160 ; move di down to next row 

; draw middle rows (|   |) 
mov bx , [bp+6] ; load panel height 
sub bx , 2 ; exclude top and bottom border rows 

panel_mid_row:
push di ; save start of current row 
mov ah , [bp+4] ; border attribute 
mov al , '|' ; left wall char 
stosw 
mov cx , [bp+8] ; panel width 
sub cx , 2 ; inner width 
mov ah , [bp+4] ; copy border attr to extract its background color 
and ah , 0xF0 ; keep background bits only 
or ah , 0x07 ; set normal light grey foreground 
mov al , 0x20 ; space char to clear any stars inside box 
rep stosw ; fill interior of row 
mov ah , [bp+4] ; restore border attribute 
mov al , '|' ; right wall char 
stosw 
pop di ; restore start of row 
add di , 160 ; move di to next row 
dec bx ; decrement remaining middle rows 
jnz panel_mid_row 

; draw bottom border row (+---+) 
mov ah , [bp+4] ; load border attribute 
mov al , '+' ; bottom left corner 
stosw 
mov cx , [bp+8] ; panel width 
sub cx , 2 ; exclude corners 
mov al , '-' ; horizontal border char 
rep stosw ; draw bottom line 
mov al , '+' ; bottom right corner 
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
ret 10 ; 10 for 5 parameters (x , y , w , h , attr) 


save_screen:
; saves the entire 80x25 video screen into screenbuf using rep movsw 
; used before showing exit screen so pressing N resumes the exact screen where it stopped
; parameters: none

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
xor si , si ; start from top left of video memory 
mov cx , 2000 ; 2000 words on the entire screen 
cld ; auto increment mode 
rep movsw ; copy all 2000 words from video memory to screenbuf 

popf 
pop es 
pop ds 
pop di 
pop si 
pop cx 
pop ax 
ret 


restore_screen:
; restores the saved screen from screenbuf back to video memory 
; parameters: none

push ax 
push cx 
push si 
push di 
push ds 
push es 
pushf 

push cs 
pop ds ; point ds to our segment where screenbuf lives 
mov si , screenbuf ; source is saved screenbuf 
mov ax , 0xb800 
mov es , ax ; point es to video memory 
xor di , di ; destination is top left of screen 
mov cx , 2000 ; 2000 words on the entire screen 
cld ; auto increment mode 
rep movsw ; copy saved screen back to video memory 

popf 
pop es 
pop ds 
pop di 
pop si 
pop cx 
pop ax 
ret 


; ----------------------------------------------------  introduction screen ----------------------------------------------------

intro_screen:
; displays game name , both group members names and roll numbers , and semester (Fall 2026)
; reuses starfield and border theme , waits for any key via int 16h 

push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

call draw_bg_theme ; draw space starfield and row 2 / row 22 borders 

; draw cyan-framed panel in center of starfield (x=12 , y=4 , w=56 , h=17) 
mov ax , 12 
push ax 
mov ax , 4 
push ax 
mov ax , 56 
push ax 
mov ax , 17 
push ax 
mov ax , 0x0B ; bright cyan border on black matching 
push ax 
call draw_panel 

; print game name 
mov ax , 29 ; x pos 
push ax 
mov ax , 6 ; y pos 
push ax 
mov ax , 0x0D ; bright magenta m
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
mov ax , 18 ; x pos 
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

; print member 1 name and roll number 
mov ax , 18 ; x pos 
push ax 
mov ax , 11 ; y pos 
push ax 
mov ax , 0x0F ; bright white 
push ax 
mov ax , intro_mem1 
push ax 
mov ax , intro_mem1_len 
push ax 
call printstr 

; print member 2 name and roll number 
mov ax , 18 ; x pos 
push ax 
mov ax , 12 ; y pos 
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
mov ax , 14 ; y pos 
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
mov ax , 16 ; y pos 
push ax 
mov ax , 0x07 ; normal light grey 
push ax 
mov ax , intro_ctrl 
push ax 
mov ax , intro_ctrl_len 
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
int 0x16 ; wait for user to press any key 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
ret 


; ---------------------------------------------------- exit screen ----------------------------------------------------

exit_screen:
; triggered when esc is detected in int 9 hook (game is alrdy paused by kb_isr)
; saves current screen , shows confirmation dialog , reads Y/N using software interrupt int 16h
; Y sets shouldexit = 1 so main shows final score and exits , N restores screen and resumes game

push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

call save_screen ; backup frozen game screen before drawing exit dialog 

; draw cyan-bordered dark blue dialog box in center of screen (x=14 , y=9 , w=52 , h=7) 
mov ax , 14 
push ax 
mov ax , 9 
push ax 
mov ax , 52 
push ax 
mov ax , 7 
push ax 
mov ax , 0x1B ; bright cyan border on blue background 
push ax 
call draw_panel 

; print exact exit confirmation question 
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
int 0x16 ; read Y/N via software interrupt (kb_isr chains to bios while paused) 

cmp al , 'y' ; check lowercase y 
je confirm_exit_yes 
cmp al , 'Y' ; check uppercase Y 
je confirm_exit_yes 

cmp al , 'n' ; check lowercase n 
je confirm_exit_no 
cmp al , 'N' ; check uppercase N 
je confirm_exit_no 

jmp wait_exit_answer ; ignore any key other than Y or N 

confirm_exit_yes:
mov word [shouldexit] , 1 ; signal loop to move to end_screen (show score and exit) 
jmp exit_screen_done 

confirm_exit_no:
call restore_screen ; put exact saved game screen back on video memory 
mov word [hasesccome] , 0 ; reset esc flag 
mov word [gamePaused] , 0 ; unpause timer and keyboard hook to resume gameplay 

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


; ----------------------------------------------------  end screen ----------------------------------------------------

end_screen:
; shows win / game over / exited status and final score before terminating
;  starfield and border theme , waits for a key via int 16h

push ax 
push bx 
push cx 
push dx 
push si 
push di 
push es 
pushf 

call draw_bg_theme ; draw same space background theme and borders 

; draw cyan-framed end panel (x=14 , y=6 , w=52 , h=12) 
mov ax , 14 
push ax 
mov ax , 6 
push ax 
mov ax , 52 
push ax 
mov ax , 12 
push ax 
mov ax , 0x0B ; bright cyan border on black matching project.asm 
push ax 
call draw_panel 

cmp word [shouldexit] , 1 ; check if user exited via esc -> Y 
je show_exited_banner 

cmp word [gamewon] , 1 ; check if player won by destroying all enemies 
je show_win_banner 

; player lost (0 lives or enemies reached player row) 
mov ax , 35 ; x pos 
push ax 
mov ax , 8 ; y pos 
push ax 
mov ax , 0x0C ; bright red matching enemy attr in project.asm 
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
mov ax , 0x0A ; bright green for victory 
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
; print 'Final Score: ' label 
mov ax , 31 ; x pos 
push ax 
mov ax , 11 ; y pos 
push ax 
mov ax , 0x0E ; bright yellow matching scoretag 
push ax 
mov ax , end_score_msg 
push ax 
mov ax , end_score_len 
push ax 
call printstr 

; print actual decimal score value 
mov ax , 44 ; x pos right after label 
push ax 
mov ax , 11 ; y pos 
push ax 
mov ax , 0x0F ; bright white 
push ax 
push word [score] ; push final score variable 
call printnum_at 

; print closing theme line 
mov ax , 23 ; x pos 
push ax 
mov ax , 13 ; y pos 
push ax 
mov ax , 0x0D ; bright magenta matching gamename 
push ax 
mov ax , end_thanks 
push ax 
mov ax , end_thanks_len 
push ax 
call printstr 

; print exit prompt 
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
int 0x16 ; hold end screen until user presses a key 

call clrscreen ; leave screen clean for dos command prompt 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
ret 


; ---------------------------------------------------- int 8 & int 9 hooks ----------------------------------------------------

timer_isr:
; timer interrupt (int 8) - blinks project.asm background stars while unpaused
; freezes automatically when gamePaused = 1 (during exit screen) and chains to oldtimer

push ax 
push ds 
push cs 
pop ds ; point ds to our segment so variables work inside isr 

cmp word [gamePaused] , 1 ; if paused on exit screen freeze star blinking 
je timer_done 

cmp word [gameover] , 1 ; if game ended stop updating 
je timer_done 

inc word [blinktick] 
cmp word [blinktick] , 9 ; blink stars roughly twice per second (18.2 / 9) 
jb timer_done 

mov word [blinktick] , 0 ; reset blink tick counter 
mov ax , blinkoffset 
push ax 
call updateBlinkstars ; toggle blinking stars from project.asm 

timer_done:
pop ds 
pop ax 
jmp far [cs:oldtimer] ; chain to original bios timer isr (handles EOI too) 


kb_isr:
; keyboard interrupt (int 9) - detects ESC (0x01) to pause and open exit_screen
; when gamePaused = 1 or gameover = 1 , chains directly to oldisr so bios int 16h reads Y/N
; also includes W (win) and L (lose) test keys for testing end_screen standalone

push ax 
push ds 
push cs 
pop ds ; point ds to our segment 

cmp word [gamePaused] , 1 ; if exit screen is open let bios handle keys for int 16h 
je kb_chain_old 

cmp word [gameover] , 1 ; if game ended let bios handle keys for end screen 
je kb_chain_old 

in al , 0x60 ; read scan code from keyboard port 

cmp al , 0x01 ; ESC key make code 
je kb_escpressed 

cmp al , 0x11 ; W key make code (standalone test: trigger win end screen) 
je kb_test_win 

cmp al , 0x26 ; L key make code (standalone test: trigger lose end screen) 
je kb_test_lose 

jmp kb_done ; ignore other keys during standalone test 

kb_escpressed:
mov word [hasesccome] , 1 ; tell main loop to show exit_screen 
mov word [gamePaused] , 1 ; pause timer and chain future keys to bios for Y/N 
jmp kb_done 

kb_test_win:
mov word [gamewon] , 1 ; mark win for testing end_screen 
mov word [gameover] , 1 
jmp kb_done 

kb_test_lose:
mov word [gamewon] , 0 ; mark loss for testing end_screen 
mov word [gameover] , 1 
jmp kb_done 

kb_done:
mov al , 0x20 
out 0x20 , al ; send EOI signal to PIC 
pop ds 
pop ax 
iret 

kb_chain_old:
pop ds 
pop ax 
jmp far [cs:oldisr] ; chain to original bios int 9 so int 16h works 


hook_interrupts:
; saves original int 8 and int 9 vectors and hooks our custom isrs 

push ax 
push es 
pushf 

xor ax , ax 
mov es , ax ; point es to IVT base (0000) 

mov ax , [es:9*4] 
mov [oldisr] , ax ; save offset of old keyboard isr 
mov ax , [es:9*4+2] 
mov [oldisr+2] , ax ; save segment of old keyboard isr 

mov ax , [es:8*4] 
mov [oldtimer] , ax ; save offset of old timer isr 
mov ax , [es:8*4+2] 
mov [oldtimer+2] , ax ; save segment of old timer isr 

cli ; disable interrupts while changing IVT 
mov word [es:9*4] , kb_isr ; store offset of our keyboard isr 
mov [es:9*4+2] , cs ; store segment of our keyboard isr 
mov word [es:8*4] , timer_isr ; store offset of our timer isr 
mov [es:8*4+2] , cs ; store segment of our timer isr 
sti ; enable interrupts again 

popf 
pop es 
pop ax 
ret 


unhook_interrupts:
; common req 4 - restores original int 8 and int 9 vectors for clean exit
; ensures other dos programs run normally on command prompt afterwards

push ax 
push es 
pushf 

xor ax , ax 
mov es , ax ; point es to IVT base 

cli ; disable interrupts while restoring IVT 
mov ax , [oldisr] 
mov [es:9*4] , ax ; restore old keyboard isr offset 
mov ax , [oldisr+2] 
mov [es:9*4+2] , ax ; restore old keyboard isr segment 

mov ax , [oldtimer] 
mov [es:8*4] , ax ; restore old timer isr offset 
mov ax , [oldtimer+2] 
mov [es:8*4+2] , ax ; restore old timer isr segment 
sti ; enable interrupts 

popf 
pop es 
pop ax 
ret 


; ---------------------------------------------------- standalone demo screen & loop ----------------------------------------------------

draw_demo_screen:
; placeholder gameplay screen to test ESC (Y/N) and End screen
; replace this call with your full init_game when merging into the final project file
; parameters: none
; registers changed: none (all saved and restored)
push ax 
pushf 

call draw_bg_theme ; draw starfield , borders , and Bajwa Shooter header 

; print standalone test instructions on row 12 (does not overlap any blinking star) 
mov ax , 12 ; x pos 
push ax 
mov ax , 12 ; y pos 
push ax 
mov ax , 0x0E ; bright yellow 
push ax 
mov ax , demo_hint 
push ax 
mov ax , demo_hint_len 
push ax 
call printstr 

popf 
pop ax 
ret 


screen_loop:
; polls esc and gameover flags set by kb_isr
; opens exit_screen from main context so software interrupt int 16h works sa
push ax 
pushf 

infloop:
cmp word [hasesccome] , 1 ; check if ESC was pressed in kb_isr 
jne check_gameover_flag 

call exit_screen ; pause and ask Y/N using int 16h 
cmp word [shouldexit] , 1 ; did user press Y to confirm exit 
je break_screen_loop 

check_gameover_flag:
cmp word [gameover] , 1 ; check if game ended (win or loss) 
je break_screen_loop 

jmp infloop ; keep running 

break_screen_loop:
mov word [gamePaused] , 1 ; freeze updates before moving to end screen 

popf 
pop ax 
ret 


; ---------------------------------------------------- main ----------------------------------------------------

start:
; main is strictly a sequence of function calls as required by project instructions 
call intro_screen ; req 1: intro screen (title , members , roll nos , Fall 2026) 
call draw_demo_screen ; themed background while hooked (replace with init_game later) 
call hook_interrupts ; hook int 8 and int 9 
call screen_loop ; req 2: handles ESC -> exit_screen (Y/N) and gameover 
call unhook_interrupts ; req 4: restore original int 8 and int 9 vectors cleanly 
call end_screen ; req 3: show final score and win/loss before terminating 

mov ax , 0x4c00 ; terminate program and return to dos 
int 0x21 


; ---------------------------------------------------- declarations ----------------------------------------------------

; background stars & title reused from project.asm 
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

gamename: db 'Bajwa Shooter' 
gamenamelen: equ $ - gamename 
nameInd: dw 224 ; row 1 centered offset matching project.asm 

; interrupt vectors & state flags 
oldisr: dd 0 ; original int 9 vector 
oldtimer: dd 0 ; original int 8 vector 
blinktick: dw 0 ; timer tick counter for blinking stars 
hasesccome: dw 0 ; 1 means esc pressed in int 9 hook 
gamePaused: dw 0 ; 1 means paused (exit screen open) 
shouldexit: dw 0 ; 1 means user pressed Y on exit screen 
gameover: dw 0 ; 1 means game ended 
gamewon: dw 0 ; 1 means player won , 0 means player lost 
score: dw 120 ; sample score for standalone testing (set to 0 when merged) 

; backup buffer for pause/resume (2000 words = 4000 bytes) 
screenbuf: times 2000 dw 0 

; intro screen strings 
intro_title: db '=== BAJWA SHOOTER ===' 
intro_title_len: equ $ - intro_title 
intro_sub: db 'SPACE SHOOTER - COAL PROJECT' 
intro_sub_len: equ $ - intro_sub 
intro_memhdr: db 'Group Members:' 
intro_memhdr_len: equ $ - intro_memhdr 
intro_mem1: db '1. Yousaf Azam              Roll No: 25L-2031' 
intro_mem1_len: equ $ - intro_mem1 
intro_mem2: db '2. Muhammad Usman Farid Babar           Roll No: 25L-2028' 
intro_mem2_len: equ $ - intro_mem2 
intro_sem: db 'Semester: Fall 2026' 
intro_sem_len: equ $ - intro_sem 
intro_ctrl: db 'Controls: Left/Right Move | Space Fire | ESC Exit' 
intro_ctrl_len: equ $ - intro_ctrl 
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

; standalone test hint 
demo_hint: db 'TEST MODE: ESC = Exit Screen | W = Win End | L = Lose End' 
demo_hint_len: equ $ - demo_hint