INCLUDE Irvine32.inc
.386
.model flat,stdcall
.stack 4096
ExitProcess proto, dwExitCode:DWORD

.data  
 ghostMoveInterval DWORD 2  
 ghostSpeed BYTE 1        
  frameCount DWORD 0
 moveDelay DWORD 30 
 currentLevel BYTE 1
 gamePaused BYTE 0
 gameStarted BYTE 0
 playerName BYTE 20 DUP(0)
  nameLength DWORD ?
        
 playerX BYTE 40
 playerY BYTE 20
 ghostX BYTE 20
 ghostY BYTE 10
 ghost2X BYTE 60
  ghost2Y BYTE 10
  ghost3X BYTE 20
  ghost3Y BYTE 25
 ghost4X BYTE 60
  ghost4Y BYTE 25
    
    
    playerDir BYTE 'd'
    initGhostX BYTE 20
    initGhostY BYTE 10
    initGhost2X BYTE 60
    initGhost2Y BYTE 10
    initGhost3X BYTE 20
    initGhost3Y BYTE 25
    initGhost4X BYTE 60
    initGhost4Y BYTE 25
    
  dots BYTE 80*30 DUP(1)
  powerPellets BYTE 80*30 DUP(0)
 score DWORD 0
 highScore DWORD 0
 lives BYTE 3
 wall BYTE '#',0
 dot BYTE '.',0
 pacman BYTE 'C',0
 ghost BYTE 'M',0
 ghostVulnerable BYTE 'V',0
 empty BYTE ' ',0
 fruit BYTE 'F',0
 cherry BYTE 'H',0
 powerUpActive BYTE 0
 powerUpTimer DWORD 0
   
 scoreStr BYTE "Score: ",0
 highScoreStr BYTE "Score: ",0
 livesStr BYTE "Total Lives: ",0
  levelStr BYTE "Level: ",0
 gameOverStr BYTE "GAME OVER",0
winStr BYTE "YOU WIN!",0
 
 welcomeStr BYTE "PAC MAN!!!",0
 namePrompt BYTE "Please enter your name: ",0
menuStr1 BYTE "1. Start Game",0
 menuStr2 BYTE "2. View Instructions",0
 menuStr3 BYTE "3. View High Scores",0
 menuStr4 BYTE "4. Exit",0
instructions1 BYTE "Use W,A,S,D keys to move your PacMan",0
instructions2 BYTE "Eat all dots to move on to next levels.",0
 instructions3 BYTE "Avoid ghosts.",0
    
 pressKeyStr BYTE "Press any key to continue",0
 nextLevelStr BYTE "LEVEL COMPLETE",0

fileName BYTE "scores.txt",0
 fileHandle HANDLE ?
  fileBuffer BYTE 100 DUP(0)
  fileErrorStr BYTE "Error handling file",0
    
digit2 BYTE "#######",0
       BYTE "      #",0
       BYTE "      #",0
       BYTE "     # ",0
       BYTE "   #   ",0
       BYTE "  #    ",0
       BYTE " #     ",0
       BYTE "#######",0

digit5 BYTE "#######",0
       BYTE "##     ",0
       BYTE "##     ",0
       BYTE "###### ",0
       BYTE "     ##",0
       BYTE "     ##",0
       BYTE "     ##",0
       BYTE "####### ",0

digit8 BYTE "#######",0
       BYTE "#     #",0
       BYTE "#     #",0
       BYTE "#######",0
       BYTE "#     #",0
       BYTE "#     #",0
       BYTE "#     #",0
       BYTE "#######",0


digit4 BYTE "#     #",0
       BYTE "#     #",0
       BYTE "#     #",0
       BYTE "#######",0
       BYTE "      #",0
       BYTE "      #",0
       BYTE "      #",0
       BYTE "      #",0
.code
main PROC
call Randomize
call WelcomeScreen
call MainMenu
    exit
main ENDP

WelcomeScreen PROC
  call Clrscr
 mov dh, 10
 mov dl, 35
 call Gotoxy
 mov edx, OFFSET welcomeStr
 call WriteString
    
 mov dh, 12
 mov dl, 30
 call Gotoxy
mov edx, OFFSET namePrompt
 call WriteString
    
 mov edx, OFFSET playerName
 mov ecx, SIZEOF playerName
 call ReadString
 mov nameLength, eax
      
 ret
WelcomeScreen ENDP

MainMenu PROC
menu:
 call Clrscr
 mov dh, 10
  mov dl, 35
  call Gotoxy
 mov edx, OFFSET welcomeStr
 call WriteString
    
mov dh, 12
mov dl, 35
 call Gotoxy
  mov edx, OFFSET menuStr1
call WriteString
    
