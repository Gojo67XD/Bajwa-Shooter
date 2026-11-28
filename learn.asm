[org 0x0100]

jmp start 

; ------------------------------------------------ player -------------------------------------------------------------
draw_player:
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

mov si , [Bp + 4] ; y location of the player 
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

mov word [es:di] ,0x0B2F ; / cyan body  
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
mov si , [bp+4] ; y location of the player 
mov di , [si] 
mov ax , 0xb800 
mov es , ax 
mov word [es:di - 4] , 0x0720 ; clean ! 
mov word [es:di - 2] , 0x0720 ; clean \  
mov word [es:di] , 0x0720 ; clean ^ 
mov word [es:di + 2] , 0x0720 ; clean / 
mov word [es:di + 4] , 0x0720 ; clean !

; clearing of lower body 
mov si , [bp + 8] ; left X of the ship 
mov di , [si] 

mov word [es:di] ,0x0720 ; clears /   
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
ret 6 ; for playerY and playerleftX and playerrightX 

; ------------------------------------------------ blinking player & hearts ------------------------------------------------
blink_player:
; blinks the player ship by alternating between remove_player and draw_player
; +4 has playerY , +6 has playerrightX , +8 has playerleftX
; concept is toggle playerblinkstate between 0 (visible -> hide) and 1 (hidden -> show)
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

cmp word [playerblinkcount] , 0 ; check if any blink toggles are left 
je blink_player_done 

cmp word [playerblinkcount] , 1 ; on the very last toggle always redraw ship so it never stays hidden 
je show_player_now 

cmp word [playerblinkstate] , 1 ; 0 means ship is visible rn , 1 means ship is hidden rn 
je show_player_now ; if hidden we draw it back 

hide_player_now:
mov ax , [bp + 8] ; push playerleftX address 
push ax 
mov ax , [bp + 6] ; push playerrightX address 
push ax 
mov ax , [bp + 4] ; push playerY address 
push ax 
call remove_player ; erase player ship from screen 
mov word [playerblinkstate] , 1 ; mark ship as currently hidden 
jmp finish_blink_step 

show_player_now:
mov ax , [bp + 8] ; push playerleftX address 
push ax 
mov ax , [bp + 6] ; push playerrightX address 
push ax 
mov ax , [bp + 4] ; push playerY address 
push ax 
call draw_player ; redraw player ship on screen 
mov word [playerblinkstate] , 0 ; mark ship as currently visible 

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
ret 6 ; 6 for playerY , playerrightX and playerleftX 

draw_hearts:
; draws the player's current lives as red hearts on row 1 col 72 (offset 304 , right after 'lives:' in project.asm)
; parameters: none (uses playerlives and livesoffset)
; registers changed: none (all saved and restored)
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
mov di , [livesoffset] ; offset right after 'lives:' tag on row 1 
mov cx , [playerlives] ; number of hearts to draw [3 at start] 
cmp cx , 0 ; safety check if 0 lives 
je draw_hearts_done 

mov ax , 0x0C03 ; bright red attr (0C) and ascii heart (03) 
cld ; auto increment mode 
rep stosw ; draw all hearts side by side 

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
; drops 1 heart from the player when hit by an enemy bomb
; erases the rightmost heart on the hud , triggers 3 ship blinks (6 toggles) , and ends game at 0 lives
; parameters: none (uses playerlives , livesoffset , playerblinkcount , gameover)
; registers changed: none (all saved and restored)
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

dec word [playerlives] ; reduce player hearts by 1 (3->2 , 2->1 , 1->0) 

; calculate video offset of the exact rightmost heart to erase: livesoffset + (playerlives * 2) 
mov di , [livesoffset] ; base offset of first heart (304) 
mov ax , [playerlives] ; remaining lives acts as index of dropped heart (2 , 1 , or 0) 
shl ax , 1 ; multiply by 2 bytes per screen cell 
add di , ax ; di now points to the rightmost heart on hud 

mov ax , 0xb800 
mov es , ax ; point es to video base 
mov word [es:di] , 0x0720 ; erase the dropped heart with blank space 

cmp word [playerlives] , 0 ; check if all hearts are gone 
je player_out_of_hearts 

