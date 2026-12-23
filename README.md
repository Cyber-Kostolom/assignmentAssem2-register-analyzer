# Assignment 2: Registers, Addressing Modes, Processor Flags, and Bitwise Operations

## A. Project Overview
This project (`src/register_analyzer.asm`) is a hands-on x86-64 NASM walkthrough of how a CPU actually stores numbers, points to the next instruction, reacts to math, and flips bits. Instead of treating registers and memory as black boxes, the program runs short experiments and saves key outputs in `.bss` so you can verify them step by step in SASM.


### Repository Structure
```text
assignment2-register-analyzer/
├── src/
│   └── register_analyzer.asm
├── docs/
│   └── screenshots/
├── README.md
└── .gitignore
```

## B. Register Organization

### General-Purpose Registers and Hierarchies

Think of x86-64 general-purpose registers as nesting drawers: `RAX` is the full 64-bit box, `EAX` is the lower half, `AX` is a smaller tray inside it, and `AH`/`AL` are the top and bottom bytes of that tray. The same layout applies to `RBX`, `RCX`, and `RDX` (alongside `RSI`, `RDI`, `RBP`, `RSP`, and `R8`–`R15`).

In practice, writing to `AL` or `AX` leaves the upper bits alone. Writing to 32-bit `EAX` in 64-bit mode wipes the top 32 bits of `RAX` to zero—a hardware rule that trips people up if they expect `RAX`'s upper half to survive.

| **Step**                    | **`RAX` (Hex)**      | **`RIP`**  | **`EFLAGS`**   |
| --------------------------- | -------------------- | ---------- | -------------- |
| Init (`0x123456789ABCDEF0`) | `0x123456789abcdef0` | `0x401514` | `0x202 [ IF ]` |
| After `mov al, 0x55`        | `0x123456789abcde55` | `0x401516` | `0x202 [ IF ]` |
| After `mov ax, 0x1122`      | `0x123456789abc1122` | `0x40151a` | `0x202 [ IF ]` |
| After `mov eax, 0xAABBCCDD` | `0xaabbccdd`         | `0x40151f` | `0x202 [ IF ]` |

![RAX state](docs/screenshots/al.png)
![AX state](docs/screenshots/ax.png)
![EAX state](docs/screenshots/eax.png)
![MOV RAX, RBX state](docs/screenshots/movraxrbx.png)

### Special-Purpose and Segment Registers
- **RIP** — Instruction Pointer: the CPU's bookmark holding the address of the next instruction; it moves forward as code executes.
- **RFLAGS** — Processor Flags: the dashboard of single-bit indicators (`ZF`, `CF`, `SF`, `OF`, `IF`, and others).
- **RSP** — Stack Pointer: tracks the current top of the stack.
- **RBP** — Base Pointer: anchors a stack frame for easier reference.
- **CS** — Code Segment: selector for the executing code segment (leave untouched in user-space x86-64).
- **DS** — Data Segment: legacy data segment selector (mostly historical in 64-bit mode).
- **SS** — Stack Segment: legacy stack segment selector (conceptual in 64-bit mode).
- **ES** — Extra Segment: legacy extra segment selector (conceptual in 64-bit mode).

## C. Addressing Modes

### Register and Immediate Addressing

- `mov rax, rbx` — Register addressing: copies from register `RBX` (source) into register `RAX` (destination).
- `mov rcx, 100` — Immediate addressing: loads the literal constant `100` (source) into `RCX` (destination).
- `mov rdx, 0x1234` — Immediate addressing: loads the hex constant `0x1234` (source) into `RDX` (destination).

The short version: immediate operands are baked right into the instruction bytes, while register operands read or write live CPU storage.

### Memory Addressing (`numbers dq 10, 20, 30, 40, 50`)