mov dh, 13
 mov dl, 35
call Gotoxy
mov edx, OFFSET menuStr2
call WriteString
    
 mov dh, 14
 mov dl, 35
call Gotoxy
mov edx, OFFSET menuStr3
call WriteString
    
 mov dh, 15
 mov dl, 35
 call Gotoxy
mov edx, OFFSET menuStr4
call WriteString
    
call ReadChar
 cmp al, '1'
je start_game
 cmp al, '2'
 je show_instructions
 cmp al, '3'
je show_high_scores
cmp al, '4'
je exit_menu
jmp menu
    
start_game:
 call InitializeGame
 call GameLoop
 jmp menu
    
show_instructions:
  call ShowInstructions
  jmp menu
    
show_high_scores:
 call ShowHighScores
 jmp menu
    
exit_menu:
  ret
MainMenu ENDP

ShowInstructions PROC
 call Clrscr
 mov dh, 10
  mov dl, 35
  call Gotoxy
 mov edx, OFFSET instructions1
call WriteString
    
 mov dh, 11
mov dl, 35
call Gotoxy
mov edx, OFFSET instructions2
call WriteString
    
 mov dh, 12
mov dl, 35
 call Gotoxy
 mov edx, OFFSET instructions3
call WriteString
    
 mov dh, 15
 mov dl, 35
 call Gotoxy
 mov edx, OFFSET pressKeyStr
 call WriteString
    
call ReadChar
  ret
ShowInstructions ENDP

ShowHighScores PROC
  call Clrscr
   call ReadHighScores
    
 mov dh, 10
 mov dl, 35
 call Gotoxy
 mov edx, OFFSET highScoreStr
 call WriteString
 mov eax, highScore
 call WriteDec
    
 mov dh, 15
 mov dl, 35
 call Gotoxy
  mov edx, OFFSET pressKeyStr
  call WriteString
    
  call ReadChar
   ret
ShowHighScores ENDP

InitializeGame PROC
   
    mov currentLevel, 1
    mov score, 0
    mov lives, 3
    mov powerUpActive, 0
    mov powerUpTimer, 0
    
    mov playerX, 40
    mov playerY, 20
    
    mov al, initGhostX
    mov ghostX, al
    mov al, initGhostY
    mov ghostY, al
    mov al, initGhost2X
    mov ghost2X, al
    mov al, initGhost2Y
    mov ghost2Y, al
    mov al, initGhost3X
    mov ghost3X, al
    mov al, initGhost3Y
    mov ghost3Y, al
    mov al, initGhost4X
    mov ghost4X, al
    mov al, initGhost4Y
    mov ghost4Y, al
   
    call InitializeLevel
    
    ret
InitializeGame ENDP

InitializeLevel PROC
    
    mov ecx, 80*30
    mov esi, 0
    clear_loop:
        mov dots[esi], 0
        mov powerPellets[esi], 0
        inc esi
    loop clear_loop
    
    
    mov ecx, 80*30
    mov esi, 0
fill_dots_loop:
 mov eax, esi
 mov edx, 0
  mov ebx, 80
  div ebx
   mov dh, al      
  mov dl, dl     
        
 cmp dh, 0
 je skip_dot
  cmp dh, 29
   je skip_dot
  cmp dl, 0
  je skip_dot
  cmp dl, 79
  je skip_dot
        
       
        call IsWallPosition
        jc skip_dot
        
      
        mov dots[esi], 1
        
    skip_dot:
        inc esi
    loop fill_dots_loop
    
   
    cmp currentLevel, 1
    je level1_pellets
    cmp currentLevel, 2
    je level2_pellets
    jmp level3_pellets
    
level1_pellets:
    jmp add_fruits
    
level2_pellets:
    mov esi, 10*80 + 10
    mov powerPellets[esi], 1
    mov esi, 10*80 + 70
    mov powerPellets[esi], 1
    mov esi, 20*80 + 10
    mov powerPellets[esi], 1
    mov esi, 20*80 + 70
    mov powerPellets[esi], 1
    jmp add_fruits
    
level3_pellets:
   
    mov esi, 5*80 + 15
    mov powerPellets[esi], 1
    mov esi, 5*80 + 65
    mov powerPellets[esi], 1
    mov esi, 15*80 + 15
    mov powerPellets[esi], 1
    mov esi, 15*80 + 65
    mov powerPellets[esi], 1
    mov esi, 25*80 + 40
    mov powerPellets[esi], 1
    
add_fruits:
    
    cmp currentLevel, 1
    je end_init
    
    cmp currentLevel, 2
    je add_level2_fruits
    
    
    mov esi, 15*80 + 40
    mov powerPellets[esi], 2  
    jmp end_init
    