; player still has hearts left so trigger blinking feedback (6 toggles = 3 full hide/show flashes) 
mov word [playerblinkcount] , 6 ; even count so ship always ends visible 
mov word [playerblinktick] , 0 ; reset blink timer tick 
mov word [playerblinkstate] , 0 ; start by hiding the visible ship first 
jmp drop_heart_done 

player_out_of_hearts:
mov word [gameover] , 1 ; no hearts left so end the game 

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

; ---------------------------------------------------- drawing enemies here ----------------------------------
draw_enemies:
; at +4 we have bottom enemies and at +6 we have top enemies offsets 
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

mov bx , [bp + 6] ; now bx points to array of topenemies offsets  
mov cx , enemynum ; for 6 enemies 
cld  ; clearing the flag direction 
push bp ; saving bp so that i can use it again
drawing_enemy_upper:
mov si , enemyTopSprite ; now si points to sprite of top enemies 
mov di , [bx] ; di now has first offset
cmp di , -1 ; if the enemy at this offset is dead 
je skip_draw_dead_upp
push cx  ; to save the outer timer 
mov cx , enemylen 
mov bp , enemyTopAttr 
drawing_enemy_upp1: ; draws 1 single enemy 
lodsb 
mov ah , [ds:bp]
stosw  
add bp , 1 
loop drawing_enemy_upp1
pop cx 
skip_draw_dead_upp:
add bx , 2 ; mov bx to next offset
loop drawing_enemy_upper 
pop bp 

mov bx , [bp + 4] ; bottom enemies offset 
mov cx , enemynum 

push bp 
drawing_enemy_lower: 
mov si , enemyBottomSprite ; bottom sprites 
mov di , [bx] ; di now has first offset
cmp di , -1 
je skip_draw_dead_low
push cx 
mov cx , enemylen
mov bp , enemyBottomAttr
drawing_enemy_low1: 
lodsb 
mov ah , [ds:bp] ; bec bp is with the SS so we put it to DS with segment override
stosw 
add bp , 1 
loop drawing_enemy_low1
pop cx 
skip_draw_dead_low:
add bx , 2 ; mov bx to next offset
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
ret 4  ; 4 is for removing bottom and top offsets array 

remove_enemies:
; +4 we have bottom +6 we have top 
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

mov bx , [bp + 6] ; bx now points to array of top offets 
mov cx , enemynum ; number of enemies [6] 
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


mov bx , [bp +4] 
mov cx , enemynum
remove_every_enemy_low:
mov si , [bx]
cmp si , -1 
je skip_remove_dead_low  
mov di , si 
push cx 
mov cx , enemylen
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
ret 4 ; for 2 parameters upp and low offsets arr 


; ----------------------------------------------- move enemies -------------------------------------------------------
move_enemies:
; the concept i am going to use is that i will keep moving the ships right until the right most is on the last col 
; then we lower by 1 row and move left until we at the 0 col and vice versa  
; the formula i m using is AX = offset BX = 160 DIV BX will give 158 in dx if at 79 col or 0 if at first.
; +4 bottom +6 top 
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


mov si , [bp+6] ; point bx to upper offsets row 
mov cx , enemynum 
checkenemyindfirst:
mov ax , [si] ; first ind
cmp ax , -1 ; if ax is -1 means this enemy is dead so we check next 
jne save_upp_offset 
add si , 2 
dec cx 
cmp cx , 0 
jne checkenemyindfirst
mov word [upperenemystatus] , 0 ; sets a flag that all enemies in upper row are dead we use it for bombing 
jmp choose_only_lower

save_upp_offset:
mov word [firstupperalive] , ax 


mov si , [bp+4] ; lower arr offsets 
mov cx , enemynum 
checkenemyindfirstlower:
mov ax , [si] 
cmp ax , -1 
jne save_low_offset 
add si , 2 
dec cx 
cmp cx , 0 
jne checkenemyindfirstlower 
mov word [lowerenemystatus] , 0 ; sets a flah that all enemies in lower row are dead 
jmp choose_only_upper 
 
save_low_offset:
mov word [firstloweralive] , ax  


