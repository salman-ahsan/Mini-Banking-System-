; =====================================================================
;   MINI BANKING SYSTEM
;   Course   : Computer Organization and Assembly Language (COAL)
;   Group    : Salman Ahsan (041), Umer Zahoor (033), Muhammad Talha (030)
;   Class    : BS-CS (4A)  |  Teacher: M. Saad
;   Platform : x86 (32-bit) MASM with Irvine32 library
;
;   Features:
;     1. Create New Account
;     2. Login to Account
;     3. Admin Login
;     4. Check Balance
;     5. Deposit Money
;     6. Withdraw Money
;     7. Delete My Account
;     8. Exit Program
;
;   Admin menu (after admin login):
;     1. View All Accounts
;     2. Delete Any Account
;     3. Logout
;
;   Admin credentials: ID = 9999, password = "admin123"
;
;   Storage strategy: parallel arrays in the .data segment.
; =====================================================================

INCLUDE Irvine32.inc

; ---------------- CONSTANTS ----------------
MAX_ACCOUNTS    EQU 20      ; maximum number of accounts supported
NAME_LEN        EQU 30      ; max bytes per account name
PASS_LEN        EQU 20      ; max bytes per account password
BUF_LEN         EQU 50      ; generic input buffer length
ADMIN_ID        EQU 9999    ; reserved admin account ID

.data
; ---------------- PARALLEL ARRAYS (account storage) ----------------
accountIDs       DD MAX_ACCOUNTS DUP(0)
accountNames     DB MAX_ACCOUNTS * NAME_LEN  DUP(0)
accountPasswords DB MAX_ACCOUNTS * PASS_LEN  DUP(0)
accountBalances  DD MAX_ACCOUNTS DUP(0)
accountStatus    DB MAX_ACCOUNTS DUP(0)

; ---------------- SUPPORTING VARIABLES ----------------
totalAccounts    DD 0
currentUserIndex DD -1
isAdmin          DD 0          ; 1 = admin currently logged in
nextAccountID    DD 1001
inputBuffer      DB BUF_LEN DUP(0)
tempPassBuffer   DB PASS_LEN+1 DUP(0)
adminPassword    BYTE "admin123",0    ; hardcoded admin password

; ---------------- UI / PROMPT STRINGS ----------------
hdr1   BYTE "====================================",0
hdr2   BYTE "        MINI BANKING SYSTEM         ",0
hdr3   BYTE "====================================",0

opt1   BYTE "1. Create New Account",0
opt2   BYTE "2. Login to Account",0
opt3   BYTE "3. Admin Login",0
opt4   BYTE "4. Check Balance",0
opt5   BYTE "5. Deposit Money",0
opt6   BYTE "6. Withdraw Money",0
opt7   BYTE "7. Delete My Account",0
opt8   BYTE "8. Exit Program",0

; ---- admin menu options ----
admHdr1   BYTE "====================================",0
admHdr2   BYTE "          ADMIN PANEL              ",0
admHdr3   BYTE "====================================",0
admOpt1   BYTE "1. View All Accounts",0
admOpt2   BYTE "2. Delete Any Account",0
admOpt3   BYTE "3. Logout",0

promptChoice  BYTE "Enter your choice: ",0
invalidChoice BYTE "Invalid choice. Please select 1-8.",0

createHdr     BYTE "----- CREATE NEW ACCOUNT -----",0
askName       BYTE "Enter account holder name: ",0
askPass       BYTE "Enter password: ",0
createOk      BYTE "Account created successfully!",0
createIdMsg   BYTE "Your Account ID is: ",0
fullMsg       BYTE "Error: Maximum account limit reached.",0
emptyNameMsg  BYTE "Error: Name cannot be empty.",0

loginHdr      BYTE "----- LOGIN TO ACCOUNT -----",0
askId         BYTE "Enter your Account ID: ",0
loginOk       BYTE "Login successful! Welcome, ",0
loginFail     BYTE "Login failed. Invalid ID or password.",0
reservedId    BYTE "Error: that Account ID is reserved. Use Admin Login.",0

; ---- Admin login strings ----
admLoginHdr   BYTE "----- ADMIN LOGIN -----",0
admLoginOk   BYTE "Admin login successful. Welcome, Administrator!",0
admLoginFail  BYTE "Admin login failed. Invalid credentials.",0
admLogoutMsg  BYTE "Admin logged out.",0