Array lookups use `base + index * scale + displacement`: `base` is the starting address register, `index` holds the element offset, `scale` is `8` (because each `dq` is 8 bytes), and `displacement` adds a fixed byte shift.
- **Direct:** `mov rax, [numbers]`
- **Register indirect:** `lea rbx, [numbers]`, `mov rax, [rbx]` → saved in `ind_first` (`10`)
- **Based-indexed:** `[rbx + rcx*8]` with `rcx = 2` → saved in `bi_third` (`30`)
- **Displacement / indexed:** `[rbx + 1*8]` (`20` → `disp_second`), `[rbx + rcx*8 + 0]` (`30` → `disp_third`), `[rbx + 4*8]` (`50` → `disp_fifth`)

![Memory addressing](docs/screenshots/memorymovrax.png)

## D. Processor Flags

- **ZF (Zero Flag):** lights up when the result is `0`.
- **CF (Carry Flag):** signals unsigned carry or borrow across the boundary.
- **SF (Sign Flag):** mirrors the sign bit (top bit) of the result.
- **OF (Overflow Flag):** flags signed math spilling past its valid range.

|**Operation**|**Result**|**`ZF`**|**`CF`**|**`SF`**|**`OF`**|
|---|---|---|---|---|---|
|`25 - 25`|`0`|1|0|0|0|
|`3 - 5` (16-bit)|`0xFFFE`|0|1|1|0|
|`127 + 1` (8-bit)|`0x80`|0|0|1|1|

![ZF flag state](docs/screenshots/axmov3.png)
![CF and SF flags state](docs/screenshots/almov127.png)
![OF and SF flags state](docs/screenshots/almovbit.png)


`3 - 5` triggers unsigned borrow (`CF`) because you can't subtract 5 from 3 unsigned without wrapping. `127 + 1` triggers signed overflow (`OF`) because 8-bit signed math tops out at `+127` and wraps to `-128` (`0x80`). In the SASM capture for `127 + 1`, `AF` is also set alongside `SF` and `OF`.

## E. Bitwise Operations (`bit_a = 0x3C`, `bit_b = 0x0F`)

|**Operation**|**Operand A (bin)**|**Operand B (bin)**|**Result (hex / bin)**|
|---|---|---|---|
|`AND`|`0011_1100`|`0000_1111`|`0x0C` (`0000_1100`)|
|`OR`|`0011_1100`|`0000_1111`|`0x3F` (`0011_1111`)|
|`XOR`|`0011_1100`|`0000_1111`|`0x33` (`0011_0011`)|
|`NOT`|`0011_1100`|—|`0xC3` (`1100_0011`)|

Each instruction has a clear job: `AND` masks (keeps only shared `1`s), `OR` sets (keeps `1`s from either side), `XOR` toggles/spots differences, and `NOT` flips every bit without touching processor flags. Results are saved in `.bss` (`and_result`, `or_result`, `xor_result`, `not_result`).

![Bitwise memory](docs/screenshots/bitwise_memory.png)

## F. Instructions to Compile and Run

- **Setup:** SASM set to **x64** with **NASM** (Intel syntax).
- **File:** `src/register_analyzer.asm`.
- **How to run:** Open `src/register_analyzer.asm`, press **F9** to build, drop breakpoints on the line right after the instruction you care about, and hit **F5** to debug. Watch **Registers** on the right and **Memory** on the top (switch byte outputs to `Hex` + `b` so neighboring bytes don't merge).

## G. Reflection

Stepping through `register_analyzer.asm` made low-level quirks much easier to remember: sub-registers aren't isolated variables, `base + index * scale + displacement` is just clean pointer arithmetic scaled by 8, and flags have to be read right after `sub`/`add` before the next instruction wipes them. In real code, bitwise ops are everyday tools for masks, packed flags, wire protocols, and fast checks.

The main friction in SASM was its GDB input box rejecting `info` commands, having to switch the Memory view to `Hex` + `b` to avoid glued-together bytes, and remembering to place breakpoints one line after each target instruction.