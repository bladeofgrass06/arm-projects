@ Program Name: ARMtemplate.s
@ Author: Noah Borden
@ Date: 03/15/2026
@ Email: nsb0019@uah.edu
@ Class: CS309-01 Spring 2026
@ Purpose: Prompt user to input a number. Tell the user if the number is less than 100 or more  @ than or equal to 100. Prompt user to input a character. Tell the user if it is a lowercase or @ uppercase letter. Otherwise, tell the user that it is a special character.
@
@ These commands assemble, link, run and debug the code.
@ Student should change the following to match their code filename. 
@
@ gcc ARMtemplate.s -g -c -o ARMtemplate.o
@ gcc ARMtemplate.o -g -o ARMtemplate
@ ./ARMtemplate
@ gdb --args ./ARMtemplate 
@
@ In debug use the following when starting:
@ start
@ layout split
@ layout reg
@

.equ READERROR, 0        @ Used to process invalid inputs

.global main

main:

@ Save return to OS on stack.
PUSH {LR}

get_int_input:

@ Ask the user to enter a number.

    LDR r0, =intPrompt        @ Put the address of my string into the first parameter
    BL  printf                @ Call the C printf to display input prompt.

@ Set up r0 with the address of input pattern.
@ scanf puts the input value at the address stored in r1. We are going to use the address for   @ our declared variable in the data section - intInput. After the call to scanf the input is 
@ at the address pointed to by r1 which in this case will be intInput.

    LDR r0, =intPattern        @ Setup to read in one number.
    LDR r1, =intInput          @ load r1 with the address of where the input value will be
                               @ stored.
    BL  scanf                  @ scan the keyboard.
    CMP r0, #READERROR         @ Check for a read error.
    BEQ int_read_error         @ If there was a read error go handle it.
    LDR r1, =intInput          @ Have to reload r1 because it gets wiped out.
    LDR r1, [r1]               @ Read the contents of intInput and store in r1 so that it can be
                               @ printed.

@ Print the input out as a number.
@ r1 contains the value input to keyboard.

    LDR r0, =intReturn
    BL  printf
    B   get_int_state

int_read_error:

@ Got a read error from the scanf routine. Clear out the input buffer then branch back for the  @ user to enter a value. Since an invalid entry was made we now have to clear out the input     @ buffer by reading with this format %[^\n] which will read the buffer until the user presses   @ the CR.

    LDR r0, =strPattern
    LDR r1, =strInputError        @ Put address into r1 for read.
    BL  scanf                     @ scan the keyboard.

@ Not going to do anything with the input. This just cleans up the input buffer.
@ The input buffer should now be clear so get another input.

    B get_int_input

get_int_state:

    LDR r1, =intInput      @ Load the address of the variable intInput into r1
    LDR r1, [r1]           @ Dereference the address to get the actual integer value stored in
                           @ intInput

    CMP r1, #100           @ Compare the value in r1 with 100
    BLT less_than          @ If r1 < 100, branch to the less_than label
    BGE greater_equal      @ If r1 >= 100, branch to the greater_equal label

less_than:

    LDR r0, =lessThan      @ Load the address of the string "lessThan" into r0 (argument for
                           @ printf)
    BL  printf             @ Call printf to print the message
    B   get_char_input     @ Branch to get_char_input to continue program execution

greater_equal:

    LDR r0, =greaterEqual  @ Load the address of the string "greaterEqual" into r0 (argument for
                           @ printf)
    BL  printf             @ Call printf to print the message



get_char_input:

@ Ask the user to enter a number.

    LDR r0, =charPrompt        @ Put the address of my string into the first parameter
    BL  printf                 @ Call the C printf to display input prompt.

@ Set up r0 with the address of input pattern.
@ scanf puts the input value at the address stored in r1. We are going to use the address for   @ our declared variable in the data section - charInput. After the call to scanf the input @ is 
@ at the address pointed to by r1 which in this case will be charInput.

    LDR r0, =charPattern        @ Setup to read in one number.
    LDR r1, =charInput          @ load r1 with the address of where the input value will be
                                @ stored.
    BL  scanf                   @ scan the keyboard.
    CMP r0, #READERROR          @ Check for a read error.
    BEQ char_read_error         @ If there was a read error go handle it.
    LDR r1, =charInput          @ Have to reload r1 because it gets wiped out.
    LDR r1, [r1]                @ Read the contents of intInput and store in r1 so that it can
                                @ be printed.

@ Print the input out as a number.
@ r1 contains the value input to keyboard.

    LDR r0, =charReturn
    BL  printf
    B   get_char_state

char_read_error:

