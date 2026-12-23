# Assignment 2: Register and Memory Operations Analyzer

## A. Project Overview

This repository contains Assignment 2 lab written in x86 64 NASM assembly (`src/register_analyzer.asm`). It is designed to study registers, addressing modes, processor flags, and bitwise operations in CPU. It does not print anything to the console. Instead, one should analyze the output by stepping through the program in SASM and looking at the values of the registers and memory.

Main parts of the program:

- moving variables into 64, 16 and 8 bit registers and performing partial register write experiment
- addressing mode tests
- processor flags testing for ZF, CF, SF, OF. After each operation RFLAGS is saved to memory
- 8 bit bitwise operations (AND, OR, XOR, NOT). After each operation result is saved to memory.

## B. Register organization

### General-purpose registers

These registers are used for basic computations, variable copies, counter, pointer operations and anything else. RAX, RBX, RCX, RDX are 64-bit registers and smaller parts of them can be accessed directly. Parts of RAX are:

RAX (64) -> EAX (32) -> AX (16), AX -> AH (8) and AL (8). The same hierarchy for RBX ( EBX / BX / BH / BL ), RCX ( ECX / CX / CH / CL ), RDX ( EDX / DX / DH / DL ).

### Partial write experiment

With initial value `mov rax, 0x123456789ABCDEF0` , EAX = 0x9ABCDEF0 , AX = 0xDEF0 , AH = 0xDE and AL = 0xF0 .

1. `mov al, 0x55` -> RAX = 0x123456789ABCDE55 (only bits 0-7 are written)
2. `mov ax, 0x1122` -> 0x123456789ABC1122 (only bits 0-15 are written)
3. `mov eax, 0xAABBCCDD` -> 0x00000000AABBCCDD (upper part is cleared!)

What makes mov ax not overwrite other bytes of RAX while mov eax clears the whole thing? The thing is that both AL and AX registers are not separate registers but are a part of RAX . Therefore `mov al, 0x55` just writes 0x55 to the lowest byte of RAX (0xF0 -> 0x55 ).

The situation with AX is the same. EAX is the only exception. In x86-64 architecture moving data to a 32 bit register always clears upper part of the corresponding 64 bit register. This is how AMD designed it to prevent CPU stalls when it waits for upper parts of 32 bit register. Also, this is done to not fill the upper part with garbage in case of a 32 bit number. Moving to 8 bit and 16 bit registers is done with keeping old behaviour so legacy x86 programs won't break.

![RAX original](docs/screenshots/one.png)

![RAX after AL](docs/screenshots/two.png)

![RAX after AX](docs/screenshots/three.png)

![RAX after EAX](docs/screenshots/four.png)

### Special-purpose registers

All above registers are general-purpose ones. They can be used for any purpose. But below ones have special meaning:

- RIP(Instruction Pointer) contains address of the next instruction to be executed by the CPU.
- RFLAGS contains processor flags (ZF,CF,SF,OF etc).
- RSP(Stack Pointer) contains the address of the top of the stack.
- RBP(Base Pointer) contains the address of the base of the current stack frame.
- Segment registers (CS,DS,SS,ES): code, data, stack and extra segment selectors. In 64-bit mode they are not used as segments are ignored (base = 0).

While instructions are being processed RIP increases by the number of bytes used for this instruction. In SASM I have seen that RIP jumped from 0x401516 (line 55) to 0x40151f (line 58), so the two instructions between them took 9 bytes.

![RIP,RSP and RFLAGS](docs/screenshots/five.png)

## C. Addressing modes

Array: `numbers dq 10, 20, 30, 40, 50`

For register and immediate addressing: `mov rax, rbx` uses register addressing. `mov rcx, 100` and `mov rdx, 0x1234` use immediate addressing with the source being a constant (100 and 0x1234) and destination being RCX/RDX. Difference is simple: register contains some value which changes during the program lifetime, while immediate is a part of the instruction itself and cannot be written to.

Memory addressing modes tests for numbers :

- direct addressing: `mov rax, [numbers]` loads the first element directly from the label
- register indirect addressing: lea loads the address of numbers into rbx , and then `mov rax, [rbx]` loads the value from it
- based indexed addressing: `mov rax, [rbx+rcx*8]` with RCX = 2 loads numbers[2] which is 30
- displacement addressing: `mov rax, [rbx + 8]` loads value with fixed 8-byte offset, thus loading numbers[1]
- base + index + displacement addressing: with RCX = 1 , `[rbx + rcx*8 + 8]` corresponds to offset 16 and `[rbx + rcx*8 + 24]` corresponds to offset 32 (50)

### Effective address

```
effective address = base + index * scale + displacement
```

where base is RBX (starting address of the array), index is RCX, displacement is the constant offset from the end of the expression, and scale is the size of the element in bytes (the CPU allows 1, 2, 4 or 8 bytes per element). In our case the scale has to be 8 because of dq (64-bit integer) declarations and each takes 8 bytes.

Short check of the offsets of three elements:

