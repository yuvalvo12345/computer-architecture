;yuval volevich [student ID removed] [course partner] [student ID removed]
DATA SEGMENT
       MSG DB 10, 'Please choose one of the following options:', 10 ;making the menu message veriable
       DB '1. Prime number checker', 10
       DB '2. Caesars shift coder', 10
       DB '3. Exit$'

       MSG1 DB 10, 'Enter a positive integer number N (255>N >2):', 10,'$' ;message for  option 1(prime number )
       NUMBER DW 0 ;variable for the number that the user will input for option 1
       MSG2 DB 10, 'Prime', 10,'$' ;prime case massege 
       MSG3 DB 10, 'NOT Prime', 10,'$' ;not prime case massege

       MSG4 DB 10, 'Type a string (only small characters in English)', 10,'$' ;message for option 2 asking for strimg input
       STRING1 DB 100 DUP(0)
       MSG5 DB 10, 'Enter one decimal digit (between 2 to 9)', 10,'$' ;message for option 2 asking for offset input
       OFFSET1 DB 1 ;variable for the offset number in option 2
       STRING2 DB 100 DUP(0) ;the upted string after the caesars shift coding

DATA ENDS

S SEGMENT STACK
       DB 10 DUP(0)
S ENDS

CODE SEGMENT
ASSUME CS: CODE, DS: DATA, SS: S
MAIN:  MOV AX, DATA
       MOV DS,AX

       ;BODY
      
       L1:CALL MENU
              CMP AL, '3' ;staring with checking option 3 (exit)
              JZ SOF ;ending the program only when the user chose 3

              CMP AL, '1' ;checking if we in option 1 case ---checking for prime number and printing the adjusted output
              JNZ L11  ;if not, jump to the next option
              ;USERS CHOICE IS 1
              CALL OPTION1
              JMP L1 ;jumping back to menu until exit not pressed yet

              L11:CMP AL,'2'       ;checking if we in option 2 case ---caesars shift coder
              JNZ L1;USERS CHOISE IS INVALID
              CALL OPTION2 ;calling for option 2 procedure
              JMP L1

       ;BODY

       SOF:  
       MOV AH, 4CH
       INT 21H

       ;shows menu to user and get his choice
       MENU PROC
              MOV DX, OFFSET MSG ;loading  address of the menu message into DX
              MOV AH, 9 ;printing function
              INT 21H 

              MOV AH, 1 ;input function
              INT 21H

              RET 
       MENU ENDP

       ;USERS CHOISE IS 1
       OPTION1 PROC
              MOV DX, OFFSET MSG1
              MOV AH, 9 ;print the message for option 1
              INT 21H

              MOV NUMBER, 0 ;the nuber we want to check (2<N<255)
              MOV AX, 0 ;will be used for the multiply order in  the loop

              MOV CX, 4;COUNTER FOR THE DIGITS INCLUDING . IN THE END 
              L2: MOV AH, 1
                     INT 21H
                      
                     CMP AL, '.'
                     JZ ENDL2 ;end of the nuber input

                     SUB AL, '0' ;turning from ascii to integer value
                     MOV BL, AL ;storing the cuurent digit we would like to add
                     MOV AX, NUMBER ;putting the value we have so far
                     MOV DL, 10 
                     MUL DL ;multypling DL*AL---->AL*10
                     ADD AL, BL ;adding the new digit to the number we have so far
                     MOV NUMBER, AX ;SAVING THE NEW NUMBER IN THE VARIABLE

                      
              LOOP L2        ;DECREASING CX AND JUMPING TO L2 
              ENDL2:   
              MOV BX, OFFSET NUMBER  
              PUSH BX ;pushing the  address of NUMBER to the stack for check procedure
              CALL CHECK;bx==1 then number is prime

              MOV CX, NUMBER
              
              MOV SI, 0 ;will be 
              L4:CMP SI, CX
              JZ SOF2

                     MOV DI, 0
                     L41:CMP DI, CX
                     JZ T
                            DEC CX;FOR CMP WITH SI AND DI

                            CMP BX, 1
                            JZ PRIME1

                            CMP SI, CX ;
                            JZ BINGO ; if we are in the last row we will print * for the non prime case
                            CMP SI, 0 ; if we are in the first row we will print * for the non prime case
                            JZ BINGO
                            CMP DI, CX ; if we are in the last column * for the non prime case will be printed
                            JZ BINGO
                            CMP DI, 0
                            JZ BINGO
                            MOV AH, 2 ;printing space
                            MOV DL, 32; space ascii code
                            INT 21H
                            MOV AH, 2
                            MOV DL, 32
                            INT 21H
                            JMP T11
                            BINGO:MOV AH, 2
                            MOV DL, '*' ;printing the SQUARE   out of * for the non prime case
                            INT 21H
                            MOV AH, 2 ;printing space
                            MOV DL, 32; space ascii code
                            INT 21H

                            JMP T11
                            PRIME1:
                            CMP DI, 0
                            JZ BINGO1 ;if we are in the first column we will print @ for the prime case
                            CMP SI, DI 
                            JZ BINGO1
                            CMP CX, SI; if we are in the last column we will print @ for the prime case
                            JZ BINGO1
                            
                            MOV AH, 2 
                            MOV DL, 32; space ascii code
                            INT 21H
                            MOV AH, 2 ;;printing space
                            MOV DL, 32 ; space ascii code
                            INT 21H
                            JMP T11 ;jumping to the next iteration
                            BINGO1:MOV AH, 2 ;prime number case -printing triangle out of @
                            MOV DL, '@'
                            INT 21H
                            MOV AH, 2; ;printing space
                            MOV DL, 32; space ascii code
                            INT 21H

                    T11:
                     INC CX  ;restoring the value of CX for the next iteration
                     INC DI ;increasing the column number
                     JMP L41 ;jumping to the next column
              T:MOV AH, 2 ;printing new line after each row
              MOV DL, 10 ;new line ascii code
              INT 21H

              INC SI ;increasing the row number
              JMP L4 ;jumping to the next row
              SOF2:
              RET
       OPTION1 ENDP
              
       ;if prime bx is 1 otherwise dx is 0
       CHECK PROC
              MOV BP, SP ;getting access to the stack
              MOV BX, [BP + 2] ;getting the address of the number to check from the stack
              MOV DX, [BX]; getting the number to check from the address we got from the stack

              MOV CX, DX ;initializing the divisor
              DEC CX ;decreasing the divisor by 1 to check from n-1
              L3:CMP CX,1 ;if we got to 1------> the number is prime 
              JE PRIME
                     MOV AX, DX ;putting the number we want to check in AX 
                     DIV CL ;dividing -----> AL/CL AH HOLS THE REMINDER
                     CMP AH, 0 ;IF AH IS 0 THE NUMBER IS NOT PRIME FOR SURE
                     JZ NOTPRIME 
              LOOP L3
              NOTPRIME:
              MOV DX, OFFSET MSG3 ;not prime case message
              MOV AH, 9 ;printing the not prime case message
              INT 21H

              MOV BX, 0 ;SETTING BX to 0 for in case the number is not prime
              JMP SOF1

              PRIME:
              MOV DX, OFFSET MSG2 ;prime case message
              MOV AH, 9; printing the prime case message
              INT 21H

              MOV BX, 1 ;SETTING BX to 1 for in case the number is prime
              SOF1:
              RET 2
       CHECK ENDP

       OPTION2 PROC
              MOV AH, 9
              MOV DX, OFFSET MSG4 ;asking for string input
              INT 21H

              MOV BX, OFFSET STRING1
              LOO1:MOV AH, 1
              INT 21H
              CMP AL, '.' ;checking if the string ended
              JZ Y1
              MOV [BX], AL ;storing the input string in STRING1
              INC BX ;moving to the next element in the string for the next character
              JMP LOO1
              Y1:MOV BYTE PTR [BX], '.' ;end of the string

              MOV AH, 9
              MOV DX, OFFSET MSG5
              INT 21H

              MOV AH, 7 ;input function without showing the input on the screen
              INT 21H
              SUB AL, '0' ;converting the ascii code to a number value
              MOV OFFSET1, AL

              MOV SI, OFFSET STRING1
              MOV DI, OFFSET STRING2
              LOO2:CMP BYTE PTR[SI], '.'
              JZ SOF3 
                     MOV AL, [SI]
                     ADD AL, OFFSET1
                     CMP AL, 'z' 
                     JBE NO
                     SUB AL, 26
                     NO:
                     MOV [DI], AL
              INC SI
              INC DI
              JMP LOO2
       SOF3:
       MOV BYTE PTR[DI], 10 ;new line after printing the wanted string
       INC DI
       MOV BYTE PTR[DI], '$' ;end of string 
       MOV AH, 9
       MOV DX, OFFSET STRING2 ;printing the new string 
       INT 21H
       RET
       OPTION2 ENDP
CODE ENDS
END MAIN
