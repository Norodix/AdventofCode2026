#include "stdio.h"
#include "string.h"
#include "stdlib.h"
#include "stdint.h"
#include "wchar.h"
#include "locale.h"

#define LINELEN 1000

int base_times[256] = {
    ['|'] = 2,
    ['-'] = 3,
    ['F'] = 5,
    ['7'] = 7,
    ['L'] = 11,
    ['J'] = 13
};

void print_tiles(char* tiles, int n) {
	// setlocale(LC_CTYPE, "");
	for(int i = 0; i < n; i++) {
		for (int j = 0; j < n; j++) {
			char c = tiles[i*n+j];
			wchar_t unichar;
			if (c == 'J') unichar = 0x1CE44;
			if (c == 'F') unichar = 0x1CE1B;
			if (c == 'L') unichar = 0x1CE3D;
			if (c == '7') unichar = 0x1CE27;
			if (c == '-') unichar = 0x1CE1F;
			if (c == '|') unichar = 0x1CE29;
			if (c == '.') unichar = ' ';
			// wprintf(L"%lc", unichar);
			printf("%c", c);
		}
		// wprintf(L"\n");
		printf("\n");
	}
}

int blocks_from_left(char c) {
    if (c == 'F' ||
	c == 'L' ||
	c == '|' ||
	c == '#') return 1;
    return 0;
}

int blocks_from_right(char c) {
    if (c == 'J' ||
	c == '7' ||
	c == '|' ||
	c == '#') return 1;
    return 0;
}

int blocks_from_up(char c) {
    if (c == 'F' ||
	c == '7' ||
	c == '-' ||
	c == '#') return 1;
    return 0;
}

int blocks_from_down(char c) {
    if (c == 'J' ||
	c == 'L' ||
	c == '-' ||
	c == '#') return 1;
    return 0;
}

int connects_to_left(char c) {
    if (c=='.') return 0;
    return !blocks_from_left(c);
}
int connects_to_right(char c) {
    if (c=='.') return 0;
    return !blocks_from_right(c);
}
int connects_to_up(char c) {
    if (c=='.') return 0;
    return !blocks_from_up(c);
}
int connects_to_down(char c) {
    if (c=='.') return 0;
    return !blocks_from_down(c);
}

int is_char_fitting(char test, char up, char down, char left, char right) {
    if (connects_to_down(test)  && blocks_from_up(down))    return 0;
    if (connects_to_up(test)    && blocks_from_down(up))    return 0;
    if (connects_to_left(test)  && blocks_from_right(left)) return 0;
    if (connects_to_right(test) && blocks_from_left(right)) return 0;
    if (connects_to_up(down)    && blocks_from_down(test))  return 0;
    if (connects_to_down(up)    && blocks_from_up(test))    return 0;
    if (connects_to_left(right) && blocks_from_right(test)) return 0;
    if (connects_to_right(left) && blocks_from_left(test))  return 0;
    return 1;
}

char get_fitting(char up, char down, char left, char right) {
    char only_valid = '\0';
    char available[] = "FLJ7|-";
    char *test = available;
    while (*test != 0) {
	char t = *test;
	test++;
	if (!is_char_fitting(t, up, down, left, right)) continue;
	if (only_valid != 0) return 0; // multiple fits
	only_valid = t;
    }
    return only_valid;
}

// Get the loop legnth starting at index
// returns 0 if the loop is terminated
int get_loop_len(char* tiles, int n, int start_index) {
    int index = start_index;
    int prev = -1;
    int next = -1;
    int steps = 0;
    while (1) {
	switch (tiles[index]) {
	    case '|':
		next = index + n;
		if (next == prev) next = index - n;
		break;
	    case '-':
		next = index + 1;
		if (next == prev) next = index - 1;
		break;
	    case 'F':
		next = index + 1;
		if (next == prev) next = index + n;
		break;
	    case 'L':
		next = index - n;
		if (next == prev) next = index + 1;
		break;
	    case 'J':
		next = index - n;
		if (next == prev) next = index - 1;
		break;
	    case '7':
		next = index + n;
		if (next == prev) next = index - 1;
		break;
	    case '.':
		return 0;
	}
	prev = index;
	index = next;
	steps++;
	if (index == start_index) break;
    }
    return steps;
}

