all: part1 part2

%: %.S
	aarch64-linux-gnu-gcc -static -g $< -o $@ -lm

%: %.s
	aarch64-linux-gnu-gcc -static -g $< -o $@ -lm

test1: part1
	qemu-aarch64 $< example

test2: part2
	qemu-aarch64 $< example