add_level2_fruits:
    mov esi, 10*80 + 40
    mov powerPellets[esi], 3  
    
end_init:
    
    cmp currentLevel, 3
    jne normal_speed
    mov ghostSpeed, 2 
    ret
    
normal_speed:
    mov ghostSpeed, 1
    ret
InitializeLevel ENDP

IsWallPosition PROC
   
    push eax
    push ebx
    push edx

    
    cmp dl, 0
    je is_wall
    cmp dl, 79
    je is_wall
    cmp dh, 0
    je is_wall
    cmp dh, 29
    je is_wall

   
    call IsDigitArea
    jc is_wall

  
    clc
    jmp done_check

is_wall:
    stc

done_check:
    pop edx
    pop ebx
    pop eax
    ret
IsWallPosition ENDP

DrawMaze PROC
    
    mov ecx, 80
draw_top:
    mov dl, cl
    dec dl
    mov dh, 0
    call Gotoxy
    mov edx, OFFSET wall
    call WriteString
    loop draw_top

    mov ecx, 80
draw_bottom:
    mov dl, cl
    dec dl
    mov dh, 29
    call Gotoxy
    mov edx, OFFSET wall
    call WriteString
    loop draw_bottom

    mov ecx, 28
draw_left:
    mov dh, cl
    mov dl, 0
    call Gotoxy
    mov edx, OFFSET wall
    call WriteString
    loop draw_left

    mov ecx, 28
draw_right:
    mov dh, cl
    mov dl, 79
    call Gotoxy
    mov edx, OFFSET wall
    call WriteString
    loop draw_right

    
    call DrawRollNumberWalls

    ; Draw other game elements
    call DrawDots
    call DrawPowerPellets
    
    ret
DrawMaze ENDP

DrawLargeDigit PROC
    
 
   
    pushad
    mov ecx, 8       

draw_digit_row:
    push edx        
    call Gotoxy      
    
 
    mov edx, esi
    call WriteString
    
   
    pop edx
    inc dh
    add esi, 8       
    loop draw_digit_row

    popad
    ret
DrawLargeDigit ENDP


DrawRollNumberWalls PROC
   
    
    mov esi, OFFSET digit2
    mov dh, 5
    mov dl, 15
    call DrawLargeDigit

    
    mov esi, OFFSET digit5
    mov dh, 5
    mov dl, 23
    call DrawLargeDigit

   
    mov esi, OFFSET digit8
    mov dh, 5
    mov dl, 31
    call DrawLargeDigit

   
    mov esi, OFFSET digit4
    mov dh, 5
    mov dl, 39
    call DrawLargeDigit

    mov esi, OFFSET digit2
    mov dh, 15
    mov dl, 15
    call DrawLargeDigit

    mov esi, OFFSET digit5
    mov dh, 15
    mov dl, 23
    call DrawLargeDigit


    mov esi, OFFSET digit8
    mov dh, 15
    mov dl, 31
    call DrawLargeDigit

  
    mov esi, OFFSET digit4
    mov dh, 15
    mov dl, 39
    call DrawLargeDigit

    ret
DrawRollNumberWalls ENDP


DrawDots PROC
    mov esi, 0
    mov ecx, 80*30
    draw_dots_loop:
        mov eax, esi
        mov edx, 0
        mov ebx, 80
        div ebx
        mov dh, al
        mov dl, dl

      
        cmp dots[esi], 1
        jne skip_dot

       
        call IsWallPosition
        jc skip_dot

        call Gotoxy
        mov edx, OFFSET dot
        call WriteString

    skip_dot:
        inc esi
    loop draw_dots_loop
    ret
DrawDots ENDP

DrawPowerPellets PROC
    mov esi, 0
    mov ecx, 80*30
    draw_pellets_loop:
        mov eax, esi
        mov edx, 0
        mov ebx, 80
        div ebx
        mov dh, al
        mov dl, dl

        
        cmp powerPellets[esi], 1
        je draw_pellet
        cmp powerPellets[esi], 2
        je draw_cherry
        cmp powerPellets[esi], 3
        je draw_fruit
        jmp skip_pellet

    draw_pellet:
        call Gotoxy
        mov edx, OFFSET dot
        call WriteString
        jmp skip_pellet
        
    draw_cherry:
        call Gotoxy
        mov edx, OFFSET cherry
        call WriteString
        jmp skip_pellet
        
    draw_fruit:
        call Gotoxy
        mov edx, OFFSET fruit
        call WriteString
        
    skip_pellet:
        inc esi
    loop draw_pellets_loop
    ret
DrawPowerPellets ENDP



