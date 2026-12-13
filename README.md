# Assignment 1: Numeric Data Inspector

**Student:** Imangali Togtau
**Course:** ICT, Assembly Basics, Data Representation and NASM Syntax

## A. Project Overview

In this assignment I wrote a small x86-64 assembly program in NASM (Intel syntax) called `numeric_inspector.asm`. The program stores a few numbers of different sizes in memory, loads them into registers, copies them to new places in memory and then does some simple math with them: addition, subtraction, multiplication, division and one calculation with a negative number.

The program does not print anything. The idea of the "Numeric Data Inspector" is that I stop the program in the SASM debugger and look at the registers and memory myself, to see how the data really looks inside the computer.

What the program does:

- declares byte, word, doubleword and quadword variables and one constant (`MULTIPLIER`)
- loads the values into 64-bit registers with `mov` and `movzx`
- saves them to the `.bss` section and checks that the copies are equal to the originals
- calculates `125 + 8`, `125 - 8`, `125 * 8`, `125 / 8` (quotient and remainder)
- calculates `-37 + 8` to show that it works with negative numbers too

## B. Environment and Program Structure

I used SASM with the NASM assembler in x86-64 mode and Intel syntax. At first SASM showed me the 32-bit template (`mov ebp, esp`), so I had to switch it to 64-bit before my code could be built.

The program has three sections:

- `.data` holds the variables that have a starting value (`byte_value`, `word_value`, `dword_value`, `qword_value`, `first_number`, `second_number`, `signed_number`).
- `.bss` holds empty variables reserved with `resq`. I use them for the saved copies and for all the results.
- `.text` holds the code itself.

The entry point is `main`. The line `global main` makes the label visible and `main:` is the place where the program begins. SASM links my code with the C runtime, so the code finishes with `xor eax, eax` and `ret` to return 0.

Registers are small fast storage places inside the CPU, and memory is the big storage outside of it. Instructions take data from memory, put it into registers, work with it there and then write the result back to memory. Two memory operands cannot be used in one instruction, so to copy something from one memory place to another I need a register in the middle.

## C. Data Representation

### Variables and their sizes

| Variable | Directive | Value | Size |
|---|---|---|---|
| `byte_value` | `db` | `0x2A` | 1 byte |
| `word_value` | `dw` | `0x1234` | 2 bytes |
| `dword_value` | `dd` | `0x12345678` | 4 bytes |
| `qword_value` | `dq` | `0x1122334455667788` | 8 bytes |
| `first_number` | `dq` | 125 | 8 bytes |
| `second_number` | `dq` | 8 | 8 bytes |
| `signed_number` | `dq` | -37 | 8 bytes |

The difference between `db`, `dw`, `dd` and `dq` is only the size of one value: 1, 2, 4 and 8 bytes.

A variable like `first_number` takes place in memory and its value can be changed while the program runs. A constant made with `equ` (my `MULTIPLIER equ 3`) does not take any memory. The assembler just puts the number 3 in every place where the name is used.

### Some values in binary and hexadecimal

| Value | Decimal | Binary | Hex |
|---|---|---|---|
| `byte_value` | 42 | `0010 1010` | `0x2A` |
| `word_value` | 4660 | `0001 0010 0011 0100` | `0x1234` |
| `first_number` | 125 | `0111 1101` | `0x7D` |
| `second_number` | 8 | `0000 1000` | `0x08` |
| `signed_number` | -37 | `1101 1011` (8 bits) | `0xFFFFFFFFFFFFFFDB` (64 bits) |

### Signed numbers

Negative numbers are stored in two's complement. To get it I flip all the bits of the positive number and add 1. For -37: 37 is `0010 0101`, flipped it is `1101 1010`, plus 1 gives `1101 1011` which is `0xDB`. In 64 bits the left side is filled with ones, so it becomes `0xFFFFFFFFFFFFFFDB`. When I add 8 to it the result is `0xFFFFFFFFFFFFFFE3`, and the debugger shows this as -29.

### Little-endian for qword_value

`qword_value` is `0x1122334455667788`. The x86-64 stores the smallest byte first (at the lowest address), so in memory the bytes go in this order:

`88 77 66 55 44 33 22 11`

## D. Implementation and Results

### Data transfer

- `movzx rax, byte [byte_value]` and `movzx rbx, word [word_value]` take a small value from memory and put it in a 64-bit register. The upper bits are filled with zeros.
- `mov ecx, [dword_value]` loads the doubleword. There is no `movzx` for 32 bits, but when something is written to a 32-bit register like `ecx` the upper half of `rcx` is cleared automatically, so it works the same way.
- `mov rdx, [qword_value]`, `mov rsi, [first_number]` and `mov rdi, [second_number]` are normal 64-bit loads.
- `mov [saved_byte], rax` and the other similar lines write registers into the `.bss` variables. Here the register is the source and memory is the destination.
- For the check I load each original value again into `r8` and compare it with the saved copy using `cmp`. If everything is equal, `check` stays 1.

### Arithmetic

- `add rax, [second_number]` gives 125 + 8.
- `sub rax, [second_number]` gives 125 - 8.
- `imul rax, [second_number]` gives 125 * 8. I also added `imul rax, rax, MULTIPLIER` (125 * 3 = 375) just to use the constant somewhere.
- `div rcx` divides `rdx:rax` by `rcx`. Before it `rdx` must be zero, so I wrote `xor edx, edx`, otherwise the dividend would be wrong. After `div` the quotient is in `rax` and the remainder is in `rdx`.
- For the signed part I load -37 into `rax` and use the same `add` instruction with 8. It works for negative numbers because of two's complement.