aliveenemyatthisloc:
mov ax , [firstupperalive] 
xor dx , dx  
mov bx , 160 
div bx 
mov word [firstupperalivecol] , dx ; we have stored the col of the first upp 
mov ax , [firstloweralive] 
xor dx , dx 
mov bx , 160 
div bx ; now dx has col for lower and mem has col for upper we compare if low col < upp col 
cmp dx , [firstupperalivecol] ; if uper col is less greator than lower one than we use lowrr else upper 
jb lowerenemyhaslead
mov dx , [firstupperalivecol] 
lowerenemyhaslead:
cmp dx , 0 ; if dx has 0 means the enemies are on col 0 
je leftedgehit  ; means they hit the left edge 
jmp checkrightedge

choose_only_upper:
mov ax , [firstupperalive] 
xor dx , dx 
mov bx , 160 
div bx 
cmp dx , 0 
jne checkrightedge
jmp leftedgehit 

choose_only_lower:
mov si , [bp+4] ; lower arr offsets 
mov cx , enemynum 
checkindfirstlower:
mov ax , [si] 
cmp ax , -1 
jne only_foundaliveatlower 
add si , 2 
dec cx 
cmp cx , 0 
jne checkindfirstlower
jmp enemymoved ; noone is alive 

only_foundaliveatlower:
mov bx , 160 
xor dx , dx 
div bx 
cmp dx , 0 
jne checkrightedge


leftedgehit:
mov ax , enemyTopOffsets 
push ax 
mov ax , enemyBottomOffsets
push ax 
call remove_enemies
mov word [directionofmov] , 1 ; set the flag to indicate we going right from now 
mov di , [bp+6] ; top offsets 
mov cx , enemynum
lowenemyrowupperleft:
cmp word [di] , -1 
je skip_dead_leftedge_upp 
add word [di] , 160 
skip_dead_leftedge_upp: 
add di , 2 
loop lowenemyrowupperleft 
mov di , [bp+4] ; top offsets 
mov cx , enemynum
lowenemyrowlowerleft:
cmp word [di] , -1 
je skip_dead_leftedge_low
add word [di] , 160 
skip_dead_leftedge_low:
add di , 2 
loop lowenemyrowlowerleft

jmp move_enemies_right_edge 

checkrightedge:
mov bx , [bp+6] 
mov di , enemynum ; num of enemy [6] 
shl di , 1 
sub di , 2 ; last ind 
add bx , di ; bx is now at the last ind of the offset arr 
mov cx , enemynum ; to keep count of entries  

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
mov di , enemynum ; num of enemy [6] 
shl di , 1 
sub di , 2 ; last ind 
add bx , di ; bx is now at the last ind of the offset arr 
mov cx , enemynum ; to keep count of entries  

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
cmp dx , 150 ; if dx has 158 means its on last col 
je rightedgehit
jmp checkdirectionmov  

choose_only_upper_last:
mov ax , [lastuppoffset] 
xor dx , dx 
mov bx , 160 
div bx 
cmp dx , 150 
jne checkdirectionmov
jmp rightedgehit 

choose_only_lower_last:
mov bx , [bp+4] 
mov di , enemynum ; num of enemy [6] 
shl di , 1 
sub di , 2 ; last ind 
add bx , di ; bx is now at the last ind of the offset arr 
mov cx , enemynum ; to keep count of entries  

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
jne checkdirectionmov


rightedgehit:
mov ax , enemyTopOffsets 
push ax 
mov ax , enemyBottomOffsets
push ax 
call remove_enemies
mov word [directionofmov] , 0 ; set the flag to indicate we going left from now 
mov di , [bp+6] ; top offsets 
mov cx , enemynum
lowenemyrowupperright:
cmp word [di] , -1 
je skip_dead_rightedge_upp 
add word [di] , 160 
skip_dead_rightedge_upp: 
add di , 2 
loop lowenemyrowupperright
mov di , [bp+4] ; top offsets 
mov cx , enemynum
lowenemyrowlowerright:
cmp word [di] , -1 
je skip_dead_rightedge_low
add word [di] , 160 
skip_dead_rightedge_low:
add di , 2 
loop lowenemyrowlowerright

jmp move_enemies_left_edge

checkdirectionmov:
cmp word [directionofmov] , 1 ; means r we moving right rn or left 
jne move_enemies_left 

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
ret 4 ; for 2 offsets array 