IsDigitArea PROC
 
    cmp dh, 5
    jb check_second_area
    cmp dh, 12
    ja check_second_area
    cmp dl, 15
    jb check_second_area
    cmp dl, 46
    ja check_second_area
    stc
    ret

check_second_area:
    
    cmp dh, 15
    jb not_digit_area
    cmp dh, 22
    ja not_digit_area
    cmp dl, 15
    jb not_digit_area
    cmp dl, 46
    ja not_digit_area
    stc
    ret

not_digit_area:
    clc
    ret
IsDigitArea ENDP


HandleInput PROC
  
    cmp al, 'p'
    jne check_movement
    
    ret
    
check_movement:
   
    cmp al, 'w'
    je set_up
    cmp al, 's'
    je set_down
    cmp al, 'a'
    je set_left
    cmp al, 'd'
    je set_right
    ret
    
set_up:
    mov playerDir, 'w'
    ret
set_down:
    mov playerDir, 's'
    ret
set_left:
    mov playerDir, 'a'
    ret
set_right:
    mov playerDir, 'd'
    ret
HandleInput ENDP


UpdateGame PROC
    call ClearPacman
    
   
    mov al, playerDir
    cmp al, 'w'
    je move_up
    cmp al, 's'
    je move_down
    cmp al, 'a'
    je move_left
    cmp al, 'd'
    je move_right
    ret
    
move_up:
    dec playerY
    call CheckWallCollision
    jc revert_up
    jmp check_collisions
move_down:
    inc playerY
    call CheckWallCollision
    jc revert_down
    jmp check_collisions
move_left:
    dec playerX
    call CheckWallCollision
    jc revert_left
    jmp check_collisions
move_right:
    inc playerX
    call CheckWallCollision
    jc revert_right
    jmp check_collisions
    
revert_up:
    inc playerY
    jmp check_collisions
revert_down:
    dec playerY
    jmp check_collisions
revert_left:
    inc playerX
    jmp check_collisions
revert_right:
    dec playerX
    
check_collisions:
    call CheckDotCollision
  
    call CheckGhostCollision
   
    
  
    mov eax, frameCount
    xor edx, edx
    mov ebx, ghostMoveInterval 
    div ebx
    cmp edx, 0
    jne skip_ghost_move
    
    call ClearGhosts
    call MoveGhosts
    
skip_ghost_move:
    ret
UpdateGame ENDP


GameLoop PROC
    call Clrscr
    call DrawMaze
    call DrawPlayerInfo
    
    
    mov frameCount, 0
    
game_loop:
    
    call ReadKey
    jz no_key_pressed
    
  
    push eax
    call HandleInput
    pop eax
    
no_key_pressed:
   
    cmp gamePaused, 1
    je skip_game_update
    
  
    inc frameCount
    
   
    mov eax, frameCount
    xor edx, edx
    mov ebx, 3  
    div ebx
    cmp edx, 0
    jne skip_game_update
    
    call UpdateGame
    
skip_game_update:
    call DrawGameElements
    
   
    cmp lives, 0
    jle game_over
    
    call CheckWinCondition
    cmp eax, 1
    je level_complete
    
  
    mov eax, moveDelay  
    call Delay
    
    jmp game_loop
    
game_over:
mov lives, 0
    ret
    call GameOverScreen
    ret
    
level_complete:
    call LevelComplete
    ret
GameLoop ENDP



DrawGameElements PROC
    call DrawPacman
    call DrawGhosts
    call DrawPlayerInfo
    ret
DrawGameElements ENDP

DrawPlayerInfo PROC
   
    mov dh, 0
    mov dl, 60
    call Gotoxy
    mov edx, OFFSET levelStr
    call WriteString
    movzx eax, currentLevel  
    call WriteDec
    
   
    mov dh, 0
    mov dl, 40
    call Gotoxy
    mov edx, OFFSET livesStr
    call WriteString
    movzx eax, lives        
    call WriteDec
    
   
    mov dh, 0
    mov dl, 20
    call Gotoxy
    mov edx, OFFSET highScoreStr
    call WriteString
    mov eax, highScore
    call WriteDec
    
  
   mov dh, 0
    mov dl, 40
    call Gotoxy
    mov edx, OFFSET livesStr
    call WriteString
    movzx eax, lives        
    call WriteDec
    
   
    mov dh, 0
    mov dl, 60
    call Gotoxy
    mov edx, OFFSET levelStr
    call WriteString
    mov al, currentLevel
    call WriteDec
    
    
    cmp powerUpActive, 0
    je no_power_up_display
    
    mov dh, 1
    mov dl, 0
    call Gotoxy
   
    call WriteString
    
   
    mov eax, 20
    sub eax, powerUpTimer
    call WriteDec
    mov al, 's'
    call WriteChar
    
