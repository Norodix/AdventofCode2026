.data

password_start:
.quad 100000000000060
password_len=8
password:
.ascii "abcde"
password_end:
seed_len=.-password
.word 0

printnum:
.asciz "%d\n"
printnum_tab:
.asciz "%d\t"

.text

.global main

// return the step number when this position (x0) was filled (1 based index)
get_fill_step:
	stp x20, x30, [sp, -16]!

	// Step n fills up to S_n (sum of arithmetic series) fields (after the seed)
	sub x0, x0, seed_len
	// To calculate the n this formula is used: ceil((sqrt(1+8*S_n) - 1)/2)
	lsl x0, x0, 3 // S_n * 8
	add x0, x0, 1
	scvtf d0, x0
	bl sqrt
	fmov d1, 1.0
	fsub d0, d0, d1
	fmov d1, 2.0
	fdiv d0, d0, d1
	bl ceil
	fcvtzs x0, d0

	ldp x20, x30, [sp], 16
ret

// x0 is the step count
step_sum:
	stp x20, x30, [sp, -16]!
	add x1, x0, 1
	mul x0, x0, x1 // n * (n+1)
	lsr x0, x0, 1
	ldp x20, x30, [sp], 16
ret

// x0 is the number under test
get_offset_from_step_end:
	stp x20, x30, [sp, -16]!

	mov x20, x0
	bl get_fill_step
	bl step_sum
	add x0, x0, seed_len
	sub x0, x0, x20

	ldp x20, x30, [sp], 16
ret

// get the offset that was copied to the offset x0
get_parent_number:
	stp x20, x30, [sp, -16]!
	stp x21, x22, [sp, -16]!

	mov x20, x0
	bl get_offset_from_step_end
	mov x21, x0
	mov x0, x20
	bl get_fill_step
	add x0, x0, x21

	ldp x21, x22, [sp], 16
	ldp x20, x30, [sp], 16
ret

// get which char goes at x0 position (1-based index)
get_char_at_pos:
	stp x20, x30, [sp, -16]!
	stp x21, x22, [sp, -16]!

1:
	cmp x0, seed_len
	ble 99f
	bl get_parent_number
	b 1b

99:
	// load character at offset
	ldr x1, =password
	add x0, x1, x0
	sub x0, x0, 1 // the seed is 0-indexed
	ldrb w0, [x0]

	ldp x21, x22, [sp], 16
	ldp x20, x30, [sp], 16
ret

main:
	stp x20, x30, [sp, -16]!
	stp x21, x22, [sp, -16]!
	stp x23, x24, [sp, -16]!
	stp x25, x26, [sp, -16]!

	ldr x20, password_start
	add x21, x20, password_len
1:
	mov x0, x20
	bl get_char_at_pos
	bl putchar
	add x20, x20, 1
	cmp x20, x21
	blt 1b

	ldp x25, x26, [sp], 16
	ldp x23, x24, [sp], 16
	ldp x21, x22, [sp], 16
	ldp x20, x30, [sp], 16
	mov x0, 0
	ret

.end