; ---- Admin delete strings ----
admDelHdr     BYTE "----- ADMIN: DELETE ANY ACCOUNT -----",0
admDelOk      BYTE "Account deleted by administrator.",0

mustLogin     BYTE "You must login first to perform this action.",0
balHdr        BYTE "----- ACCOUNT BALANCE -----",0
balMsg        BYTE "Current balance: $",0

depHdr        BYTE "----- DEPOSIT MONEY -----",0
askDep        BYTE "Enter amount to deposit: $",0
depOk         BYTE "Deposit successful. New balance: $",0
badAmount     BYTE "Error: amount must be greater than zero.",0

wdHdr         BYTE "----- WITHDRAW MONEY -----",0
askWd         BYTE "Enter amount to withdraw: $",0
wdOk          BYTE "Withdrawal successful. New balance: $",0
insufFunds    BYTE "Error: insufficient balance.",0

viewHdr       BYTE "----- ALL REGISTERED ACCOUNTS -----",0
viewCols      BYTE "ID      Name                          Balance",0
viewSep       BYTE "----------------------------------------------",0
noAccounts    BYTE "No accounts registered yet.",0

delHdr        BYTE "----- DELETE MY ACCOUNT -----",0
delConfirmPwd BYTE "Enter your password to confirm deletion: ",0
delConfirm    BYTE "Are you sure you want to delete YOUR account? (Y/N): ",0
delOk         BYTE "Your account has been deleted successfully.",0
delCancel     BYTE "Deletion cancelled.",0
delWrongPwd   BYTE "Error: incorrect password. Deletion aborted.",0
delNotFound   BYTE "Error: account not found.",0
delConfirmBuf DB 4 DUP(0)

exitMsg       BYTE "Thank you for using Mini Banking System. Goodbye!",0

pressKey      BYTE "Press any key to return to menu...",0
space2        BYTE "  ",0
spaceOne      BYTE " ",0

.code
; =====================================================================
;   MAIN -- program entry point and main menu loop
; =====================================================================
main PROC
mainLoop:
    call ShowMenu

    mov  edx, OFFSET promptChoice
    call WriteString
    call ReadInt
    call Crlf

    cmp  eax, 1
    je   doCreate
    cmp  eax, 2
    je   doLogin
    cmp  eax, 3
    je   doAdminLogin
    cmp  eax, 4
    je   doBalance
    cmp  eax, 5
    je   doDeposit
    cmp  eax, 6
    je   doWithdraw
    cmp  eax, 7
    je   doDelete
    cmp  eax, 8
    je   doExit

    mov  edx, OFFSET invalidChoice
    call WriteString
    call Crlf
    call PauseForKey
    jmp  mainLoop

doCreate:
    call CreateAccount
    call PauseForKey
    jmp  mainLoop

doLogin:
    call LoginAccount
    call PauseForKey
    jmp  mainLoop

doAdminLogin:
    call AdminLogin
    call PauseForKey
    ; if AdminLogin succeeded, enter the admin menu loop
    mov  eax, isAdmin
    cmp  eax, 1
    jne  mainLoop
    call AdminMenuLoop
    jmp  mainLoop

doBalance:
    call CheckBalance
    call PauseForKey
    jmp  mainLoop

doDeposit:
    call DepositMoney
    call PauseForKey
    jmp  mainLoop

doWithdraw:
    call WithdrawMoney
    call PauseForKey
    jmp  mainLoop

doDelete:
    call DeleteAccount
    call PauseForKey
    jmp  mainLoop

doExit:
    mov  edx, OFFSET exitMsg
    call WriteString
    call Crlf
    exit
main ENDP

; =====================================================================
;   ShowMenu
; =====================================================================
ShowMenu PROC
    call Clrscr
    mov  edx, OFFSET hdr1
    call WriteString
    call Crlf
    mov  edx, OFFSET hdr2
    call WriteString
    call Crlf
    mov  edx, OFFSET hdr3
    call WriteString
    call Crlf
    call Crlf

    mov  edx, OFFSET opt1
    call WriteString
    call Crlf
    mov  edx, OFFSET opt2
    call WriteString
    call Crlf
    mov  edx, OFFSET opt3
    call WriteString
    call Crlf
    mov  edx, OFFSET opt4
    call WriteString
    call Crlf
    mov  edx, OFFSET opt5
    call WriteString
    call Crlf
    mov  edx, OFFSET opt6
    call WriteString
    call Crlf
    mov  edx, OFFSET opt7
    call WriteString
    call Crlf
    mov  edx, OFFSET opt8
    call WriteString
    call Crlf
    call Crlf
    ret