no_power_up_display:
    ret
DrawPlayerInfo ENDP

ClearPacman PROC
    mov dh, playerY
    mov dl, playerX
    call Gotoxy
    mov edx, OFFSET empty
    call WriteString
    ret
ClearPacman ENDP

ClearGhosts PROC
    mov dh, ghostY
    mov dl, ghostX
    call Gotoxy
    mov edx, OFFSET empty
    call WriteString

    mov dh, ghost2Y
    mov dl, ghost2X
    call Gotoxy
    mov edx, OFFSET empty
    call WriteString

    mov dh, ghost3Y
    mov dl, ghost3X
    call Gotoxy
    mov edx, OFFSET empty
    call WriteString

    mov dh, ghost4Y
    mov dl, ghost4X
    call Gotoxy
    mov edx, OFFSET empty
    call WriteString
    ret
ClearGhosts ENDP

MovePacman PROC
    call ReadKey
    jz no_key

    cmp al, 'd'
    je move_right
    cmp al, 'w'
    je move_up
    cmp al, 's'
    je move_down
    cmp al, 'a'
    je move_left
    jmp no_key

move_right:
    inc playerX
    call CheckWallCollision
    jc revert_right
    jmp no_key

move_up:
    dec playerY
    call CheckWallCollision
    jc revert_up
    jmp no_key

move_down:
    inc playerY
    call CheckWallCollision
    jc revert_down
    jmp no_key

move_left:
    dec playerX
    call CheckWallCollision
    jc revert_left
    jmp no_key

revert_right:
    dec playerX
    jmp no_key
revert_up:
    inc playerY
    jmp no_key
revert_down:
    dec playerY
    jmp no_key
revert_left:
    inc playerX

no_key:
    ret
MovePacman ENDP

CheckWallCollision PROC
   
    cmp playerX, 0
    jle collision
    cmp playerX, 79
    jge collision
    cmp playerY, 0
    jle collision
    cmp playerY, 29
    jge collision

   
    mov dh, playerY
    mov dl, playerX
    call Gotoxy
    call ReadChar
    cmp al, '#'
    je collision
   
    clc
    ret

collision:
    stc
    ret
CheckWallCollision ENDP

MoveGhosts PROC
  
    cmp currentLevel, 1
    je level1_ghosts
    
    
level1_ghosts:
    call MoveGhostSimple
    call MoveGhost2Simple
    call MoveGhost3Simple
    call MoveGhost4Simple
    ret
    

MoveGhosts ENDP

MoveGhostSimple PROC
   
    mov eax, 10
    call RandomRange
    cmp eax, 3
    jg chase_player
    
  
    mov eax, 4
    call RandomRange
    cmp eax, 0
    je move_ghost_up
    cmp eax, 1
    je move_ghost_down
    cmp eax, 2
    je move_ghost_left
    jmp move_ghost_right
    
chase_player:
  
    mov al, playerX
    cmp ghostX, al
    jl move_ghost_right
    jg move_ghost_left
    
    mov al, playerY
    cmp ghostY, al
    jl move_ghost_down
    jg move_ghost_up
    ret

move_ghost_up:
    dec ghostY
    call CheckGhostWallCollision
    jc revert_ghost_up
    ret
    
move_ghost_down:
    inc ghostY
    call CheckGhostWallCollision
    jc revert_ghost_down
    ret
    
move_ghost_left:
    dec ghostX
    call CheckGhostWallCollision
    jc revert_ghost_left
    ret
    
move_ghost_right:
    inc ghostX
    call CheckGhostWallCollision
    jc revert_ghost_right
    ret

revert_ghost_up:
    inc ghostY
    ret
    
revert_ghost_down:
    dec ghostY
    ret
    
revert_ghost_left:
    inc ghostX
    ret
    
revert_ghost_right:
    dec ghostX
    ret
MoveGhostSimple ENDP

MoveGhost2Simple PROC
    
    mov eax, 3
    call RandomRange
    cmp eax, 0
    je random_move
    
    mov al, playerX
    cmp ghost2X, al
    jl move_ghost2_right
    jg move_ghost2_left
    jmp check_ghost2_y

random_move:
    mov eax, 4
    call RandomRange
    cmp eax, 0
    je move_ghost2_up
    cmp eax, 1
    je move_ghost2_down
    cmp eax, 2
    je move_ghost2_left
    jmp move_ghost2_right

move_ghost2_right:
    inc ghost2X
    call CheckGhostWallCollision
    jc revert_ghost2_right
    ret

move_ghost2_left:
    dec ghost2X
    call CheckGhostWallCollision
    jc revert_ghost2_left
    ret