;----------------------------------------------------- collision detection ------------------------------------------

enemy_collision_detection:
; +4 has bullet offset , +6 bottom row , +8 top row of enemies 
; concept is we take the bullet offset and match it against the offsets of the enemies 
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

mov si , [bp+6] ; si points to arry of bottom enemies 
mov di , [bp +4] ; bullet offset 
mov cx , enemynum 
compare_all_enemies_low:
mov ax , [si]
cmp ax , -1 
je skip_deadenemy_check_low 
push cx 
mov cx , enemylen 
check_collisionfor_entirebody_low:
cmp di , ax 
je enemycollision_detected
add ax , 2 
loop check_collisionfor_entirebody_low 
pop cx  
skip_deadenemy_check_low:
add si , 2 ; mov si to next offset 
loop compare_all_enemies_low 

mov si , [bp+8] 
mov cx , enemynum 
compare_all_enemies_upp:
mov ax , [si] 
cmp ax , -1 
je skip_deadenemy_check_upp 
push cx 
mov cx , enemylen 
check_collisionfor_entirebody_upp:
cmp di , ax 
je enemycollision_detected
add ax , 2 
loop check_collisionfor_entirebody_upp
pop cx 
skip_deadenemy_check_upp:
add si , 2 ; mov si to next offset 
loop compare_all_enemies_upp 

jmp no_collision_detected 

enemycollision_detected:
pop cx 
; si is pointing to the place where the enemy was killed 
; ax hold the value temp 
mov ax , [si] ; we gave the enemy offset and call the function to kill it 
push ax 
mov word [si] , -1 ; we replaced its offset to -1 in the offsets array 
call kill_enemy 
push di
call remove_bullet 
mov word [isbulletactive] , 0 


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

ret 6 ; for 3 variables 


kill_enemy:
; has enemy offset at +4 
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
ret 2 ; 2 is for the enemy offset pushed 


player_enemy_collision:
; +4 has bottom arr +6 has top offsets 
;checking the danger zone [ row 19 is the start of danger zone bec playerY exist in row 20 ] 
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
mov si , [bp+4] ; bottom offset 
mov cx , enemynum 
checkall_last:
mov ax , [si] 
cmp ax , -1 
je skipthis_last 
cmp ax , 3040 ; starting offset of 19th row 
jae enemyhas_entered_dangerzone
jmp no_dangerzone 

skipthis_last:
add si , 2 ; for next element 
dec cx 
cmp cx , 0 ; do all enemies dead in lower row 
jne checkall_last 

checkifenemyisaliveintoprow:
mov si , [bp+6] ; top offset 
mov cx , enemynum 
checkall_top:
mov ax , [si] 
cmp ax , -1 
je skipthis_top 
cmp ax , 3040 ; starting offset of 19th row 
jae enemyhas_entered_dangerzone
jmp no_dangerzone 

skipthis_top:
add si , 2 ; for next element 
dec cx 
cmp cx , 0 ; do all enemies dead in top row 
jne checkall_top
jmp all_enemy_dead 

enemyhas_entered_dangerzone:
; now enemy is in danger zone so it might collide with player or hit the ground 

mov si , [bp+4] ; si points to arry of bottom enemies 
mov di , [playerY]  
mov bx , [playerleftX] 
mov dx , [playerrightX] 
mov cx , enemynum 

compare_player_enemies_low:
mov ax , [si]
cmp ax , -1 
je skip_deadenemyplayer_check_low
cmp ax , 3520 
jae enemyhas_hitboundry 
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
add si , 2 ; mov si to next offset 
loop compare_player_enemies_low 

mov si , [bp+6] 
mov cx , enemynum 
compare_player_enemies_upp:
mov ax , [si] 
cmp ax , -1 
je skip_deadenemyplayer_check_upp 
cmp ax , 3520 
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
add si , 2 ; mov si to next offset 
loop compare_player_enemies_upp 

jmp no_dangerzone  


enemyhas_hitboundry:
mov word [gameover] , 1 
jmp playerenemy_collision_done 

playerenemy_collision_detected:
pop cx ; poping the cx we stored earlier 
mov word [gameover] , 1 ; set the gameover flag 
jmp playerenemy_collision_done 

