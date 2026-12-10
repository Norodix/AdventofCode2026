.data

map:
#include "example"
map_end:
.word 0

printnum:
.asciz "%ld\n"

.text
.global main

next_nodes_size=0x4000 // 16K

// x0 is the number to search for
// x1 is the base pointer of the null-terminated array (4 byte elements + 4 byte padding)
is_in_array:
1:
	ldr w2, [x1]
	cmp w2, w0
	beq 3f
	cbz w2, 2f
	add x1, x1, 8
	b 1b
2: // not in array
	mov x0, 0
	ret
3: // in array
	mov x0, 1
	ret

// index is in x0
get_char_by_index:
	stp x20, x30, [sp, -16]!

	ldr x20, =map
	add x20, x20, x0
	ldrb w0, [x20]
	ldp x20, x30, [sp], 16
ret

// x0 is the staring point (index)
// x1 is the number of columns (single row offset)
// x23 is the top of the next nodes list (read pointer)
// x24 is the bottom of the next nodes list (write pointer)
get_distance_bfs:
	stp x20, x30, [sp, -16]!
	stp x21, x22, [sp, -16]!
	stp x23, x24, [sp, -16]!
	stp x25, x26, [sp, -16]!
	mov x20, x0
	mov x21, x1
	// Allocate space for ids to be visited and the associated distances
	sub sp, sp, next_nodes_size
	mov x23, sp
	mov x24, sp
	// clear the stack
	mov x0, sp
	mov x1, 0
	mov x2, next_nodes_size
	bl memset
	// push x0 to the next id array with distance 0
	stp w20, wzr, [x24], 8 // post increment

1:
	// take the next index from the array
	ldp w25, w26, [x23], 8
	// load the char at this index
	ldr x0, =map
	add x0, x0, x25
	ldrb w0, [x0]
	// if this is a shelter, return the distance to it
	cmp w0, 'S'
	beq 99f
	// else loop through its neighbors

.macro investigate_neighbor offset
	// next index
	adds w6, w25, \offset
	mov w0, w6
	bl get_char_by_index
	cmp x0, '#'
	beq 10f // skip if not an empty
	mov w0, w6
	mov x1, sp
	bl is_in_array
	cbnz x0, 10f // skip if already visited
	// otherwise this should be added
	add w7, w26, 1 // distance + 1
	stp w6, w7, [x24], 8 // post increment
10: // not a . char
.endm
	investigate_neighbor 1
	investigate_neighbor -1
	investigate_neighbor w21
	negs w0, w21
	investigate_neighbor w0

	b 1b // do this until the target (x21 is found)

99:
	mov w0, w26
	add sp, sp, next_nodes_size
	ldp x25, x26, [sp], 16
	ldp x23, x24, [sp], 16
	ldp x21, x22, [sp], 16
	ldp x20, x30, [sp], 16
ret

main:
	stp x20, x30, [sp, -16]!
	stp x21, x22, [sp, -16]!
	stp x23, x24, [sp, -16]!
	stp x25, x26, [sp, -16]!

	ldr x20, =map
	mov x21, 0
	mov x26, 1 // global product
1:
	mov x25, 0 // local sum
	// Get the row lenght for this map
	add x0, x20, x21
	ldr x1, =map_end
	cmp x0, x1
	bge 99f
	bl strlen
	add x22, x0, 1 // one more for terminating 0
2:
	add x21, x21, 1
	ldrb w0, [x20, x21]
	cbnz w0, 3f
	// if this is 0, check if the last one is zero too
	sub x23, x21, 1
	ldrb w1, [x20, x23]
	cbnz w1, 3f
	// if double zero, then print a newline, increment one more and jump back to start
	mul x26, x26, x25
	mov x0, '\n'
	bl putchar
	add x21, x21, 1
	b 1b
3:
	cmp w0, '@'
	bne 2b

	mov x0, x21
	mov x1, x22
	bl get_distance_bfs
	add x25, x25, x0

	mov x1, x0
	ldr x0, =printnum
	bl printf
	b 2b

99:
	mov x1, x26
	ldr x0, =printnum
	bl printf

	ldp x25, x26, [sp], 16
	ldp x23, x24, [sp], 16
	ldp x21, x22, [sp], 16
	ldp x20, x30, [sp], 16
	mov x0, 0
	ret

.end