check_ghost2_y:
    mov al, playerY
    cmp ghost2Y, al
    jl move_ghost2_down
    jg move_ghost2_up
    ret

move_ghost2_down:
    inc ghost2Y
    call CheckGhostWallCollision
    jc revert_ghost2_down
    ret

move_ghost2_up:
    dec ghost2Y
    call CheckGhostWallCollision
    jc revert_ghost2_up
    ret

revert_ghost2_right:
    dec ghost2X
    ret
revert_ghost2_left:
    inc ghost2X
    ret
revert_ghost2_down:
    dec ghost2Y
    ret
revert_ghost2_up:
    inc ghost2Y
    ret
MoveGhost2Simple ENDP

MoveGhost3Simple PROC
   
    mov al, playerY
    cmp ghost3Y, al
    jl move_ghost3_down
    jg move_ghost3_up
    jmp check_ghost3_x

move_ghost3_down:
    inc ghost3Y
    call CheckGhostWallCollision
    jc revert_ghost3_down
    ret

move_ghost3_up:
    dec ghost3Y
    call CheckGhostWallCollision
    jc revert_ghost3_up
    ret

check_ghost3_x:
    mov al, playerX
    cmp ghost3X, al
    jl move_ghost3_right
    jg move_ghost3_left
    ret

move_ghost3_right:
    inc ghost3X
    call CheckGhostWallCollision
    jc revert_ghost3_right
    ret

move_ghost3_left:
    dec ghost3X
    call CheckGhostWallCollision
    jc revert_ghost3_left
    ret

revert_ghost3_down:
    dec ghost3Y
    ret
revert_ghost3_up:
    inc ghost3Y
    ret
revert_ghost3_right:
    dec ghost3X
    ret
revert_ghost3_left:
    inc ghost3X
    ret
MoveGhost3Simple ENDP

MoveGhost4Simple PROC
    
    mov eax, 5
    call RandomRange
    cmp eax, 0
    jne random_move4
    
    
    mov al, playerX
    cmp ghost4X, al
    jl move_ghost4_right
    jg move_ghost4_left
    jmp check_ghost4_y

random_move4:
    mov eax, 4
    call RandomRange
    cmp eax, 0
    je move_ghost4_up
    cmp eax, 1
    je move_ghost4_down
    cmp eax, 2
    je move_ghost4_left
    jmp move_ghost4_right

move_ghost4_right:
    inc ghost4X
    call CheckGhostWallCollision
    jc revert_ghost4_right
    ret

move_ghost4_left:
    dec ghost4X
    call CheckGhostWallCollision
    jc revert_ghost4_left
    ret

check_ghost4_y:
    mov al, playerY
    cmp ghost4Y, al
    jl move_ghost4_down
    jg move_ghost4_up
    ret

move_ghost4_down:
    inc ghost4Y
    call CheckGhostWallCollision
    jc revert_ghost4_down
    ret

move_ghost4_up:
    dec ghost4Y
    call CheckGhostWallCollision
    jc revert_ghost4_up
    ret

revert_ghost4_right:
    dec ghost4X
    ret
revert_ghost4_left:
    inc ghost4X
    ret
revert_ghost4_down:
    dec ghost4Y
    ret
revert_ghost4_up:
    inc ghost4Y
    ret
MoveGhost4Simple ENDP

CheckGhostWallCollision PROC
   
  
    cmp ghostX, 0
    jle ghost_collision
    cmp ghostX, 79
    jge ghost_collision
    cmp ghostY, 0
    jle ghost_collision
    cmp ghostY, 29
    jge ghost_collision

   
    mov dh, ghostY
    mov dl, ghostX
    call Gotoxy
    call ReadChar
    cmp al, '#'
    je ghost_collision
    clc
    ret

ghost_collision:
    stc
    ret
CheckGhostWallCollision ENDP

DrawPacman PROC
   
    mov eax, frameCount
    xor edx, edx
    mov ebx, 1 
    div ebx
    cmp edx, 0
    jne skip_draw
    
    mov dh, playerY
    mov dl, playerX
    call Gotoxy
    mov edx, OFFSET pacman
    call WriteString
    
skip_draw:
    ret
DrawPacman ENDP

DrawGhosts PROC
    
    cmp powerUpActive, 0
    je normal_ghosts
    
    
    mov dh, ghostY
    mov dl, ghostX
    call Gotoxy
    mov edx, OFFSET ghostVulnerable
    call WriteString

    mov dh, ghost2Y
    mov dl, ghost2X
    call Gotoxy
    mov edx, OFFSET ghostVulnerable
    call WriteString

    mov dh, ghost3Y
    mov dl, ghost3X
    call Gotoxy
    mov edx, OFFSET ghostVulnerable
    call WriteString

    mov dh, ghost4Y
    mov dl, ghost4X
    call Gotoxy
    mov edx, OFFSET ghostVulnerable
    call WriteString
    ret
    
