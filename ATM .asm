.MODEL SMALL
.STACK 100H

.DATA

pins           DW 1234, 2222, 3333
balances       DW 5000, 7000, 10000
dailyWithdrawn DW 0, 0, 0

activeOffset DW 0
attempts     DB 3
amount       DW 0
newPin       DW 0

inputValid  DB 1
inputDigits DB 0

welcomeMsg DB 13,10,'****************************************',13,10
           DB '*      SMART ATM MANAGEMENT SYSTEM     *',13,10
           DB '*          Welcome to My Bank          *',13,10
           DB '****************************************',13,10,'$'
loginMsg DB 13,10,'Enter your 4-digit PIN: $'
wrongMsg DB 13,10,'Incorrect or invalid PIN!',13,10,'$'
blockedMsg DB 13,10,'Maximum attempts reached. Access blocked.',13,10,'$'
successMsg DB 13,10,'Login successful!',13,10,'$'

menuMsg DB 13,10,'****************************************',13,10
        DB '*             ATM MAIN MENU            *',13,10
        DB '****************************************',13,10
        DB '*  1. Account Information              *',13,10
        DB '*  2. Balance Inquiry                  *',13,10
        DB '*  3. Cash Deposit                     *',13,10
        DB '*  4. Cash Withdrawal                  *',13,10
        DB '*  5. Change PIN                       *',13,10
        DB '*  6. Logout                           *',13,10
        DB '*  7. Exit                             *',13,10
        DB '****************************************',13,10
        DB 'Enter your choice (1-7): $'

accountMsg DB 13,10,'===== ACCOUNT INFORMATION =====',13,10,'$'
nameMsg DB 'Account Holder: $'
numberMsg DB 13,10,'Account Number: $'
balanceMsg DB 13,10,'Current Balance: Rs. $'

user1 DB 'Zahra$'
user2 DB 'Ali$'
user3 DB 'Sara$'

number1 DB '123456$'
number2 DB '234567$'
number3 DB '345678$'

depositMsg DB 13,10,'Enter deposit amount (1-9999): Rs. $'
withdrawMsg DB 13,10,'Enter withdrawal amount (1-9999): Rs. $'
pinMsg DB 13,10,'Enter new 4-digit PIN: $'
confirmMsg DB 13,10,'Confirm new 4-digit PIN: $'

depositSuccess DB 13,10,'Deposit successful!',13,10,'$'
withdrawSuccess DB 13,10,'Withdrawal successful!',13,10,'$'
pinSuccess DB 13,10,'PIN changed successfully!',13,10,'$'

insufficientMsg DB 13,10,'Insufficient balance!',13,10,'$'
limitMsg DB 13,10,'Daily withdrawal limit of Rs. 5000 exceeded!',13,10,'$'
invalidMsg DB 13,10,'Invalid input! Enter 1 to 4 digits only.',13,10,'$'
balanceFullMsg DB 13,10,'Deposit rejected: balance would exceed 65535.',13,10,'$'
pinMismatch DB 13,10,'PIN confirmation does not match!',13,10,'$'
pinUsedMsg DB 13,10,'This PIN is already used by another account.',13,10,'$'

logoutMsg DB 13,10,'You have logged out successfully.',13,10,'$'
exitMsg DB 13,10,'Thank you for using Smart ATM!',13,10,'$'

.CODE

MAIN PROC

    MOV AX, @DATA
    MOV DS, AX

    MOV AH, 06H
    MOV AL, 0
    MOV BH, 1FH
    MOV CX, 0000H
    MOV DX, 184FH
    INT 10H

    MOV AH, 02H
    MOV BH, 0
    MOV DH, 0
    MOV DL, 0
    INT 10H

START:

    MOV attempts, 3

    LEA DX, welcomeMsg
    MOV AH, 09H
    INT 21H

LOGIN:

    LEA DX, loginMsg
    MOV AH, 09H
    INT 21H

    CALL READ_NUM

    CMP inputValid, 1
    JNE LOGIN_FAILED

    CMP inputDigits, 4
    JNE LOGIN_FAILED

    MOV BX, 0
    MOV CX, 3

CHECK_PIN:

    MOV DX, pins[BX]
    CMP AX, DX
    JE LOGIN_SUCCESS

    ADD BX, 2
    LOOP CHECK_PIN

LOGIN_FAILED:

    DEC attempts

    LEA DX, wrongMsg
    MOV AH, 09H
    INT 21H

    CMP attempts, 0
    JNE LOGIN

    LEA DX, blockedMsg
    MOV AH, 09H
    INT 21H

    JMP EXIT_PROGRAM

