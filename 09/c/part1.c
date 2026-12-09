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

char get_fitting(char up, char down, char left, char right) {
    char only_valid = '\0';
    char available[] = "FLJ7|-";
    char *test = available;
    while (*test != 0) {
	char t = *test;
	test++;
	if (connects_to_down(t)     && blocks_from_up(down))    continue;
	if (connects_to_up(t)       && blocks_from_down(up))    continue;
	if (connects_to_left(t)     && blocks_from_right(left)) continue;
	if (connects_to_right(t)    && blocks_from_left(right)) continue;
	if (connects_to_up(down)    && blocks_from_down(t))     continue;
	if (connects_to_down(up)    && blocks_from_up(t))       continue;
	if (connects_to_left(right) && blocks_from_right(t))    continue;
	if (connects_to_right(left) && blocks_from_left(t))     continue;
	if (only_valid != 0) return 0; // multiple fits
	only_valid = t;
    }
    return only_valid;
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