ShowMenu ENDP

; =====================================================================
;   PauseForKey
; =====================================================================
PauseForKey PROC
    call Crlf
    mov  edx, OFFSET pressKey
    call WriteString
    call WaitMsg
    ret
PauseForKey ENDP

; =====================================================================
;   StrCompare -- compares null-terminated strings at EDI and ESI
;   Returns EAX = 1 if equal, EAX = 0 otherwise.
;   Preserves EDI, ESI, EBX.
; =====================================================================
StrCompare PROC
    push esi
    push edi
    push ebx
scLoop:
    mov  al, [esi]
    mov  bl, [edi]
    cmp  al, bl
    jne  scNotEqual
    cmp  al, 0
    je   scEqual
    inc  esi
    inc  edi
    jmp  scLoop
scEqual:
    pop  ebx
    pop  edi
    pop  esi
    mov  eax, 1
    ret
scNotEqual:
    pop  ebx
    pop  edi
    pop  esi
    mov  eax, 0
    ret
StrCompare ENDP

; =====================================================================
;   CreateAccount
; =====================================================================
CreateAccount PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov  edx, OFFSET createHdr
    call WriteString
    call Crlf

    mov  eax, totalAccounts
    cmp  eax, MAX_ACCOUNTS
    jl   spaceAvailable
    mov  edx, OFFSET fullMsg
    call WriteString
    call Crlf
    jmp  caDone

spaceAvailable:
    mov  edx, OFFSET askName
    call WriteString

    mov  eax, totalAccounts
    mov  ebx, NAME_LEN
    mul  ebx
    mov  edi, OFFSET accountNames
    add  edi, eax

    mov  edx, edi
    mov  ecx, NAME_LEN - 1
    call ReadString

    cmp  BYTE PTR [edi], 0
    jne  nameOk
    mov  edx, OFFSET emptyNameMsg
    call WriteString
    call Crlf
    jmp  caDone

nameOk:
    mov  edx, OFFSET askPass
    call WriteString

    mov  eax, totalAccounts
    mov  ebx, PASS_LEN
    mul  ebx
    mov  edi, OFFSET accountPasswords
    add  edi, eax

    mov  edx, edi
    mov  ecx, PASS_LEN - 1
    call ReadString

    ; assign account ID at index i
    mov  eax, totalAccounts
    shl  eax, 2                  ; i * 4
    mov  esi, OFFSET accountIDs
    add  esi, eax
    mov  eax, nextAccountID
    mov  [esi], eax

    ; initial balance = 0
    mov  eax, totalAccounts
    shl  eax, 2
    mov  esi, OFFSET accountBalances
    add  esi, eax
    mov  DWORD PTR [esi], 0

    ; set status = 1
    mov  eax, totalAccounts
    mov  esi, OFFSET accountStatus
    add  esi, eax
    mov  BYTE PTR [esi], 1

    mov  edx, OFFSET createOk
    call WriteString
    call Crlf
    mov  edx, OFFSET createIdMsg
    call WriteString
    mov  eax, nextAccountID
    call WriteDec
    call Crlf

    inc  totalAccounts
    inc  nextAccountID

caDone:
    pop  edi
    pop  esi
    pop  edx
    pop  ecx
    pop  ebx
    pop  eax
    ret
CreateAccount ENDP

; =====================================================================
;   LoginAccount
; =====================================================================
LoginAccount PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov  edx, OFFSET loginHdr
    call WriteString
    call Crlf

    mov  edx, OFFSET askId
    call WriteString
    call ReadInt
    mov  ebx, eax              ; EBX = entered ID

    ; reject reserved admin ID
    cmp  ebx, ADMIN_ID
    jne  loginIdOk
    mov  edx, OFFSET reservedId
    call WriteString
    call Crlf
    jmp  loginDone

loginIdOk:
    mov  edx, OFFSET askPass
    call WriteString
    mov  edx, OFFSET tempPassBuffer
    mov  ecx, PASS_LEN - 1
    call ReadString

    mov  ecx, totalAccounts
    cmp  ecx, 0
    je   loginNoMatch

    mov  esi, 0
