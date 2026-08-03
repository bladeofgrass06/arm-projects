@ Program Name: lab4.s
@ Author: Noah Borden
@ Date: 03/25/2026
@ Email: nsb0019@uah.edu
@ Class: CS309-01 Spring 2026
@ Purpose: Prompt the user to input a number between 1 and 12; reject invalid output and close 
@ the program. Calculate the factorials of all the numbers from 1 to the number entered and 
@ output as a table.
@
@ These commands assemble, link, run and debug the code.
@ Student should change the following to match their code filename. 
@
@ gcc lab4.s -g -c -o lab4.o
@ gcc lab4.o -g -o lab4
@ ./lab4
@ gdb --args ./lab4 
@
@ In debug use the following when starting:
@ start
@ layout split
@ layout reg
@

.global main   @ Have to use main because of C library uses

main:

    PUSH {LR}   @ Save return to OS on stack

    @ Part I - Print prompts to screen and get n
    @
    @ This part of the program gives information about the program to the user, processes user 
    @ input, and catches invalid input. main prints strings to the screen telling the user what 
    @ to do. It then catches the input and stores it in r4. If the user input is invalid (less 
    @ than 1 or more than 12), then it branches to invalid. The counter (r5) is initiated to 1. 
    @ invalid prints an error message to the screen and exits the program. printf is used to 
    @ print the necessary strings to the screen and scanf is used to process user input.
    @ 
    @ Registers used:
    @     r0 = Strings printed to the screen  (intPrompt, intReturn, errorMessage, 
    @ factorialMessage, tableMessage)
    @     r0 = Format of user input           (intFormat: reads user input as a single number)
    @     r1 = register of intInput
    @     r4 = Number inputted by user
    @     r5 = Counter for factorial function

    LDR r0, =intPrompt
    BL  printf

    LDR r0, =intFormat
    LDR r1, =intInput
    BL  scanf

    LDR r4, =intInput
    LDR r4, [r4]

    CMP r4, #1
    BLT invalid
    CMP r4, #12
    BGT invalid

    LDR r0, =intReturn
    MOV r1, r4
    BL  printf

    LDR r0, =factorialMessage
    BL  printf

    LDR r0, =tableLegend
    BL  printf

    MOV r5, #1

factorial:

    @ Part II - Compute factorials
    @
    @ This part of the program calculates factorials given a number. factorial checks if the 
    @ counter is more than the user's number. If it is, the program exits. Otherwise, it 
    @ initializes r1 and r0. fact_loop actually computes the factorial. This function 
    @ recursively calls on itself while multiplying r0 by the counter which decreases by 1 each 
    @ loop. When the counter (r1) decreases to less than 1, fact_loop branches to print_table.
    @
    @ Registers used:
    @     r0 = Output of fact_loop
    @     r1 = Counter of fact_loop
    @     r4 = Number inputted by user
    @     r5 = Counter for factorial functon

    CMP r5, r4
    BGT exit

    MOV r1, r5
    MOV r0, #1

fact_loop:

    CMP r1, #1
    BLE print_table

    MUL r0, r0, r1
    SUB r1, r1, #1
    B   fact_loop

print_table:

    @ Part III - Print the table
    @
    @ This part of the program prints the main body of the table. The result of the fact_loop 
    @ output is stored in r6. After factorial terminates, two numbers are printed to the screen: 
    @ n, which is the current number of the counter (r5), and n!, which is the factorial of that 
    @ number according to fact_loop (r6). Whitespace characters are also printed between these 
    @ numbers to help with formatting. The counter (r5) is then increased by 1 and factorial is 
    @ called again.
    @
    @ Registers used:
    @     r0 = Strings/variables printed to the screen (whitespace1, intFormat, whitespace2, 
    @          endline)
    @     r1 = manipulates number read by intFormat
    @     r5 = Counter for factorial function
    @     r6 = Output of the current factorial call

    MOV r6, r0

    LDR r0, =whitespace1
    BL  printf

    LDR r0, =intFormat
    MOV r1, r5
    BL  printf

    LDR r0, =whitespace2
    BL  printf

    LDR r0, =intFormat
    MOV r1, r6
    BL  printf

    LDR r0, =endline
    BL  printf

    ADD r5, r5, #1
    B   factorial

invalid:

    LDR r0, =errorMessage
    BL  printf

exit:

    POP {PC}   @ Return to the OS

.data   @ Declare strings and variables as needed

.balign 4

@ Strings used to give information to the user
intPrompt:        .asciz "This program will print the factorial of the integers from 1 to a number you enter. Please enter an integer number from 1 to 12. "
intReturn:        .asciz "\nYou entered %d.\n"
errorMessage:     .asciz "\nError: input out of range (1-12).\n"
factorialMessage: .asciz "\nFollowing is the number and the product of the integers from 1 to n. \n"
tableLegend:      .asciz "\nNumber             n!\n\n"

@ Used for scanf function
intFormat:        .asciz "%d"
intInput:         .word  0

@ Used for formatting n and n!
whitespace1:      .asciz "  "
whitespace2:      .asciz "                "
endline:          .asciz "\n"

@ Let the assembler know these are the C library functions.

.global printf
@  To use printf:
@     r0 - Contains the starting address of the string to be printed. The string must conform to 
@     the C coding standards.
@     r1 - If the string contains an output parameter i.e., %d, %c, etc. register r1 must 
@     contain the value to be printed. 
@ When the call returns registers: r0, r1, r2, r3 and r12 are changed. 

.global scanf
@ To use scanf:
@     r0 - Contains the address of the input format string used to read the 
@ user input value. In this example it is numInputPattern.
@     r1 - Must contain the address where the input value is going to be stored. In this example 
@     memory location intInput declared in the .data section is being used.
@ When the call returns registers: r0, r1, r2, r3, and r12 are changed.

@ End of file. Leave a blank line after this line.