### Expected and actual results

| Operation | Expected | Actual | Variable |
|---|---|---|---|
| Addition | 133 | 133 | `add_result` |
| Subtraction | 117 | 117 | `sub_result` |
| Multiplication | 1000 | 1000 | `mul_result` |
| Division, quotient | 15 | 15 | `quotient` |
| Division, remainder | 5 | 5 | `remainder` |
| Signed addition | -29 | -29 (`0xFFFFFFFFFFFFFFE3`) | `signed_result` |
| Constant (125 * 3) | 375 | 375 | `triple_result` |
| Check of saved values | 1 | 1 | `check` |

### Screenshots

Registers after loading the values from memory. The program is stopped before the first `mov [saved_byte], rax`. We can see `rax` = `0x2a`, `rbx` = `0x1234`, `rcx` = `0x12345678`, `rdx` = `0x1122334455667788`, `rsi` = `0x7d` and `rdi` = `0x8`.

![Registers after loading](docs/screenshots/registers_loaded.png)

Values saved in `.bss`. SASM shows variables as 32-bit numbers by default, so I changed `saved_qword` to size `q` and Hex format to see the whole 64-bit number.

![Memory with stored values](docs/screenshots/memory_stored.png)

Final results in memory. The program is stopped at the end, before `ret`. `quotient` is shown in Hex, so `0xf` is 15.

![Arithmetic results in memory](docs/screenshots/memory_results.png)

## E. Instructions to Assemble and Run

1. Open SASM and in the settings choose NASM as the assembler and x64 as the mode.
2. Open the file `src/numeric_inspector.asm` (or paste its code into a new file).
3. Press the hammer button (Build). The message "Program built successfully" should appear.
4. The program has no output, so nothing will be printed. To see the results, put a breakpoint on the line `xor eax, eax` at the end, start debugging and let it run to this line.
5. Open the Memory and Registers windows from the Debug menu and add the variables `add_result`, `sub_result`, `mul_result`, `quotient`, `remainder`, `signed_result` and `check` to the memory table.

Source file: `src/numeric_inspector.asm`.

## Data Representation Analysis

**1. What is the difference between binary, decimal and hexadecimal?**
They are three ways to write the same numbers, with different bases. Decimal has 10 digits (0-9), binary has only 2 (0 and 1) and it is the form the computer really uses, and hexadecimal has 16 (0-9 and A-F). Hex is handy because one hex digit is exactly 4 bits, so long binary numbers become short.

**2. Convert 42 to binary and hexadecimal.**
42 in binary is `101010` (or `0010 1010` as a full byte) and in hexadecimal it is `0x2A`.

**3. How many bits are in a byte, word, doubleword and quadword?**
Byte is 8 bits, word is 16 bits, doubleword is 32 bits and quadword is 64 bits.

**4. Signed and unsigned integers?**
The bits are the same, the difference is how we read them. For unsigned numbers all bits are used for the value, so one byte can keep 0 to 255. For signed numbers the highest bit tells if the number is negative, so one byte can keep -128 to 127.

**5. How is a negative number stored in two's complement?**
Take the positive number, flip all its bits and add 1. For example -37 becomes `1101 1011` in one byte.

**6. Why does x86-64 use little-endian?**
Little-endian means the lowest byte is kept at the lowest address. One reason people usually mention is that it is easier for the hardware, for example you can read a smaller part of a number from the same address without moving anything. For `qword_value` the bytes in memory go like this: `88 77 66 55 44 33 22 11`.

**7. Register and memory location?**
A register is a very small and very fast place inside the CPU, and it has a name like `rax`. A memory location is a place in RAM with an address. There is much more of it but it is slower.

**8. What happens when a value is loaded into a 64-bit register with MOVZX?**
The small value goes into the lower bits of the register and all the other upper bits are set to zero.

**9. Difference between MOV and MOVZX?**
`mov` copies data when both operands have the same size. `movzx` takes a smaller source and a bigger destination and fills the extra bits with zeros.

**10. Role of the instruction pointer and general-purpose registers?**
The instruction pointer (`rip`) keeps the address of the next instruction, so it shows the CPU where in the program it is. General-purpose registers (`rax`, `rbx`, `rcx`, `rdx` and others) keep the data that the instructions work with: numbers, addresses and results.

## F. Reflection

Before this assignment assembly looked very scary to me, but after writing the program I understand it much better. The main thing I learned is how registers, memory and instructions work together. The data lives in memory, an instruction brings it into a register, the CPU does something with it there, and then another instruction puts the result back into memory. Small details also matter a lot. For example, `movzx` fills the upper bits with zeros, and before `div` the register `rdx` has to be cleared, or the answer will be wrong.

I had a few problems on the way. SASM was in 32-bit mode at first, so I had to change the settings. Then I accidentally pasted some text into the code and the program did not build until I found it. Also, the debugger showed `saved_qword` as `1432778632` and I thought something was wrong, but it was only showing the lower 32 bits, and it became right when I changed the size to `q`. Compared to high-level languages, assembly is slower to write and everything has to be done by hand, like sizes of data and moving values between registers. But it shows what the computer really does, and I think this helps to understand other languages better.