searchLoop:
    ; check status active
    mov  edi, OFFSET accountStatus
    add  edi, esi
    cmp  BYTE PTR [edi], 1
    jne  nextAcct

    ; compare ID
    mov  eax, esi
    shl  eax, 2
    mov  edi, OFFSET accountIDs
    add  edi, eax
    mov  eax, [edi]
    cmp  eax, ebx
    jne  nextAcct

    ; compare passwords: EDI = stored password row
    mov  eax, esi
    mov  edx, PASS_LEN
    mul  edx                   ; EAX = esi * PASS_LEN
    mov  edi, OFFSET accountPasswords
    add  edi, eax

    push esi
    mov  esi, OFFSET tempPassBuffer
    call StrCompare            ; EAX = 1 if equal
    pop  esi
    cmp  eax, 1
    jne  nextAcct

    ; --- match! ---
    mov  currentUserIndex, esi
    mov  edx, OFFSET loginOk
    call WriteString

    ; print name
    mov  eax, esi
    mov  edx, NAME_LEN
    mul  edx
    mov  edx, OFFSET accountNames
    add  edx, eax
    call WriteString
    call Crlf
    jmp  loginDone

nextAcct:
    inc  esi
    dec  ecx
    jnz  searchLoop

loginNoMatch:
    mov  edx, OFFSET loginFail
    call WriteString
    call Crlf

loginDone:
    pop  edi
    pop  esi
    pop  edx
    pop  ecx
    pop  ebx
    pop  eax
    ret
LoginAccount ENDP

; =====================================================================
;   CheckBalance
; =====================================================================
CheckBalance PROC
    push eax
    push ebx
    push edx
    push esi

    mov  edx, OFFSET balHdr
    call WriteString
    call Crlf

    mov  eax, currentUserIndex
    cmp  eax, -1
    jne  cbLoggedIn
    mov  edx, OFFSET mustLogin
    call WriteString
    call Crlf
    jmp  cbDone

cbLoggedIn:
    mov  edx, OFFSET balMsg
    call WriteString
    mov  eax, currentUserIndex
    shl  eax, 2
    mov  esi, OFFSET accountBalances
    add  esi, eax
    mov  eax, [esi]
    call WriteDec
    call Crlf

cbDone:
    pop  esi
    pop  edx
    pop  ebx
    pop  eax
    ret
CheckBalance ENDP

; =====================================================================
;   DepositMoney
; =====================================================================
DepositMoney PROC
    push eax
    push ebx
    push edx
    push esi

    mov  edx, OFFSET depHdr
    call WriteString
    call Crlf

    mov  eax, currentUserIndex
    cmp  eax, -1
    jne  depLoggedIn
    mov  edx, OFFSET mustLogin
    call WriteString
    call Crlf
    jmp  depDone

depLoggedIn:
    mov  edx, OFFSET askDep
    call WriteString
    call ReadInt
    mov  ebx, eax

    cmp  ebx, 0
    jg   depValid
    mov  edx, OFFSET badAmount
    call WriteString
    call Crlf
    jmp  depDone

depValid:
    mov  eax, currentUserIndex
    shl  eax, 2
    mov  esi, OFFSET accountBalances
    add  esi, eax
    mov  eax, [esi]
    add  eax, ebx
    mov  [esi], eax

    mov  edx, OFFSET depOk
    call WriteString
    call WriteDec
    call Crlf

depDone:
    pop  esi
    pop  edx
    pop  ebx
    pop  eax
    ret
DepositMoney ENDP

; =====================================================================
;   WithdrawMoney
; =====================================================================
WithdrawMoney PROC
    push eax
    push ebx
    push edx
    push esi

    mov  edx, OFFSET wdHdr
    call WriteString
    call Crlf

    mov  eax, currentUserIndex
    cmp  eax, -1
    jne  wdLoggedIn
    mov  edx, OFFSET mustLogin
    call WriteString
    call Crlf
    jmp  wdDone

wdLoggedIn:
    mov  edx, OFFSET askWd
    call WriteString
    call ReadInt
    mov  ebx, eax

    cmp  ebx, 0
    jg   wdAmountOk
    mov  edx, OFFSET badAmount
    call WriteString
    call Crlf
    jmp  wdDone

