# Recursive Towers of Hanoi in RISC-V assembly
# Author: Kidus Tadesse
# Uses the printf helpers in ../lib. Open hanoi.s plus the three lib files in
# RARS, enable "Assemble all files currently open", then assemble and run.


        .data                           # Begin data segment for strings.

prompt:    .asciz "Enter the number of disks: "  # Exact input prompt.
move_fmt:  .asciz "\n Move disk %d from rod %s to rod %s" # Move format.
newline:   .asciz "\n"                  # Final newline printed after all moves.
rod_a:     .asciz "A"                   # String used for rod A.
rod_b:     .asciz "B"                   # String used for rod B.
rod_c:     .asciz "C"                   # String used for rod C.

        .text                           # Begin executable code segment.
        .globl main                     # Make main the RARS entry point.

# -----------------------------------------------------------------------------
# main
# C equivalent:
#   printf("Enter the number of disks: ");
#   scanf("%d", &n);
#   towersHanoi(n, "A", "B", "C");
#   printf("\n");
# -----------------------------------------------------------------------------
main:                                   # Program entry point.
        la      a0, prompt              # a0 = address of the prompt string.
        jal     ra, printf               # Call the unchanged supplied printf.

        li      a7, 5                   # Select RARS Read Integer service.
        ecall                           # Read n; RARS returns it in a0.

        la      a1, rod_a               # a1 = fromRod = "A".
        la      a2, rod_b               # a2 = toRod = "B".
        la      a3, rod_c               # a3 = auxRod = "C".
        jal     ra, towersHanoi          # Recursively print all required moves.

        la      a0, newline              # a0 = final newline format string.
        jal     ra, printf               # Match the final printf("\n") in C.

        li      a7, 10                  # Select RARS Exit service.
        ecall                           # End the program.

# -----------------------------------------------------------------------------
# void towersHanoi(int n, char *fromRod, char *toRod, char *auxRod)
#
# Input : a0 = n, a1 = fromRod string, a2 = toRod string, a3 = auxRod string
# Output: none; each disk move is printed through the supplied printf function.
#
# The C program's chars are represented here by one-character strings because
# the supplied printf handles %s, not %c. The displayed output remains the same.
# -----------------------------------------------------------------------------
towersHanoi:                            # Start of the recursive function.
        addi    sp, sp, -32             # Allocate an aligned stack frame.
        sw      ra, 28(sp)               # Save return address before recursion.
        sw      s0, 24(sp)               # Preserve caller's s0 register.
        sw      s1, 20(sp)               # Preserve caller's s1 register.
        sw      s2, 16(sp)               # Preserve caller's s2 register.
        sw      s3, 12(sp)               # Preserve caller's s3 register.
        mv      s0, a0                   # s0 = n for use after recursive calls.
        mv      s1, a1                   # s1 = fromRod.
        mv      s2, a2                   # s2 = toRod.
        mv      s3, a3                   # s3 = auxRod.

        li      t0, 1                    # t0 = base-case disk count.
        beq     s0, t0, hanoi_base       # If n == 1, print one move and return.

        # towersHanoi(n - 1, fromRod, auxRod, toRod);
        addi    a0, s0, -1               # First argument is n - 1.
        mv      a1, s1                   # Keep the original from rod.
        mv      a2, s3                   # Auxiliary rod becomes destination.
        mv      a3, s2                   # Original destination becomes auxiliary.
        jal     ra, towersHanoi          # First recursive call.

        # printf("\n Move disk %d from rod %s to rod %s", n, fromRod, toRod);
        la      a0, move_fmt             # a0 = move format string.
        mv      a1, s0                   # First conversion (%d) = disk number.
        mv      a2, s1                   # Second conversion (%s) = fromRod.
        mv      a3, s2                   # Third conversion (%s) = toRod.
        jal     ra, printf               # Print this move.

        # towersHanoi(n - 1, auxRod, toRod, fromRod);
        addi    a0, s0, -1               # First argument is n - 1.
        mv      a1, s3                   # Auxiliary rod becomes source.
        mv      a2, s2                   # Keep the original destination rod.
        mv      a3, s1                   # Original source becomes auxiliary.
        jal     ra, towersHanoi          # Second recursive call.
        j       hanoi_done               # Skip base case after recursive work.

hanoi_base:                              # Handle the n == 1 base case.
        la      a0, move_fmt             # a0 = move format string.
        li      a1, 1                    # First conversion (%d) = disk 1.
        mv      a2, s1                   # Second conversion (%s) = fromRod.
        mv      a3, s2                   # Third conversion (%s) = toRod.
        jal     ra, printf               # Print the single required move.

hanoi_done:                              # Restore state and return to caller.
        lw      s3, 12(sp)               # Restore caller's s3.
        lw      s2, 16(sp)               # Restore caller's s2.
        lw      s1, 20(sp)               # Restore caller's s1.
        lw      s0, 24(sp)               # Restore caller's s0.
        lw      ra, 28(sp)               # Restore return address.
        addi    sp, sp, 32               # Release this function's stack frame.
        ret                              # Return to caller.