normal_ghosts:
    mov dh, ghostY
    mov dl, ghostX
    call Gotoxy
    mov edx, OFFSET ghost
    call WriteString

    mov dh, ghost2Y
    mov dl, ghost2X
    call Gotoxy
    mov edx, OFFSET ghost
    call WriteString

    mov dh, ghost3Y
    mov dl, ghost3X
    call Gotoxy
  
      mov edx, OFFSET ghost
    call WriteString

    mov dh, ghost4Y
    mov dl, ghost4X
    call Gotoxy
    mov edx, OFFSET ghost
    call WriteString
    ret
DrawGhosts ENDP

CheckDotCollision PROC
   
    movzx eax, playerY
    imul eax, 80         
    movzx ebx, playerX
    add eax, ebx

    cmp BYTE PTR dots[eax], 1
    jne no_dot
    
   
    mov BYTE PTR dots[eax], 0
    add score, 10
    
   
    mov eax, score
    cmp eax, highScore
   
    mov highScore, eax
    

    
no_dot:
    ret
CheckDotCollision ENDP





CheckGhostCollision PROC
   
    mov al, playerX
    cmp al, ghostX
    jne check_ghost2
    mov al, playerY
    cmp al, ghostY
    jne check_ghost2
    
   
    call HandleGhostCollision
    ret
    
check_ghost2:
    mov al, playerX
    cmp al, ghost2X
    jne check_ghost3
    mov al, playerY
    cmp al, ghost2Y
    jne check_ghost3
   
    call HandleGhostCollision
    ret
    
check_ghost3:
    mov al, playerX
    cmp al, ghost3X
    jne check_ghost4
    mov al, playerY
    cmp al, ghost3Y
    jne check_ghost4
    
   
    call HandleGhostCollision
    ret
    
check_ghost4:
    mov al, playerX
    cmp al, ghost4X
    jne no_collision
    mov al, playerY
    cmp al, ghost4Y
    jne no_collision
    
   
    call HandleGhostCollision
    
no_collision:
    ret
CheckGhostCollision ENDP

HandleGhostCollision PROC
    cmp powerUpActive, 0
    je player_hit
    

    call ClearGhosts
    
    
    mov al, initGhostX
    cmp ghostX, al
    jne not_ghost1
    mov al, initGhostY
    cmp ghostY, al
    jne not_ghost1
    
  
    mov al, initGhostX
    mov ghostX, al
    mov al, initGhostY
    mov ghostY, al
    mov frameCount, 0  
    jmp add_score
    
not_ghost1:
    mov al, initGhost2X
    cmp ghost2X, al
    jne not_ghost2
    mov al, initGhost2Y
    cmp ghost2Y, al
    jne not_ghost2
    
   
    mov al, initGhost2X
    mov ghost2X, al
    mov al, initGhost2Y
    mov ghost2Y, al
    mov frameCount, 0 
    jmp add_score
    
not_ghost2:
    mov al, initGhost3X
    cmp ghost3X, al
    jne not_ghost3
    mov al, initGhost3Y
    cmp ghost3Y, al
    jne not_ghost3
    
    
    mov al, initGhost3X
    mov ghost3X, al
    mov al, initGhost3Y
    mov ghost3Y, al
    mov frameCount, 0  
    jmp add_score
    
not_ghost3:
   
    mov al, initGhost4X
    mov ghost4X, al
    mov al, initGhost4Y
    mov ghost4Y, al
    mov frameCount, 0 
    
add_score:
    add score, 200
    
   
    call DrawGhosts
    ret
    
player_hit:
   
    call ClearGhosts
    
    mov al, lives
    dec al
    mov lives, al
    
  
    cmp al, 0
    jl game_over
    
  
    mov playerX, 40
    mov playerY, 20
    
   
    mov al, initGhostX
    mov ghostX, al
    mov al, initGhostY
    mov ghostY, al
    mov al, initGhost2X
    mov ghost2X, al
    mov al, initGhost2Y
    mov ghost2Y, al
    mov al, initGhost3X
    mov ghost3X, al
    mov al, initGhost3Y
    mov ghost3Y, al
    mov al, initGhost4X
    mov ghost4X, al
    mov al, initGhost4Y
    mov ghost4Y, al
    
    mov frameCount, 0
    
   
    call DrawPacman
    call DrawGhosts
    
 
    
game_over:
    
    ret
HandleGhostCollision ENDP


CheckWinCondition PROC
    
    mov ecx, 80*30
    mov esi, 0