wdAmountOk:
    mov  eax, currentUserIndex
    shl  eax, 2
    mov  esi, OFFSET accountBalances
    add  esi, eax
    mov  eax, [esi]
    cmp  eax, ebx
    jge  wdValid
    mov  edx, OFFSET insufFunds
    call WriteString
    call Crlf
    jmp  wdDone

wdValid:
    sub  eax, ebx
    mov  [esi], eax

    mov  edx, OFFSET wdOk
    call WriteString
    call WriteDec
    call Crlf

wdDone:
    pop  esi
    pop  edx
    pop  ebx
    pop  eax
    ret
WithdrawMoney ENDP

; =====================================================================
;   ViewAllAccounts
; =====================================================================
ViewAllAccounts PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov  edx, OFFSET viewHdr
    call WriteString
    call Crlf
    mov  edx, OFFSET viewSep
    call WriteString
    call Crlf

    mov  ecx, totalAccounts
    cmp  ecx, 0
    jne  printRows
    mov  edx, OFFSET noAccounts
    call WriteString
    call Crlf
    jmp  vaDone

printRows:
    mov  edx, OFFSET viewCols
    call WriteString
    call Crlf
    mov  edx, OFFSET viewSep
    call WriteString
    call Crlf

    mov  esi, 0
rowLoop:
    ; skip inactive
    mov  ebx, OFFSET accountStatus
    add  ebx, esi
    cmp  BYTE PTR [ebx], 1
    jne  skipRow

    ; ====== Column 1: ID (8 chars wide) ======
    ; print ID number
    mov  eax, esi
    shl  eax, 2
    mov  ebx, OFFSET accountIDs
    add  ebx, eax
    mov  eax, [ebx]
    call WriteDec
    ; pad with spaces so ID column is 8 chars wide
    ; IDs start at 1001 (4 digits), so we need 8-4 = 4 spaces of padding
    ; ECX is the outer rowLoop counter -- save it before inner loop
    push ecx
    mov  ecx, 4
padId:
    mov  edx, OFFSET spaceOne
    call WriteString
    loop padId
    pop  ecx

    ; ====== Column 2: Name (30 chars wide) ======
    ; print name char-by-char so we can count how many chars were written,
    ; then pad to width 30
    mov  eax, esi
    push edx
    mov  edx, NAME_LEN
    mul  edx
    pop  edx
    mov  edi, OFFSET accountNames
    add  edi, eax              ; EDI -> start of name string
    mov  ebx, 0                ; EBX = char count
printNameLoop:
    mov  al, [edi]
    cmp  al, 0
    je   nameDone
    call WriteChar
    inc  edi
    inc  ebx
    jmp  printNameLoop
nameDone:
    ; pad with (30 - EBX) spaces -- save outer ECX again
    push ecx
    mov  ecx, 30
    sub  ecx, ebx
    cmp  ecx, 0
    jle  nameNoPad
padName:
    mov  edx, OFFSET spaceOne
    call WriteString
    loop padName
nameNoPad:
    pop  ecx

    ; ====== Column 3: Balance ======
    ; print '$' then balance
    mov  al, '$'
    call WriteChar
    mov  eax, esi
    shl  eax, 2
    mov  ebx, OFFSET accountBalances
    add  ebx, eax
    mov  eax, [ebx]
    call WriteDec
    call Crlf

skipRow:
    inc  esi
    dec  ecx
    jnz  rowLoop

    mov  edx, OFFSET viewSep
    call WriteString
    call Crlf

vaDone:
    pop  edi
    pop  esi
    pop  edx
    pop  ecx
    pop  ebx
    pop  eax
    ret
ViewAllAccounts ENDP

; =====================================================================
;   DeleteAccount -- regular user deletes THEIR OWN account.
;
;   Security: this proc uses currentUserIndex directly. No way for a
;   user to specify an arbitrary ID. Password re-entry + Y/N confirm
;   provide double verification.
;
;   Logic:
;     1. Require login (currentUserIndex != -1).
;     2. Ask user to re-enter their password as a confirmation step.
;     3. Compare with stored password via StrCompare. Wrong -> abort.
;     4. Ask "Are you sure? (Y/N)". Anything but Y -> cancel.
;     5. On confirm:
;          - accountStatus[currentUserIndex] = 0
;          - accountBalances[currentUserIndex] = 0
;          - currentUserIndex = -1   (auto-logout)
; =====================================================================
DeleteAccount PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov  edx, OFFSET delHdr
    call WriteString
    call Crlf

    ; --- require login ---
    mov  eax, currentUserIndex
    cmp  eax, -1
    jne  delLoggedIn
    mov  edx, OFFSET mustLogin
    call WriteString
    call Crlf
    jmp  delDone

