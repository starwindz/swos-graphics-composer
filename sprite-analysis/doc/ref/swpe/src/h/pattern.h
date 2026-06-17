#ifndef __PATTERN_H_
#define __PATTERN_H_

#define MAX_PITCH       6
#define MAX_PITCH_TYPES 7

/* width and height of complete virtual pitch */
#define PITCH_W 672
#define PITCH_H 848

#define COLOR_TABLE_SIZE 27
#define S 42  /* starting pattern */

/* information about patterns in each pitch */
typedef struct _Pattern {
    uint   *ptrs;       /* array of pointers to patterns (index file)        */
    uint   *data;       /* actual pattern data                               */
    int    num_ptrs;
    uint   maxpatterns;
    uchar  changed:1;
} Pattern;

/* global patterns informations */
typedef struct _Patterns_info {
    schar cur_pitch;
    short cur_pattern;
    uchar changed:1;
} Patterns_info;

void DrawPattern(char *where, uint pitch);
void CopyPattern(char *from, char *where, uint width, uint height, uint pitch);
bool SaveChangesToPatterns();
byte *PatternsGetPalette(void);

extern const Mode PatternMode;

#endif