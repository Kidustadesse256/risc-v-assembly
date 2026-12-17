# Recursive factorial in RISC-V assembly
# Author: Kidus Tadesse
# Contains main and the recursive fact function. The printf helpers live in
# ../lib (printf.s, printnum.s, printstr.s). Open all four files in RARS,
# enable "Assemble all files currently open", then assemble and run.

        .data                         # Begin the data segment for constant strings.

# These strings match the equivalent C program shown below.
prompt: .asciz "Please enter n: "     # NUL-terminated prompt format string.
result: .asciz "factorial(%d) = %d\n" # NUL-terminated result format string.

        .text                         # Begin the executable-instruction(code) segment.
        .globl main                   # Make main visible to RARS as the entry point.

# -----------------------------------------------------------------------------
# main
# Equivalent C:
#   int n, answer;
#   printf("Please enter n: ");
#   scanf("%d", &n);
#   answer = fact(n);
#   printf("factorial(%d) = %d\n", n, answer);
# -----------------------------------------------------------------------------
main:                                 # Program entry point.
        # printf("Please enter n: ");
        la      a0, prompt              # a0 = format-string address
        jal     ra, printf               # Call printf, defined in printf.s.

        # RARS has no C scanf. Syscall 5 reads an integer and returns it in a0.
        li      a7, 5                   # RARS Read Integer
        ecall                           # Read the user's integer; RARS returns it in a0.
        mv      s0, a0                  # s0 = n

        # answer = fact(n);
        mv      a0, s0                  # pass n as fact's first argument
        jal     ra, fact                # Call the recursive factorial function.
        mv      s1, a0                  # s1 = answer returned by fact

        # printf("factorial(%d) = %d\n", n, answer);
        la      a0, result              # a0 = format-string address
        mv      a1, s0                  # first %d argument: n
        mv      a2, s1                  # second %d argument: answer
        jal     ra, printf               # Call printf to display n and its factorial.

        li      a7, 10                  # RARS Exit
        ecall                           # End the RARS program.

# -----------------------------------------------------------------------------
# int fact(int n)
#
# Input : a0 = n
# Output: a0 = n!
#
# Base case: n < 2 returns 1.
# Recursive case: n * fact(n - 1).
# -----------------------------------------------------------------------------
fact:                                 # Beginning of the recursive factorial function.
        addi    sp, sp, -16             # allocate aligned stack-frame space
        sw      ra, 12(sp)               # save return address before recursion
        sw      s0, 8(sp)                # preserve caller's s0
        mv      s0, a0                   # retain original n across function call

        li      t0, 2                   # t0 = 2, the boundary for the base case.
        blt     s0, t0, fact_base        # if n < 2, return 1

        addi    a0, s0, -1               # recursive argument = n - 1
        jal     ra, fact                 # a0 = fact(n - 1)
        mul     a0, s0, a0               # a0 = n * fact(n - 1)
        j       fact_done                # Skip the base case after recursive result.

fact_base:                            # Base-case path for n less than 2.
        li      a0, 1                    # 0! and 1! are 1

fact_done:                            # Common function-return path.
        lw      s0, 8(sp)                # restore caller's saved register
        lw      ra, 12(sp)               # restore return address
        addi    sp, sp, 16               # release stack frame
        ret                              # return to caller