LOGIN_SUCCESS:

    MOV activeOffset, BX

    LEA DX, successMsg
    MOV AH, 09H
    INT 21H

MAIN_MENU:

    LEA DX, menuMsg
    MOV AH, 09H
    INT 21H

    CALL READ_NUM

    CMP inputValid, 1
    JNE INVALID_CHOICE

    CMP AX, 1
    JNE CHECK_2
    JMP ACCOUNT_INFO
CHECK_2:

    CMP AX, 2
    JNE CHECK_3
    JMP BALANCE_INQUIRY
CHECK_3:

    CMP AX, 3
    JNE CHECK_4
    JMP CASH_DEPOSIT
CHECK_4:

    CMP AX, 4
    JNE CHECK_5
    JMP CASH_WITHDRAWAL
CHECK_5:

    CMP AX, 5
    JNE CHECK_6
    JMP CHANGE_PIN
CHECK_6:

    CMP AX, 6
    JNE CHECK_7
    JMP LOGOUT
CHECK_7:

    CMP AX, 7
    JNE INVALID_CHOICE
    JMP EXIT_PROGRAM

INVALID_CHOICE:

    LEA DX, invalidMsg
    MOV AH, 09H
    INT 21H

    JMP MAIN_MENU

ACCOUNT_INFO:

    LEA DX, accountMsg
    MOV AH, 09H
    INT 21H

    LEA DX, nameMsg
    MOV AH, 09H
    INT 21H

    CMP activeOffset, 0
    JNE CHECK_USER2
    JMP SHOW_USER1
CHECK_USER2:

    CMP activeOffset, 2
    JNE SHOW_USER3
    JMP SHOW_USER2
SHOW_USER3:

    LEA DX, user3
    JMP DISPLAY_NAME

SHOW_USER1:

    LEA DX, user1
    JMP DISPLAY_NAME

SHOW_USER2:

    LEA DX, user2

DISPLAY_NAME:

    MOV AH, 09H
    INT 21H

    LEA DX, numberMsg
    MOV AH, 09H
    INT 21H

    CMP activeOffset, 0
    JNE CHECK_NUMBER2
    JMP SHOW_NUMBER1
CHECK_NUMBER2:

    CMP activeOffset, 2
    JNE SHOW_NUMBER3
    JMP SHOW_NUMBER2
SHOW_NUMBER3:

    LEA DX, number3
    JMP DISPLAY_NUMBER

SHOW_NUMBER1:

    LEA DX, number1
    JMP DISPLAY_NUMBER

SHOW_NUMBER2:

    LEA DX, number2

DISPLAY_NUMBER:

    MOV AH, 09H
    INT 21H

    LEA DX, balanceMsg
    MOV AH, 09H
    INT 21H

    MOV SI, activeOffset
    MOV AX, balances[SI]

    CALL PRINT_NUM

    JMP MAIN_MENU

BALANCE_INQUIRY:

    LEA DX, balanceMsg
    MOV AH, 09H
    INT 21H

    MOV SI, activeOffset
    MOV AX, balances[SI]

    CALL PRINT_NUM

    JMP MAIN_MENU

CASH_DEPOSIT:

    LEA DX, depositMsg
    MOV AH, 09H
    INT 21H

    CALL READ_NUM

    CMP inputValid, 1
    JE DEP_OK1
    JMP INVALID_AMOUNT
DEP_OK1:

    CMP inputDigits, 0
    JNE DEP_OK2
    JMP INVALID_AMOUNT
DEP_OK2:

    CMP AX, 0
    JNE DEP_OK3
    JMP INVALID_AMOUNT
DEP_OK3:
    MOV amount, AX
    MOV SI, activeOffset

    MOV AX, balances[SI]
    ADD AX, amount

    JC BALANCE_FULL

    MOV balances[SI], AX

    LEA DX, depositSuccess
    MOV AH, 09H
    INT 21H

    JMP BALANCE_INQUIRY

BALANCE_FULL:

    LEA DX, balanceFullMsg
    MOV AH, 09H
    INT 21H

    JMP MAIN_MENU

CASH_WITHDRAWAL:

    LEA DX, withdrawMsg
    MOV AH, 09H
    INT 21H

    CALL READ_NUM

    CMP inputValid, 1
    JNE INVALID_AMOUNT

    CMP inputDigits, 0
    JE INVALID_AMOUNT

    CMP AX, 0
    JE INVALID_AMOUNT

    MOV amount, AX
    MOV SI, activeOffset

    MOV BX, amount
    MOV AX, balances[SI]

    CMP AX, BX
    JB INSUFFICIENT

    MOV AX, dailyWithdrawn[SI]
    ADD AX, BX

    JC LIMIT_EXCEEDED

    CMP AX, 5000
    JA LIMIT_EXCEEDED

    MOV dailyWithdrawn[SI], AX

    MOV AX, balances[SI]
    SUB AX, BX

    MOV balances[SI], AX

    LEA DX, withdrawSuccess
    MOV AH, 09H
    INT 21H

    JMP BALANCE_INQUIRY