all_enemy_dead:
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
ret 4 ; for offsets 


; --------------------------------------------------clear screen -----------------------------------
clrscr:
push ax 
push cx 
push di 
push es 
pushf 

mov ax , 0xb800 
mov es , ax 

mov ax , 0x0720 
mov di , 0 
cld 
mov cx , 2000 
rep stosw 

popf 
pop es 
pop di 
pop cx 
pop ax 
ret 

; ---------------------------------------------------- bomb ----------------------------------------------------
draw_bomb:
; the offset of the enemy who fired the bomb will be passed as parameter 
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
add di , 4 ; mov di to the center of the enemy 
add di , 160 ; mov di to next line 
mov word [bomboffset] , di ; storing the bomboffset for later use 
mov ax , 0xb800 
mov es , ax 
cld 
mov ah , [bombattr] 
mov al , [bombchar] 
stosw ; we drew the bomb 

popf 
pop es 
pop di 
pop si 
pop dx 
pop cx 
pop bx 
pop ax 
pop bp 
ret 2 ; 2 for the enemy parameter 

remove_bomb:
; we wil get the bomb offset as parameter 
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

mov di , [bp+4] ; point to bomb offset 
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
; bomb offset as parameter 
; we clear previous loc , add 160 and then draw 
; also check for boundry 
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
push ax ; push to call for remove bomb
call remove_bomb

mov di , [bp+4] ; bomb offset 
add di , 160 ; next line
push di 
call bomb_collision
cmp word [bombcollisionflag] , 1 
je collision_occured 
 
cmp di , 3520 ; 22 row the boundry 
jae bomb_hasreached_floor

mov word [bomboffset] , di ; storing new offset 
mov ax , 0xb800 
mov es , ax 
mov ah , [bombattr] 
mov al , [bombchar]
cld 
stosw  
jmp bomb_moved 

bomb_hasreached_floor:
collision_occured:
; means last line so we gotta remove it 
mov word [isbombactive] , 0 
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
ret 2 ; for 1 parameter 

bomb_collision:
; bomb offset at +4 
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
mov ax , [playerY] ; the top y cord 
sub ax , 4 ; left most Y 
mov cx , enemylen ; sprite num [5] 

checkallupper_sprite: ; checks all upper sprite with bomb 
cmp di , ax 
je bomb_player_collision_detected 
add ax , 2 ; next loc 
loop checkallupper_sprite 

mov ax , [playerleftX]  ; left lower side 
cmp di , ax 
je bomb_player_collision_detected

mov ax , [playerrightX]  ; right lower side 
cmp di , ax 
je bomb_player_collision_detected 

jmp no_bombplayer_collision 

bomb_player_collision_detected:
mov word [bombcollisionflag] , 1 
call drop_heart_player ; reduce player life , erase heart , and trigger ship blink 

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
ret 2

drop_bomb:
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


cmp word [lowerenemystatus] , 0 ; check if all the eneimes in lower array is dead 
je bomb_from_upper

mov bx , enemyBottomOffsets ; bx now points to bottom array 
gen_random:
call generate_random ; dx has a num from 0 - 5 

mov di , dx ; di now has the index 
shl di , 1 ; multiply di by 2 to convert it to offset 
mov ax , [bx+di] 
cmp ax , -1 
je gen_random

push ax 
call draw_bomb 
jmp bomb_dropped 

bomb_from_upper:
cmp word [upperenemystatus] , 0 ; all enemy dead 
je bomb_dropped 

mov bx , enemyTopOffsets 

gen_random_upp:
call generate_random 

mov di , dx 
shl di , 1 
mov ax , [bx+di] 
cmp ax , -1 
je gen_random_upp 

