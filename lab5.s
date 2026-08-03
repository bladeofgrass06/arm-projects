@ Program Name:  lab5.s
@ Author:        Noah Borden
@ Date:          04/08/2026
@ Email:         nsb0019@uah.edu
@ Class:         CS309-01 Spring 2026
@ Purpose:       Keep track of multiple items by using memory or the stack to save and restore
@                data values. The program simulates the operation of a gasoline pump. The
@                following procedure outlines the function of the program:
@
@                    1. Display the gallons go each grade and the money used for each grade.
@                    2. Prompt the user for which grade of gasoline to select.
@                    3. Prompt the user for amount of money to input.
@                        a. Reject input less than $1 or more than $50.
@                        b. If there is not enough gasoline for the given amount of money,
@                           reprompt the user for a lower amount of money.
@                    4. If a grade of gasoline has less than 1 gallon left, do not allow the
@                       user to select that grade. If all the gasoline has less than 1 gallon
@                       left, display the final inventory and the dollar amount dispensed per
@                       grade, and exit the program.
@                    5. The program should reject invalid input for the selection of grade and
@                       the amount of money to use.
@                    6. When a secret code is entered, display the current gasoline inventory
@                       and dollar amount dispensed per grade.
@
@                The price per gallon per type of gasoline is given in the following table:
@
@                    Grade       Price per gallon   Gallons per dollar
@                    -----------------------------------------------
@                    Regular     $2.50              0.4
@                    Mid-Grade   $3.33              0.3
@                    Premium     $5.00              0.2
@
@ These commands assemble, link, run and debug the code.
@ gcc lab5.s -g -c -o lab5.o
@ gcc lab5.o -g -o lab5
@ ./lab5
@ gdb --args ./lab5 
@
@ In debug use the following when starting:
@ start
@ layout split
@ layout reg

.global main

main:

    @ Part 1 - Start the program
    @
    @ Output the welcome message. Initialize the gallon inventory and dollars dispensed by
    @ gallon variables. Push them into the stack.
    @
    @ Registers used:
    @     r0 = strings to be printed to the screen
    @     r4 = count for regular gasoline
    @     r5 = count for mid-grade gasoline
    @     r6 = count for premium gasoline
    @     r7 = count for dollars dispensed by regular
    @     r8 = count for dollars dispensed by mid-grade
    @     r9 = count for dollars dispensed by premium

    PUSH {r4-r9,LR}

    LDR r0, =welcome
    BL  printf

    MOV r4, #500
    MOV r5, #500
    MOV r6, #500

    MOV r7, #0
    MOV r8, #0
    MOV r9, #0

display_table:

    @ Part 2 - Display the table
    @
    @ Print the legends and variables of the table. Branch to exit if all grades have less than
    @ one gallon.
    @
    @ Registers used:
    @     r0 = strings to be printed
    @     r1 = stores an integer
    @     r4 = count for regular gasoline
    @     r5 = count for mid-grade gasoline
    @     r6 = count for premium gasoline
    @     r7 = count for dollars dispensed by regular
    @     r8 = count for dollars dispensed by mid-grade
    @     r9 = count for dollars dispensed by premium

    LDR r0, =inventory
    BL  printf

    LDR r0, =regular1
    MOV r1, r4
    BL  printf

    LDR r0, =midgrade1
    MOV r1, r5
    BL  printf

    LDR r0, =premium1
    MOV r1, r6
    BL  printf

    LDR r0, =dollarAmount
    BL  printf

    LDR r0, =regular2
    MOV r1, r7
    BL  printf

    LDR r0, =midgrade2
    MOV r1, r8
    BL  printf

    LDR r0, =premium2
    MOV r1, r9
    BL  printf

check_for_exit:

    @ Part 3 - Check for an exit condition
    @
    @ If at least one grade of gasoline has at least one gallon, continue the program. Else,
    @ exit the program.
    @
    @ Registers used:
    @     r4 = count for regular gasoline
    @     r5 = count for mid-grade gasoline
    @     r6 = count for premium gasoline

    CMP r4, #10
    BGE get_grade

    CMP r5, #10
    BGE get_grade

    CMP r6, #10
    BGE get_grade

    B   exit

get_grade:

    @ Part 4 - Get the grade of gasoline to dispense
    @
    @ Prompt user to enter grade. Reject invalid choices and clear the buffer. Store the 
    @ character. Branch to different grades depending on the character inputted.
    @
    @ Registers used:
    @     r0 = strings to be used/printed
    @     r1 = stores a character
    @     r10 = stores character inputted by user.

    LDR r0, =grade
    BL  printf

    LDR r0, =charFormat
    LDR r1, =charInput
    BL  scanf

    LDR r1, =charInput
    LDR r10, [r1]

    CMP r10, #82
    BEQ regular_selected

    CMP r10, #77
    BEQ mid_selected

    CMP r10, #80
    BEQ premium_selected

    CMP r10, #73
    BEQ display_table

    LDR r0, =clearBuffer1
    LDR r1, =clearBuffer2
    BL  scanf

    LDR r0, =invalidGrade
    BL  printf
    B   get_grade

