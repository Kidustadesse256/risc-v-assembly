# RISC-V Assembly

Recursive algorithms written by hand in RISC-V assembly and run on the [RARS](https://github.com/TheThirdOne/rars) simulator. Each program manages its own stack frames: saving the return address and arguments, recursing, then restoring state on the way back out. That's the same calling-convention work a compiler does for C.

| Program | What it does |
|---|---|
| [`factorial/`](factorial) | Reads `n` and computes `n!` recursively |
| [`towers-of-hanoi/`](towers-of-hanoi) | Reads a disk count and prints every move to solve Towers of Hanoi recursively |

## Sample output

**Factorial**
```
Please enter n: 10
factorial(10) = 3628800
```

**Towers of Hanoi (3 disks → 7 moves)**
```
Enter the number of disks: 3
 Move disk 1 from rod A to rod B
 Move disk 2 from rod A to rod C
 Move disk 1 from rod B to rod C
 Move disk 3 from rod A to rod B
 Move disk 1 from rod C to rod A
 Move disk 2 from rod C to rod B
 Move disk 1 from rod A to rod B
```

## Concepts shown

- Recursion in assembly: base cases, recursive calls and unwinding
- Stack frame setup and teardown (`sp`, saved `ra` and argument registers)
- RISC-V calling conventions: argument registers `a0`–`a7`, return values
- Console I/O through RARS environment calls
- Splitting a program across multiple assembly files with `.globl` symbols

Each `.s` file is commented line by line, with the equivalent C shown alongside the assembly.

## Run it

1. Download [RARS](https://github.com/TheThirdOne/rars/releases) (needs Java).
2. Open the program's `.s` file plus the three files in `lib/`.
3. Turn on **Settings → Assemble all files currently open**, then assemble and run.

Or from the command line:

```bash
java -jar rars.jar nc me towers-of-hanoi/hanoi.s lib/printf.s lib/printnum.s lib/printstr.s
```

## Repository layout

```
factorial/         factorial.s + sample output
towers-of-hanoi/   hanoi.s + sample output
lib/               shared printf-style output helpers
```

The helper routines in `lib/` (`printf`, `printDec`/`printHex`, `printStr`) are reusable support code that I didn't write. The algorithm programs are my own.