check_dots_loop:
    cmp dots[esi], 1
    je still_dots_left
    inc esi
    loop check_dots_loop
    
   
    mov eax, 1
    ret
    
still_dots_left:
    mov eax, 0
    ret
CheckWinCondition ENDP

LevelComplete PROC
   
    call Clrscr
    mov dh, 12
    mov dl, 20
    call Gotoxy
    mov edx, OFFSET nextLevelStr
    call WriteString
    
 
    mov eax, 2000
    call Delay
    
   
    cmp currentLevel, 3
    jge game_won          
    
   
    mov al, currentLevel
    inc al
    mov currentLevel, al
    
    call InitializeLevel
    call GameLoop
    ret
    
game_won:
    call WinScreen
    ret
LevelComplete ENDP

GameOverScreen PROC
    call Clrscr
    mov dh, 12
    mov dl, 35
    call Gotoxy
    mov edx, OFFSET gameOverStr
    call WriteString
    
   
    call WriteHighScore
    
    mov dh, 15
    mov dl, 30
    call Gotoxy
    mov edx, OFFSET pressKeyStr
    call WriteString
    
    call ReadChar
    ret
GameOverScreen ENDP

WinScreen PROC
    call Clrscr
    mov dh, 12
    mov dl, 35
    call Gotoxy
    mov edx, OFFSET winStr
    call WriteString
    
    
    call WriteHighScore
    
    mov dh, 15
    mov dl, 30
    call Gotoxy
    mov edx, OFFSET pressKeyStr
    call WriteString
    
    call ReadChar
    ret
WinScreen ENDP


WriteHighScore PROC
    mov eax, score
    cmp eax, highScore
    jle no_new_high
    
    mov highScore, eax
    
   
    mov edx, OFFSET fileName
    call CreateOutputFile
    mov fileHandle, eax
    cmp eax, INVALID_HANDLE_VALUE
    je write_error
    
   
    mov eax, fileHandle
    mov edx, OFFSET scoreStr
    mov ecx, LENGTHOF scoreStr - 1
    call WriteToFile
    jc write_error
    
    mov eax, highScore
    mov edi, OFFSET fileBuffer
    call ConvertToDecimal
    
  
    mov eax, fileHandle
    mov edx, OFFSET fileBuffer
    mov ecx, eax  
    call WriteToFile
    jc write_error
    
   
    mov eax, fileHandle
    mov edx, OFFSET playerName
    mov ecx, nameLength
    call WriteToFile
    jc write_error
    
    
    mov eax, fileHandle
    call CloseFile
    ret
    
write_error:
   
    mov edx, OFFSET fileErrorStr
    call WriteString
    
    
    cmp fileHandle, 0
    je no_new_high
    mov eax, fileHandle
    call CloseFile
    
no_new_high:
    ret
WriteHighScore ENDP

ConvertToDecimal PROC
  
    push ebx
    push ecx
    push edx
    push edi
    
    mov ebx, 10
    xor ecx, ecx       
    
   
    test eax, eax
    jnz convert_loop
    mov byte ptr [edi], '0'
    inc edi
    inc ecx
    jmp done_conversion
    
convert_loop:
    xor edx, edx
    div ebx             
    add dl, '0'          
    push dx              
    inc ecx              
    test eax, eax      
    jnz convert_loop
    
   
    mov eax, ecx          
store_loop:
    pop dx
    mov [edi], dl
    inc edi
    loop store_loop
    
done_conversion:
    mov byte ptr [edi], 0 
    pop edi
    pop edx
    pop ecx
    pop ebx
    ret
ConvertToDecimal ENDP

ReadHighScores PROC
 
    mov edx, OFFSET fileName
    call OpenInputFile
    cmp eax, INVALID_HANDLE_VALUE
    je no_file
    
    mov fileHandle, eax
    
   
    mov edx, OFFSET fileBuffer
    mov ecx, SIZEOF fileBuffer - 1  
    call ReadFromFile
    jc file_error
    
   
    mov fileBuffer[eax], 0
    mov eax, fileHandle
    call CloseFile
   
    mov esi, OFFSET fileBuffer
    xor eax, eax
    xor ebx, ebx
    
parse_loop:
    mov bl, [esi]
    cmp bl, 0
    je parse_done
    cmp bl, '0'
    jb next_char
    cmp bl, '9'
    ja next_char
    
    
    sub bl, '0'
    imul eax, 10
    add eax, ebx
    inc esi
    jmp parse_loop
    
next_char:
    inc esi
    jmp parse_loop
    
parse_done:
    mov highScore, eax
    ret
    
file_error:
    mov eax, fileHandle
    call CloseFile
    
no_file:
    mov highScore, 0
    ret
ReadHighScores ENDP


END main