int get_maximal_len(char* tiles, int n) {
    int max = (n-2)*(n-2);
    for (int r = 1; r < n-1; r++) {
	for (int c = 1; c < n-1; c++) {
	    char center = tiles[r*n+c];
	    if (center == '#') {
		max--;
	    }
	}
    }
    return max;
}

int recursive_fill(char* tiles, int n, int offset, int max_len) {
    // find the first . char
    char available[] = "FLJ7|-";
    char *test = available;
    int index = 0;
    for (int r = 1; r < n-1; r++) {
	for (int c = 1; c < n-1; c++) {
	    char center = tiles[r*n+c];
	    if (center == '.') {
		index = r*n+c;
		goto found_dot;
	    }
	}
    }
    // we have not found a dot, for now just return 1
    return 1;
found_dot:
    printf("%d\n", index);
    while (*test != 0) {
	char t = *test;
	test++;
	// put in this character
	// check if fits at all, if not continue
	char up = tiles[index-n];
	char down = tiles[index+n];
	char left = tiles[index-1];
	char right = tiles[index+1];
	if (!is_char_fitting(t, up, down, left, right)) continue;
	tiles[index] = t;
	// check loop length
	int len = get_loop_len(tiles, n, index);
	// if loop length is smaller than the full square, continue with the next char
	if (len) {
	    if (len < max_len) {
		// print_tiles(tiles, n);
		// printf("Failed with %d/%d at %d,%d\n", len, max_len, index/n, index%n);
		// no good
		continue;
	    } else {
		// we have found a full loop!
		return 1;
	    }
	}
	// if loop fully covers the 
	// if loop is not finished keep going
	int ret = recursive_fill(tiles, n, index, max_len);
	if (ret) return 1;
    }
    // We have ran out of characters to try without anything giving success, this branch is doomed
    // reset the char under test
    tiles[index] = '.';
    return 0;
}

int main(int argc, char **argv) {
    int cols, rows;
    char* tiles;
    char line[LINELEN];
    if (argc != 2) {
        printf("Must have 1 arg, the input file name\n");
        return -1;
    }

    FILE* f = fopen(argv[1], "r");
    if (f == NULL){
        printf("Could not open file\n");
        return -2;
    }

    fgets(line, LINELEN, f);
    cols = strlen(line) - 1;
    rows = 0;
    tiles = (char*) malloc(cols * cols + 1);
    while (!feof(f)) {
	strncpy(tiles+(rows*cols), line, cols);
        rows++;
        fgets(line, LINELEN, f);
    }
    rewind(f);

    print_tiles(tiles, cols);
    // Allocate array to store the tiles
    for (int r = 1; r < rows-1; r++) {
	for (int c = 1; c < cols-1; c++) {
	    char center = tiles[r*cols+c];
	    if (center != '.') continue;

	    char up = tiles[(r-1)*cols+c];
	    char down = tiles[(r+1)*cols+c];
	    char left = tiles[r*cols+c-1];
	    char right = tiles[r*cols+c+1];

	    char fitting = get_fitting(up, down, left, right);
	    if (fitting) {
		tiles[r*cols+c] = fitting;
		r--;
		c--;
	    }
	}
    }

    print_tiles(tiles, cols);

    int max_len = get_maximal_len(tiles, cols);
    recursive_fill(tiles, cols, 0, max_len);

    printf("\n\n");
    print_tiles(tiles, cols);

    uint64_t sum = 0;
    for (int r = 1; r < rows-1; r++) {
	for (int c = 1; c < cols-1; c++) {
	    char center = tiles[r*cols+c];
	    sum += (1 + (r-1) + (c-1) * 1000) * base_times[center];
	}
    }

    printf("Total time: %lu\n", sum);

}