@ Got a read error from the scanf routine. Clear out the input buffer then branch back for the  @ user to enter a value. Since an invalid entry was made we now have to clear out the input     @ buffer by reading with this format %[^\n] which will read the buffer until the user presses   @ the CR.

    LDR r0, =strPattern
    LDR r1, =strInputError        @ Put address into r1 for read.
    BL  scanf                     @ scan the keyboard.

@ Not going to do anything with the input. This just cleans up the input buffer.
@ The input buffer should now be clear so get another input.

    B get_char_input

get_char_state:

    LDR r1, =charInput        @ Load the address of the variable charInput into r1
    LDR r1, [r1]              @ Load the actual character value stored at charInput into r1

    CMP r1, #65        @ Compare the character value with 65 ('A')
    BLT special        @ If value < 'A', it is not a letter -> branch to special

    CMP r1, #91          @ Compare with 91 ('Z' + 1)
    BLT uppercase        @ If value < 91, it is between 'A' and 'Z' -> uppercase letter

    CMP r1, #97        @ Compare with 97 ('a')
    BLT special        @ If value < 'a' but >= 'Z' + 1 -> special character

    CMP r1, #123         @ Compare with 123 ('z' + 1)
    BLT lowercase        @ If value < 123, it is between 'a' and 'z' -> lowercase letter

    CMP r1, #127        @ Compare with 127 (end of standard ASCII range)
    BLT special         @ If value < 127 but not a letter -> special character

lowercase:

    LDR r0, =isLowercase        @ Load address of the string "lowercase" into r0
    BL  printf                  @ Call printf to display the lowercase message
    B   exit                    @ Branch to exit after printing

uppercase:

    LDR r0, =isUppercase     @ Load address of the string "uppercase" into r0
    BL  printf               @ Call printf to display the uppercase message
    B   exit                 @ Branch to exit after printing

special:

    LDR r0, =isSpecial       @ Load address of the string "special" into r0
    BL  printf               @ Call printf to display the special character message



exit:

@ End of my code. Force the exit and return control to OS

@ Return to the OS.
POP {PC}

.data
@ Declare the strings and data needed

.balign 4
intPrompt:    .asciz "Input an integer: "

.balign 4
intReturn:    .asciz "The integer you inputed is %d. \n"

.balign 4
lessThan:     .asciz "The integer you inputed is less than 100. \n"

.balign 4
greaterEqual: .asciz "The integer you inputed is more than or equal to 100. \n"



.balign 4
charPrompt:  .asciz "Input a character: "

.balign 4
charReturn:  .asciz "The character you inputed is %c. \n"

.balign 4
isLowercase: .asciz "The character you inputed is a lowercase letter. \n"

.balign 4
isUppercase: .asciz "The character you inputed is an uppercase letter. \n"

.balign 4
isSpecial:   .asciz "The character you inputed is a special character. \n"

@ Format pattern for scanf calls

.balign 4
intPattern: .asciz "%d"

.balign 4
intInput:   .word 0



.balign 4
charPattern: .asciz " %c"

.balign 4
charInput:   .word 0



.balign 4
strPattern:    .asciz "%[^\n]"

.balign 4
strInputError: .word 100*4



@ Let the assembler know these are the C library functions.

.global printf
@ To use printf:
@ r0 - Contains the starting address of the string to be printed. The string
@ must conform to the C coding standards.
@ r1 - If the string contains an output parameter i.e., %d, %c, etc. register
@ r1 must contain the value to be printed.
@ When the call returns registers: r0, r1, r2, r3 and r12 are changed.

.global scanf
@ To use scanf:
@ r0 - Contains the address of the input format string used to read the user
@ input value. In this example it is numInputPattern.
@ r1 - Must contain the address where the input value is going to be stored.
@ In this example memory location intInput declared in the .data section
@ is being used.
@ When the call returns registers: r0, r1, r2, r3 and r12 are changed.
@ Important Notes about scanf:
@ If the user entered an input that does NOT conform to the input pattern,
@ then register r0 will contain a 0. If it is a valid format
@ then r0 will contain a 1. The input buffer will NOT be cleared of the invalid
@ input so that needs to be cleared out before attempting anything else.
@
@ Additional notes about scanf and the input patterns:
@ 1. If the pattern is %s or %c it is not possible for the user input to generate
@ and error code. Anything that can be typed by the user on the keyboard
@ will be accepted by these two input patterns.
@ 2. If the pattern is %d and the user input 12.123 scanf will accept the 12 as
@ valid input and leave the .123 in the input buffer.
@ 3. If the pattern is "%c" any white space characters are left in the input
@ buffer. In most cases user entered carrage return remains in the input buffer
@ and if you do another scanf with "%c" the carrage return will be returned.
@ To ignore these "white" characters use " %c" as the input pattern. This will
@ ignore any of these non-printing characters the user may have entered.
@

@ End of code and end of file. Leave a blank line after this.
