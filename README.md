# Mini Banking System

> A console-based banking application built entirely in **x86 Assembly Language** (MASM / Irvine32), featuring role-based access control with separate user and administrator privileges.

![Language](https://img.shields.io/badge/Language-x86%20Assembly-blue)
![Assembler](https://img.shields.io/badge/Assembler-MASM-orange)
![Library](https://img.shields.io/badge/Library-Irvine32-green)
![Platform](https://img.shields.io/badge/Platform-Win32-lightgrey)
![License](https://img.shields.io/badge/License-MIT-yellow)

---

## 📋 Overview

This project simulates a small-scale banking environment implemented at the lowest practical level of abstraction — directly in x86 Assembly. Despite Assembly's lack of high-level constructs (no objects, no built-in strings, no dynamic memory), the system supports multiple user accounts, authentication, financial transactions, and a separate administrator role for system management.

The project demonstrates that meaningful, security-conscious applications can be built using register-level operations, memory addressing, and procedural design.

## ✨ Features

### User Operations
- 🆕 **Create Account** — auto-generated unique IDs starting at 1001
- 🔐 **Login** — authenticated with ID + password
- 💵 **Check Balance** — view current balance
- 💰 **Deposit Money** — add funds with positive-amount validation
- 💸 **Withdraw Money** — guards against insufficient balance
- 🗑️ **Delete My Account** — self-deletion with double confirmation (password + Y/N)

### Administrator Operations
- 👑 **Admin Login** — secured by reserved ID (9999) + dedicated password
- 📊 **View All Accounts** — formatted tabular view of every registered account
- ⚠️ **Delete Any Account** — administrative override with confirmation
- 🚪 **Logout** — returns to the main user menu

## 🏗️ Architecture

### Memory Model — Parallel Arrays
All data is stored in the `.data` segment using five parallel arrays. Index `i` across all arrays represents one logical account:

| Array | Type | Purpose |
|-------|------|---------|
| `accountIDs` | DWORD[20] | Unique 4-digit account numbers |
| `accountNames` | BYTE[20][30] | Account holder names |
| `accountPasswords` | BYTE[20][20] | Login passwords |
| `accountBalances` | DWORD[20] | Account balances |
| `accountStatus` | BYTE[20] | Active flag (1 = active, 0 = deleted) |

### Procedural Design
The system is organized into **14 procedures** with proper stack discipline (every procedure preserves caller registers via `PUSH`/`POP`):

```
main → ShowMenu → [feature procedures] → ShowAdminMenu → AdminMenuLoop
                                              ↓
                  StrCompare (custom helper for password verification)
```

## 🔒 Security Features

| Check | Implementation |
|-------|----------------|
| Login authentication | ID + password must both match an active account |
| Login-required gates | Balance/Deposit/Withdraw reject if `currentUserIndex == -1` |
| Empty input rejection | Aborts creation if name buffer is empty |
| Capacity guard | Blocks creation when 20 accounts already exist |
| Positive amount check | Deposit/Withdraw require amount > 0 |
| Insufficient funds block | Withdraw verifies balance ≥ amount before subtraction |
| Reserved ID protection | Admin ID (9999) cannot be used for regular accounts |
| Self-delete only | Regular users can only delete their own account |
| Soft delete | Deleted accounts retain their ID slot; never reused |
| Double confirmation | Delete requires password re-entry + explicit Y/N |

## 🧠 COAL Concepts Demonstrated

- **Register-based arithmetic** — `MUL`, `SHL`, `ADD`, `SUB` for index calculations (`index * 4` for DWORDs via `SHL`, `index * NAME_LEN` for byte rows via `MUL`)
- **Conditional branching** — `CMP` followed by `JE`, `JNE`, `JL`, `JG`, `JGE` for all decision logic
- **Loops** — counted (`LOOP`), conditional (`JNZ`), nested with proper register preservation
- **Procedures + stack discipline** — `CALL`/`RET` with matching `PUSH`/`POP` for register safety
- **String handling** — custom `StrCompare` procedure for null-terminated string comparison
- **Memory addressing** — base + scaled offset (`OFFSET array + index * SIZE`)
- **Modular design** — 14 separate procedures with single responsibilities

## 🛠️ Tech Stack

- **Assembler:** MASM (Microsoft Macro Assembler)
- **Library:** [Irvine32](http://kipirvine.com/asm/examples/) for console I/O
- **IDE:** Visual Studio 2019 (Empty C++ Project + MASM build customization)
- **Platform:** Win32 (x86 console subsystem)

## 🚀 Build & Run

### Prerequisites
- Visual Studio 2019 with **Desktop development with C++** workload
- [Irvine32 library](http://kipirvine.com/asm/examples/) installed at `C:\Irvine`

### Setup
1. Open Visual Studio 2019 → **Create a new project** → **Empty Project (C++)**
2. Right-click project → **Build Dependencies → Build Customizations** → enable **masm**
3. Add `MiniBankingSystem.asm` to Source Files
4. Configure project properties:
   - **Platform:** x86 (not x64)
   - **Linker → General → Additional Library Directories:** `C:\Irvine`
   - **Linker → Input → Additional Dependencies:** `Irvine32.lib; Kernel32.Lib; User32.Lib`
   - **Linker → System → SubSystem:** Console
   - **Microsoft Macro Assembler → Include Paths:** `C:\Irvine`

### Run
- Build: `Ctrl + Shift + B`
- Run: `Ctrl + F5`

## 🎬 Demo Walkthrough

```
====================================
        MINI BANKING SYSTEM
====================================

1. Create New Account
2. Login to Account
3. Admin Login
4. Check Balance
5. Deposit Money
6. Withdraw Money
7. Delete My Account
8. Exit Program

Enter your choice: _
```

**Try this flow:**
1. `1` → create user "Salman" with password "pass123" → assigned ID **1001**
2. `2` → login as ID 1001
3. `5` → deposit `5000` → balance becomes $5000
4. `6` → withdraw `99999` → rejected with "insufficient balance"
5. `3` → admin login with ID `9999` and password `admin123`
6. Admin menu `1` → view all accounts in formatted table

## 📁 Project Structure

```
Mini-Banking-System/
├── MiniBankingSystem.asm    # Main source file (~1170 lines)
├── README.md                 # This file
├── LICENSE                   # MIT License
├── .gitignore                # Excludes Visual Studio build files
└── docs/
    ├── COAL_Project_Proposal.pdf
    └── MiniBankingSystem_Presentation.pptx
```

## 👥 Authors

This project was developed as a Computer Organization and Assembly Language course project at **Bahria University Pakistan** by:

- **Salman Ahsan** (041)
- **Umer Zahoor** (033)
- **Muhammad Talha** (030)

**Instructor:** M. Saad
**Department:** BS Computer Science (4A)

## 📄 License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

---

⭐ If you found this project useful for learning x86 Assembly or COAL concepts, consider giving it a star!