INSUFFICIENT:

    LEA DX, insufficientMsg
    MOV AH, 09H
    INT 21H

    JMP MAIN_MENU

LIMIT_EXCEEDED:

    LEA DX, limitMsg
    MOV AH, 09H
    INT 21H

    JMP MAIN_MENU

INVALID_AMOUNT:

    LEA DX, invalidMsg
    MOV AH, 09H
    INT 21H

    JMP MAIN_MENU

CHANGE_PIN:

    LEA DX, pinMsg
    MOV AH, 09H
    INT 21H

    CALL READ_NUM

    CMP inputValid, 1
    JNE INVALID_NEW_PIN

    CMP inputDigits, 4
    JNE INVALID_NEW_PIN

    MOV newPin, AX

    MOV BX, 0
    MOV CX, 3

CHECK_NEW_PIN:

    CMP BX, activeOffset
    JE NEXT_PIN_ENTRY

    MOV DX, pins[BX]
    CMP AX, DX
    JE PIN_ALREADY_USED

NEXT_PIN_ENTRY:

    ADD BX, 2
    LOOP CHECK_NEW_PIN

    LEA DX, confirmMsg
    MOV AH, 09H
    INT 21H

    CALL READ_NUM

    CMP inputValid, 1
    JNE INVALID_NEW_PIN

    CMP inputDigits, 4
    JNE INVALID_NEW_PIN

    CMP AX, newPin
    JNE PIN_NOT_MATCHED

    MOV SI, activeOffset
    MOV AX, newPin
    MOV pins[SI], AX

    LEA DX, pinSuccess
    MOV AH, 09H
    INT 21H

    JMP MAIN_MENU

INVALID_NEW_PIN:

    LEA DX, invalidMsg
    MOV AH, 09H
    INT 21H

    JMP MAIN_MENU

PIN_ALREADY_USED:

    LEA DX, pinUsedMsg
    MOV AH, 09H
    INT 21H

    JMP MAIN_MENU

PIN_NOT_MATCHED:

    LEA DX, pinMismatch
    MOV AH, 09H
    INT 21H

    JMP MAIN_MENU

LOGOUT:

    LEA DX, logoutMsg
    MOV AH, 09H
    INT 21H

    JMP START

EXIT_PROGRAM:

    LEA DX, exitMsg
    MOV AH, 09H
    INT 21H

    MOV AH, 4CH
    INT 21H

MAIN ENDP

READ_NUM PROC

    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    XOR BX, BX
    XOR CX, CX

    MOV inputValid, 1

READ_LOOP:

    MOV AH, 01H
    INT 21H

    CMP AL, 13
    JE READ_DONE

    CMP AL, '0'
    JB BAD_CHARACTER

    CMP AL, '9'
    JA BAD_CHARACTER

    INC CX

    CMP CX, 4
    JA TOO_MANY_DIGITS

    SUB AL, '0'
    XOR AH, AH

    MOV SI, AX

    MOV AX, BX
    MOV DX, 10
    MUL DX

    ADD AX, SI
    MOV BX, AX

    JMP READ_LOOP

BAD_CHARACTER:

    MOV inputValid, 0
    JMP READ_LOOP

TOO_MANY_DIGITS:

    MOV inputValid, 0
    JMP READ_LOOP

READ_DONE:

    MOV inputDigits, CL

    CMP CX, 0
    JNE READ_RETURN

    MOV inputValid, 0

READ_RETURN:

    MOV AX, BX

    POP SI
    POP DX
    POP CX
    POP BX

    RET

READ_NUM ENDP

PRINT_NUM PROC

    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    CMP AX, 0
    JNE CONVERT_NUMBER

    MOV DL, '0'
    MOV AH, 02H
    INT 21H

    JMP PRINT_DONE

CONVERT_NUMBER:

    MOV BX, 10
    XOR CX, CX

DIVIDE_LOOP:

    XOR DX, DX
    DIV BX

    PUSH DX
    INC CX

    CMP AX, 0
    JNE DIVIDE_LOOP

DISPLAY_LOOP:

    POP DX

    ADD DL, '0'

    MOV AH, 02H
    INT 21H

    LOOP DISPLAY_LOOP

PRINT_DONE:

    POP DX
    POP CX
    POP BX
    POP AX

    RET

PRINT_NUM ENDP

END MAIN