get_dollar:

    @ Part 5 - Get the money to input
    @
    @ Prompt user to input money. Reject invalid input. Branch to check_grade.
    @
    @ Registers used:
    @     r0 = strings to be used/printed
    @     r1 = stores an integer
    @     r2 = stores the integer inputted by the user

    LDR r0, =dollar
    BL  printf

    LDR r0, =intFormat
    LDR r1, =intInput
    BL  scanf

    LDR r2, =intInput
    LDR r2, [r2]

    CMP r2, #1
    BLT invalid_money

    CMP r2, #50
    BGT invalid_money

    B   check_grade

invalid_money:

    @ Part 5.1 - Reject invalid money input
    @
    @ Print error message. Clear the buffer. Branch back to receive new input.
    @
    @ Registers used:
    @     r0 = string to be printed

    LDR r0, =clearBuffer1
    LDR r1, =clearBuffer2
    BL  scanf

    LDR r0, =invalidMoney
    BL  printf
    B   get_dollar

regular_selected:

    @ Part 4.1 - Notify user of grade selection
    @
    @ Print string to screen and branch back to get_grade if there is not enough gasoline to 
    @ dispense. Print string to screen that notifies user that regular grade was selected.
    @ Branch to get_dollar.
    @
    @ Registers used:
    @     r0 = string to be printed
    @     r4 = count for regular gasoline

    CMP r4, #10
    BLT no_gasoline

    LDR r0, =returnR
    BL  printf
    B   get_dollar

mid_selected:

    @ Part 4.2 - Notify user of grade selection
    @
    @ Print string to screen and branch back to get_grade if there is not enough gasoline to 
    @ dispense. Print string to screen that notifies user that mid-grade grade was selected. 
    @ Branch to get_dollar.
    @
    @ Registers used:
    @     r0 = string to be printed
    @     r5 = count for mid-grade gasoline

    CMP r5, #10
    BLT no_gasoline

    LDR r0, =returnM
    BL  printf
    B   get_dollar

premium_selected:

    @ Part 4.3 - Notify user of grade selection
    @
    @ Print string to screen and branch back to get_grade if there is not enough gasoline to 
    @ dispense. Print string to screen that notifies user that premium grade was selected. 
    @ Branch to get_dollar.
    @
    @ Registers used:
    @     r0 = string to be printed
    @     r6 = count for premium gasoline

    CMP r6, #10
    BLT no_gasoline

    LDR r0, =returnP
    BL  printf
    B   get_dollar

no_gasoline:

    @ Part 4.4 - Return if not enough gasoline
    @
    @ Print a string to the screen notifying the user that there is an insufficient amount of 
    @ gasoline to dispense and branch back to get_grade.
    @
    @ Registers used:
    @     r0 = string to be printed

    LDR r0, =noGasoline
    BL  printf
    B   get_grade

check_grade:

    @ Part 5.4 - Check which grade to select
    @
    @ Compare the ASCII value of the character inputted and branch as such.
    @
    @ Registers used:
    @     r1 = stores character inputted by user.

    CMP r10, #82
    BEQ dispense_regular

    CMP r10, #77
    BEQ dispense_mid

    CMP r10, #80
    BEQ dispense_premium

dispense_regular:

    @ Part 4.5 - Dispense regular grade
    @
    @ Find how many gallons will be dispensed per the inputted money and the gallons per dollar.
    @ If there is not enough, reject input. If there is enough, subtract the gallons to be
    @ dispensed by the total amount of gallons. Add the inputted money to the dollars dispensed
    @ by grade variable. Tell user how many gallons were dispensed and branch back to the first
    @ loop.
    @
    @ Registers used:
    @     r0 = string to be printed
    @     r1 = stores an integer
    @     r2 = money inputted by user
    @     r3 = gallons dispensed per dollar
    @     r4 = count for regular gasoline
    @     r7 = count for dollars dispensed by regular

    MOV  r3,#4
    MUL  r3,r2,r3

    PUSH {r3}

    CMP  r3,r4
    BGT  less_money

    SUB  r4,r4,r3

    POP  {r3}

    ADD  r7,r7,r2

    MOV  r1,r3
    LDR  r0, =dispense
    BL   printf

    B    check_for_exit

dispense_mid:

    @ Part 4.6 - Dispense mid-grade grade
    @
    @ Find how many gallons will be dispensed per the inputted money and the gallons per dollar.
    @ If there is not enough, reject input. If there is enough, subtract the gallons to be
    @ dispensed by the total amount of gallons. Add the inputted money to the dollars dispensed
    @ by grade variable. Tell user how many gallons were dispensed and branch back to the first
    @ loop.
    @
    @ Registers used:
    @     r0 = string to be printed
    @     r1 = stores an integer
    @     r2 = money inputted by user
    @     r3 = gallons dispensed per dollar
    @     r5 = count for mid-grade gasoline
    @     r8 = count for dollars dispensed by mid-grade

    MOV  r3,#3
    MUL  r3,r2,r3

    PUSH {r3}

    CMP  r3,r5
    BGT  less_money

    SUB  r5,r5,r3

    POP  {r3}

    ADD  r8,r8,r2

    MOV  r1,r3
    LDR  r0, =dispense
    BL   printf

    B    check_for_exit