```
numbers[1] --> RBX + 8 (offset 8)
numbers[2] --> RBX + 1*8 + 8 (offset 16)
numbers[4] --> RBX + 1*8 + 24 (offset 32)
```

![Array and stored values](docs/screenshots/six.png)

## D. Processor Flags

| Operation | Result | ZF | CF | SF | OF |
|---|---|---|---|---|---|
| 25 - 25 | 0 | 1 | 0 | 0 | 0 |
| 3 - 5 (16-bit) | 0xFFFE | 0 | 1 | 1 | 0 |
| 127 + 1 (8-bit) | 0x80 | 0 | 0 | 1 | 1 |

I set breakpoints right after each arithmetic line so nothing overwrites RFLAGS until I check it.

ZF gets 1 in case of 25 - 25 because of zero result. Other two results are non-zero (0xFFFE and 0x80) so ZF remains 0.

CF is set to 1 in 3 - 5 (16-bit subtraction). If unsigned numbers are considered there is no way to subtract 5 from 3 without borrowing so it results in wrap-around (0xFFFE or 65534). In case of 25 - 25 and 127 + 1 (128 fits in range of 0...255) there is no need in carry/borrow.

SF flag is just a copy of MSB of the result. Number 0 has zero MSB. In 0xFFFE MSB is bit 15 = 1, in 0x80 ( 1000 0000 ) MSB is bit 7 = 1. Hence, SF flag is set to 1 in both cases.

OF flag is set to 1 for 127 + 1 operation in AL register. Maximum value of signed 8-bit integer is 127 ( 0x7F ), addition of 1 to it results in 0x80 which is -128 in two's complement representation. Positive integers sum gives a negative result so signed overflow occurred.

CPU does not know whether signed or unsigned numbers are used, it simply processes the binary data and sets CF and OF independently. CF is used for unsigned carry/borrow (result goes beyond the unsigned value range or below zero) and OF is used for signed overflow. That is why the three operations above produce such a different result: 25 - 25 sets only ZF, 3 - 5 sets CF and SF (OF is not set because -2 is a perfectly valid signed 16-bit number) and 127 + 1 keeps CF = 0 while setting SF and OF.

![Flags after 25 - 25](docs/screenshots/seven.png)

![Flags after 3 - 5](docs/screenshots/eight.png)

![Flags after 127 + 1](docs/screenshots/nine.png)

## E. Bitwise operations

| Operation | A | B | Result |
|---|---|---|---|
| AND | 0x3C | 0x0F | 0x0C |
| OR | 0x3C | 0x0F | 0x3F |
| XOR | 0x3C | 0x0F | 0x33 |
| NOT | 0x3C | - | 0xC3 |

In 8-bit binary representation:

```
0x3C = 0011 1100
0x0F = 0000 1111
AND: 0000 1100 (0x0C) --> bits 2,3 remained 1
OR: 0011 1111 (0x3F) --> bits 0-5 are 1
XOR: 0011 0011 (0x33) --> bits 0, 1, 4, 5
NOT: 1100 0011 (0xC3) --> inverse of 0x3C
```

AND returns 1 only when both bits are 1, thus bits 2 and 3 remain 1. OR returns 1 when at least one of the bits is 1. XOR returns 1 if bits are different and cancels out bits 2 and 3 because both numbers have 1 there. NOT is just an unary operation which takes single operand and flips all bits.

There is one more interesting thing about bitwise operations. AND, OR and XOR update status flags and clear CF and OF, while NOT does not affect anything. In x86 it is just a direct bitwise operation without any flags processing.

![AND](docs/screenshots/ten.png)

![OR](docs/screenshots/eleven.png)

![XOR](docs/screenshots/twelve.png)

![NOT](docs/screenshots/thirteen.png)

## F. Instructions to Compile and Run

Source: `src/register_analyzer.asm`

Setup: SASM, NASM assembler, x64 mode.

1. Open SASM, go to Settings > Build and select NASM + x64.
2. File>Open->`src/register_analyzer.asm`.
3. Run Build and run (nothing is printed, output is in registers/memory).
4. Set breakpoints on lines 55, 58, 61, 64, 73, 100, 106, 112, 118, 122, 126, 130 and press Debug.
5. Turn on Show registers and Show memory from the Debug menu and step through.

## G. Reflection

Going step by step in SASM and watching values of registers helped to understand these concepts much better than just reading slides. Even knowing that EAX,AX and AL are a part of RAX it was unexpected that `mov eax, 0xAABBCCDD` will clear the upper part of RAX to zero. Also, understanding addressing modes was easier when I have seen how `[rbx+rcx*8 + 24]` points to 50 in memory because each dq is 8 bytes long.

Comparing 3-5 and 127+1 operations side by side helped to distinguish CF and OF flags in my mind, since before it they were somehow blurry. As for bitwise operations, they appear very often when it comes to masks, permission flags or xor to zeroize a register. Major inconvenience of this lab is setting breakpoints right after the operation before RFLAGS gets changed by something else and double checking byte offsets in the array.