push ax 
call draw_bomb 
jmp bomb_dropped 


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
;-------------------------------------------------- random generation algo --------------------------------
generate_random:
; basically its an LCG ( linear Congruetion Generator with formula Xn+1 = (aXn + c) % m 
; we can choose any numbers for constants such that c and m are relativly prime 
; a-1 must be divisble by every prime factor of m 
; if m is divisble by 4 then a-1 must be divisible by it 
; so we use Xn = (25173X + 13849) % 65536 
push bx
push ax

mov ax, [random_seed]
mov bx, 25173
mul bx

add ax, 13849
mov [random_seed], ax

xor dx , dx 
mov bx , 6 ; for range ( 0 - 5 ) 
div bx ; now dx has a number between 0 and 5 

pop ax
pop bx
ret

; ----------------------------------------------- bullets --------------------------------------

move_bullet:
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


mov si , [bp+4] ; bullet offset 
cmp si , 160 
jb lastcolumn_reached 

mov ax , [bulletoffset]
push ax 
call remove_bullet 

sub si , 160 
mov [bulletoffset] , si 
mov di , si 
mov ax , 0xb800 
mov es , ax 
mov ax , 0x0F21 
mov [es:di] , ax 
jmp bulletmoved

lastcolumn_reached:
mov word [isbulletactive] , 0 
mov ax , [bulletoffset]
push ax 
call remove_bullet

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
ret 2 ; 2 for player Y  
 
 
draw_bullet:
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
mov [bulletoffset] , si ; saving the bullet offset 
mov di , si 
mov ax , 0xb800 
mov es , ax 
mov ax , 0x0F21 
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
ret 2 ; 2 for player Y 

remove_bullet:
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
 
mov si , [bp+4] ; bulletoffset location 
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
ret 2 ; 2 for bulllet offset 

; --------------------------------------------------- isr -------------------------------------------------------- 
bullettimerisr:
push ax 
push ds 
push cs 
pop ds 

cmp word [cs:gameover] , 1 
jne bulletisrtaskperform 
jmp bulletintdone 

bulletisrtaskperform:
inc word [cs:enemytick] 
cmp word [cs:enemytick] , 1      ; enemy movement tick 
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
jne continuethissection
jmp bulletintdone 

continuethissection:
checkblinksection:
cmp word [cs:playerblinkcount] , 0 ; check if player is currently blinking after taking a bomb hit 
je checkbulletsection ; if 0 skip straight to bullet section 

inc word [cs:playerblinktick] ; count ticks for blink speed 
cmp word [cs:playerblinktick] , 2 ; toggle every 2 timer ticks (~110 ms) 
jne checkbulletsection 

mov word [cs:playerblinktick] , 0 ; reset blink tick counter 
mov ax , playerleftX 
push ax 
mov ax , playerrightX 
push ax 
mov ax , playerY 
push ax 
call blink_player ; toggle ship off/on using remove_player and draw_player 

checkbulletsection:
cmp word [cs:isbulletactive] , 1
jne bombtimerarea

inc word [cs:bullettick] 
cmp word [cs:bullettick] , 1
je bulletmovingtime 
jmp bombtimerarea 

bulletmovingtime:
mov ax , [cs:bulletoffset] 
push ax 
call move_bullet 
mov ax , enemyTopOffsets 
push ax 
mov ax , enemyBottomOffsets 
push ax 
mov ax , [cs:bulletoffset] 
push ax 
call enemy_collision_detection 
mov word [cs:bullettick] , 0 

bombtimerarea:
inc word [cs:bombtimertick]
cmp word [cs:bombtimertick] , 54
jne check_bomb_movement

mov word [cs:bombtimertick] , 0

cmp word [cs:isbombactive] , 1
je check_bomb_movement

call drop_bomb

check_bomb_movement:
cmp word [cs:isbombactive] , 1
jne bulletintdone

inc word [cs:bombtick]
cmp word [cs:bombtick] , 4
jne bulletintdone

mov word [cs:bombtick] , 0
mov ax , [cs:bomboffset]
push ax
call move_bomb


bulletintdone:

pop ds 
pop ax 
jmp far [cs:oldtimer] 



movementisr:
push ax 
push ds 
push cs 
pop ds ; make sure ds points to our segment during int 9 

cmp word [cs:gameover] , 1 
jne performtask 
in al , 0x60
cmp al , 0x01 
je escpressed 
jmp done 

performtask:
in al , 0x60 ; taking input
 
cmp al , 0x4B 
je moveLeft 

cmp al , 0x4D
je moveRight 

cmp al , 0x39 
je fire_bullet 

cmp al , 0x01 
je escpressed 

jmp done

escpressed:
mov word [cs:hasesccome] , 1
jmp done 

fire_bullet:
cmp word [cs:isbulletactive] , 1 
jne nobulletrn
jmp done 

nobulletrn:
mov word [cs:isbulletactive] , 1  ; means 1 bullet is alrdy there so u cant fire more 
mov ax , [cs:playerY] 
push ax 
call draw_bullet
jmp done 


moveLeft:
mov ax , [cs:playerleftX] 
cmp ax , 3360
jbe done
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
jmp done 

moveRight:
mov ax , [cs:playerrightX] 
cmp ax , 3518
jae done 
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
jmp done 


done: 
mov al , 0x20 
out 0x20 , al 

pop ds 
pop ax 
iret 

;----------------------------------------------main------------------------------------------------
start:

call clrscr
mov ax , playerleftX
push ax 
mov ax , playerrightX
push ax 
mov ax , playerY 
push ax 
call draw_player ; player drawing

call draw_hearts ; draw initial 3 red hearts on hud 

mov ax , enemyTopOffsets 
push ax 
mov ax , enemyBottomOffsets 
push ax 
call draw_enemies ; drawing enemies 

xor ax , ax 
mov es , ax 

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

infloop:

cmp word [hasesccome] , 1 
je break 

jmp infloop  


break:
; unhooking 
xor ax , ax 
mov es , ax 

cli 
mov byte [gameRunning] , 0 
mov ax , [oldisr] 
mov [es:9*4] , ax 
mov ax , [oldisr + 2] 
mov [es:9*4+2] , ax 

mov ax , [oldtimer] 
mov [es:8*4] , ax 
mov ax , [oldtimer + 2] 
mov [es:8*4+2] , ax 
sti 

mov ax , 0x4c00 
int 0x21 
;--------------------------------------------------declarations--------------------------------------------
; player 
playerrightX: dw 3438   ; starting player offsets 
playerleftX: dw 3430
playerY: dw 3274
oldisr: dd 0 
oldtimer: dd 0 

; player blink & hearts 
playerblinkcount: dw 0 ; number of hide/show toggles left (6 = 3 full blinks) 
playerblinktick: dw 0 ; timer tick counter for blink speed 
playerblinkstate: dw 0 ; 0 means visible , 1 means hidden 
playerlives: dw 3 ; starting player hearts (3) 
livesoffset: dw 304 ; video offset right after 'lives:' (row 1 col 72) 

; bullet 
bullettick: dw 0 
bulletoffset: dw 0 
isbulletactive:dw 0 

; bomb 
bombchar: db 0x2A ; * 
bombattr: db 0x0C ; bright red 
bomboffset: dw 0 
isbombactive: dw 0 
bombtick: dw 0 
bombcollisionflag: dw 0 ; 0 means no collision 1 means collision 

; enemies 
enemyTopSprite:  db '\<o>/' ; enemy top design 
enemylen: equ $ - enemyTopSprite ; constant for enemy length  
enemyBottomSprite: db '\=V=/'	  ; enemy design bottom   
enemyTopOffsets: dw 820, 840, 860, 880, 900, 920 ; enemy locations 
enemynum: equ ( $ - enemyTopOffsets ) / 2 ; constant for enemy numbers 
enemycounttop: dw enemynum ; define enemycounttop with same as enemy num 
enemyBottomOffsets: dw 1300, 1320, 1340, 1360, 1380, 1400
enemyTopAttr:      db 0x0C, 0x0C, 0x0E, 0x0C, 0x0C
enemyBottomAttr:   db 0x0C, 0x0E, 0x0C, 0x0E, 0x0C
enemytick: dw 0 
firstloweralive: dw 0 
firstupperalive: dw 0 
firstupperalivecol: dw 0 
lastuppoffset: dw 0 
lastlowoffset: dw 0 
lastuppoffsetcol: dw 0 

random_seed: dw 0ACE1h


; movment flag 
directionofmov: dw 1 ; 1 means right 0 means left 
gameRunning: db 1
hasesccome: dw 0 
upperenemystatus: dw 1 
lowerenemystatus: dw 1 
bombtimertick: dw 0 


gameover: dw 0 ; 1 means gameover 0 means no