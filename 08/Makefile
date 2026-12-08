all: part1 part2

%: %.S
	aarch64-linux-gnu-gcc -static -lm -g $< -o $@

%: %.s
	aarch64-linux-gnu-gcc -static -lm -g $< -o $@

test1: part1
	qemu-aarch64 $< example

test2: part2
	qemu-aarch64 $< example