delLoggedIn:
    ; --- ask for password confirmation ---
    mov  edx, OFFSET delConfirmPwd
    call WriteString
    mov  edx, OFFSET tempPassBuffer
    mov  ecx, PASS_LEN - 1
    call ReadString

    ; --- compare with stored password of currentUserIndex ---
    mov  eax, currentUserIndex
    mov  edx, PASS_LEN
    mul  edx                       ; EAX = currentUserIndex * PASS_LEN
    mov  edi, OFFSET accountPasswords
    add  edi, eax                  ; EDI -> user's stored password
    mov  esi, OFFSET tempPassBuffer
    call StrCompare                ; EAX = 1 if equal
    cmp  eax, 1
    je   delPwdOk

    ; wrong password -> abort
    mov  edx, OFFSET delWrongPwd
    call WriteString
    call Crlf
    jmp  delDone

delPwdOk:
    ; --- ask Y/N confirmation ---
    mov  edx, OFFSET delConfirm
    call WriteString
    mov  edx, OFFSET delConfirmBuf
    mov  ecx, 3
    call ReadString

    mov  al, BYTE PTR [delConfirmBuf]
    cmp  al, 'Y'
    je   delDoIt
    cmp  al, 'y'
    je   delDoIt

    ; cancel
    mov  edx, OFFSET delCancel
    call WriteString
    call Crlf
    jmp  delDone

delDoIt:
    ; soft-delete: status[currentUserIndex] = 0
    mov  esi, currentUserIndex
    mov  edi, OFFSET accountStatus
    add  edi, esi
    mov  BYTE PTR [edi], 0

    ; balance[currentUserIndex] = 0
    mov  eax, currentUserIndex
    shl  eax, 2
    mov  edi, OFFSET accountBalances
    add  edi, eax
    mov  DWORD PTR [edi], 0

    ; auto-logout
    mov  currentUserIndex, -1

    mov  edx, OFFSET delOk
    call WriteString
    call Crlf

delDone:
    pop  edi
    pop  esi
    pop  edx
    pop  ecx
    pop  ebx
    pop  eax
    ret
DeleteAccount ENDP

; =====================================================================
;   AdminLogin -- authenticates the administrator.
;
;   Hardcoded credentials:
;     - ID:       ADMIN_ID (9999)
;     - Password: stored in adminPassword string ("admin123")
;
;   On success: sets isAdmin = 1. The main loop then transfers control
;   to AdminMenuLoop until the admin logs out.
; =====================================================================
AdminLogin PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov  edx, OFFSET admLoginHdr
    call WriteString
    call Crlf

    ; --- read admin ID ---
    mov  edx, OFFSET askId
    call WriteString
    call ReadInt
    mov  ebx, eax

    ; --- read admin password ---
    mov  edx, OFFSET askPass
    call WriteString
    mov  edx, OFFSET tempPassBuffer
    mov  ecx, PASS_LEN - 1
    call ReadString

    ; --- verify ID ---
    cmp  ebx, ADMIN_ID
    jne  admLoginFailLbl

    ; --- verify password against adminPassword ---
    mov  edi, OFFSET adminPassword
    mov  esi, OFFSET tempPassBuffer
    call StrCompare
    cmp  eax, 1
    jne  admLoginFailLbl

    ; success
    mov  isAdmin, 1
    mov  edx, OFFSET admLoginOk
    call WriteString
    call Crlf
    jmp  admLoginDone

admLoginFailLbl:
    mov  edx, OFFSET admLoginFail
    call WriteString
    call Crlf

admLoginDone:
    pop  edi
    pop  esi
    pop  edx
    pop  ecx
    pop  ebx
    pop  eax
    ret
AdminLogin ENDP

