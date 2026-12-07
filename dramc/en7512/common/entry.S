/* SPDX-License-Identifier: GPL-2.0+ */
/* Establish an SRAM stack and clear C static storage before DDR setup. */
	.set noreorder
	.set nomips16
	.section .text.entry,"ax",@progbits
	.globl ddr_entry
	.type ddr_entry, @function
ddr_entry:
#ifdef EN7528_BOOTEXT_LOWLEVEL_INIT
	/* Match the EN7528 flash bootstrap before any C code accesses DRAM.
	 * The standalone SRAM recovery path does not execute flash/start.S.
	 * Keep this stackless and leave the BootROM CPU launch records intact.
	 */
	li $8, 0xbfb00000
	li $9, 0x80071f1e
	sw $9, 0x20($8)
	li $9, 0x00071f1f
	sw $9, 0x24($8)
	li $9, 0x80050000
	sw $9, 0x34($8)
	li $10, 0xbfb10000
	li $9, 0x102d1040
	sw $9, 0($10)
	li $9, 0x200028d0
	sw $9, 0x14($10)
	sw $0, 0x954($8)
	lw $9, 0x958($8)
	ori $9, $9, 1
	sw $9, 0x958($8)
	sync
#endif
#ifdef BOOTEXT_UNIFIED
	/* Unified SRAM bootext: return from DRAMC directly into the linked chainloader. */
	la $9, _start
	li $8, 0xbfb00280
	sw $9, 0($8)
	sync
#elif defined(BOOTEXT_CHAINLOAD_ENTRY)
	/* Standalone composite bootext: hand DRAMC return to the fixed chainloader address. */
	li $8, 0xbfb00280
	li $9, BOOTEXT_CHAINLOAD_ENTRY
	sw $9, 0($8)
	sync
#endif
	/* boot2/BootROM jumps here without a C stack; use the top of FE SRAM. */
	li $sp, 0xbfa3fff0
	move $fp, $sp
	la $8, __bss_start
	la $9, _end
1:
	beq $8, $9, 2f
	 nop
	sw $0, 0($8)
	b 1b
	 addiu $8, $8, 4
2:
	/* start_spram(NEED_DDR_CALIBRATION), as in the SDK setup.c. */
	li $4, 1
	la $25, start_spram
	jr $25
	 nop
	.size ddr_entry, .-ddr_entry