dispense_premium:

    @ Part 4.7 - Dispense premium grade
    @
    @ Find how many gallons will be dispensed per the inputted money and the gallons per dollar.
    @ If there is not enough, reject input. If there is enough, subtract the gallons to be
    @ dispensed by the total amount of gallons. Add the inputted money to the dollars dispensed
    @ by grade variable. Tell user how many gallons were dispensed and branch back to the first
    @ loop.
    @
    @ Registers used:
    @     r0 = string to be printed
    @     r1 = stores an integer
    @     r2 = money inputted by user
    @     r3 = gallons dispensed per dollar
    @     r6 = count for premium gasoline
    @     r9 = count for dollars dispensed by premium

    MOV  r3,#2
    MUL  r3,r2,r3

    PUSH {r3}

    CMP  r3,r6
    BGT  less_money

    SUB  r6,r6,r3

    POP  {r3}

    ADD  r9,r9,r2

    MOV  r1,r3
    LDR  r0, =dispense
    BL   printf

    B    check_for_exit

less_money:

    @ Part 5.2 - Notify that there is not enough gallons to dispense
    @
    @ Print an error message for an insufficient amount of gasoline to dispense. Clear the
    @ buffer. Return to the get_dollar branch
    @
    @ Registers used:
    @     r0 = string to be printed
    @     r3 = gallons dispensed per dollar

    POP {r3}

    LDR r0, =clearBuffer1
    LDR r1, =clearBuffer2
    BL  scanf

    LDR r0, =less
    BL  printf
    B   get_dollar

exit:

    @ Part 6 - Exit the program
    @
    @ Print the final iteration of the table. Pop the variables from the stack. Return control
    @ to the OS.
    @
    @ Registers used:
    @     r0 = strings to be printed to the screen
    @     r1 = stores an integer
    @     r4 = count for regular gasoline
    @     r5 = count for mid-grade gasoline
    @     r6 = count for premium gasoline

    LDR r0, =inventory
    BL  printf

    LDR r0, =regular1
    MOV r1, r4
    BL  printf

    LDR r0, =midgrade1
    MOV r1, r5
    BL  printf

    LDR r0, =premium1
    MOV r1, r6
    BL  printf

    LDR r0, =dollarAmount
    BL  printf

    LDR r0, =regular2
    MOV r1, r7
    BL  printf

    LDR r0, =midgrade2
    MOV r1, r8
    BL  printf

    LDR r0, =premium2
    MOV r1, r9
    BL  printf

    POP {r4-r9,PC}

.data

.balign 4

@ Declare the necessary strings

welcome:        .asciz "Welcome to the gasoline pump!\n"

inventory:      .asciz "The current gasoline inventory (in tenths of gallons) is:\n\n"

regular1:       .asciz "Regular      %d\n"
midgrade1:      .asciz "Mid-Grade    %d\n"
premium1:       .asciz "Premium      %d\n\n"

dollarAmount:   .asciz "Dollar amount dispensed per grade:\n\n"

regular2:       .asciz "Regular     $%d\n"
midgrade2:      .asciz "Mid-Grade   $%d\n"
premium2:       .asciz "Premium     $%d\n\n"

grade:          .asciz "Select gasoline grade (R, M, P): "

invalidGrade:   .asciz "Invalid grade. Enter R, M, or P.\n"

returnR:        .asciz "Regular selected.\n\n"
returnM:        .asciz "Mid-grade selected.\n\n"
returnP:        .asciz "Premium selected.\n\n"

noGasoline:     .asciz "There is not enough gasoline to dispense. Choose another grade.\n"

dollar:         .asciz "Enter dollar amount ($1-$50): "

invalidMoney:   .asciz "Invalid amount. Must be between $1 and $50.\n"

less:           .asciz "Not enough gasoline. Enter smaller amount.\n"

dispense:       .asciz "%d tenths of a gallon dispensed.\n\n"

charFormat:     .asciz " %c"
charInput:      .word  0

intFormat:      .asciz " %d"
intInput:       .word  0 

clearBuffer1:   .asciz "%[^\n]" 
clearBuffer2:   .skip 100*4

.global printf
@  To use printf:
@     r0 - Contains the starting address of the string to be printed. The string
@          must conform to the C coding standards.
@     r1 - If the string contains an output parameter i.e., %d, %c, etc. register
@          r1 must contain the value to be printed. 
@ When the call returns registers: r0, r1, r2, r3 and r12 are changed. 

.global scanf
@  To use scanf:
@      r0 - Contains the address of the input format string used to read the user
@           input value. In this example it is numInputPattern.  
@      r1 - Must contain the address where the input value is going to be stored.
@           In this example memory location intInput declared in the .data section
@           is being used.  
@ When the call returns registers: r0, r1, r2, r3 and r12 are changed.
@ Important Notes about scanf:

@ End of code and end of file. Leave a blank line after this.