; =====================================================================
;   ShowAdminMenu -- prints the admin menu
; =====================================================================
ShowAdminMenu PROC
    call Clrscr
    mov  edx, OFFSET admHdr1
    call WriteString
    call Crlf
    mov  edx, OFFSET admHdr2
    call WriteString
    call Crlf
    mov  edx, OFFSET admHdr3
    call WriteString
    call Crlf
    call Crlf

    mov  edx, OFFSET admOpt1
    call WriteString
    call Crlf
    mov  edx, OFFSET admOpt2
    call WriteString
    call Crlf
    mov  edx, OFFSET admOpt3
    call WriteString
    call Crlf
    call Crlf
    ret
ShowAdminMenu ENDP

; =====================================================================
;   AdminMenuLoop -- the admin's own menu loop. Runs while isAdmin = 1.
;
;   Options:
;     1. View All Accounts
;     2. Delete Any Account (admin override)
;     3. Logout (sets isAdmin = 0 and returns to main menu)
; =====================================================================
AdminMenuLoop PROC
admLoop:
    call ShowAdminMenu

    mov  edx, OFFSET promptChoice
    call WriteString
    call ReadInt
    call Crlf

    cmp  eax, 1
    je   admDoView
    cmp  eax, 2
    je   admDoDelete
    cmp  eax, 3
    je   admDoLogout

    ; invalid
    mov  edx, OFFSET invalidChoice
    call WriteString
    call Crlf
    call PauseForKey
    jmp  admLoop

admDoView:
    call ViewAllAccounts
    call PauseForKey
    jmp  admLoop

admDoDelete:
    call AdminDeleteAccount
    call PauseForKey
    jmp  admLoop

admDoLogout:
    mov  isAdmin, 0
    mov  edx, OFFSET admLogoutMsg
    call WriteString
    call Crlf
    call PauseForKey
    ret
AdminMenuLoop ENDP

; =====================================================================
;   AdminDeleteAccount -- admin can delete ANY account by ID.
;
;   No password required from admin (admin is already authenticated).
;   Still requires Y/N confirmation to prevent accidental deletion.
; =====================================================================
AdminDeleteAccount PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov  edx, OFFSET admDelHdr
    call WriteString
    call Crlf

    ; --- read target account ID ---
    mov  edx, OFFSET askId
    call WriteString
    call ReadInt
    mov  ebx, eax              ; EBX = target ID

    ; --- linear search for matching active account ---
    mov  ecx, totalAccounts
    cmp  ecx, 0
    je   admDelNoMatch

    mov  esi, 0
admDelSearch:
    ; must be active
    mov  edi, OFFSET accountStatus
    add  edi, esi
    cmp  BYTE PTR [edi], 1
    jne  admDelNext

    ; compare ID
    mov  eax, esi
    shl  eax, 2
    mov  edi, OFFSET accountIDs
    add  edi, eax
    mov  eax, [edi]
    cmp  eax, ebx
    je   admDelFound

admDelNext:
    inc  esi
    dec  ecx
    jnz  admDelSearch
    jmp  admDelNoMatch

admDelFound:
    ; --- ask Y/N confirmation ---
    mov  edx, OFFSET delConfirm
    call WriteString
    mov  edx, OFFSET delConfirmBuf
    mov  ecx, 3
    call ReadString

    mov  al, BYTE PTR [delConfirmBuf]
    cmp  al, 'Y'
    je   admDelDoIt
    cmp  al, 'y'
    je   admDelDoIt

    mov  edx, OFFSET delCancel
    call WriteString
    call Crlf
    jmp  admDelDone

admDelDoIt:
    ; status[esi] = 0
    mov  edi, OFFSET accountStatus
    add  edi, esi
    mov  BYTE PTR [edi], 0

    ; balance[esi] = 0
    mov  eax, esi
    shl  eax, 2
    mov  edi, OFFSET accountBalances
    add  edi, eax
    mov  DWORD PTR [edi], 0

    ; if currentUserIndex == esi, log that user out too
    mov  eax, currentUserIndex
    cmp  eax, esi
    jne  admDelNoLogout
    mov  currentUserIndex, -1
admDelNoLogout:

    mov  edx, OFFSET admDelOk
    call WriteString
    call Crlf
    jmp  admDelDone

admDelNoMatch:
    mov  edx, OFFSET delNotFound
    call WriteString
    call Crlf

admDelDone:
    pop  edi
    pop  esi
    pop  edx
    pop  ecx
    pop  ebx
    pop  eax
    ret
AdminDeleteAccount ENDP

END main
