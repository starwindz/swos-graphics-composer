#ifndef __PITCH_H_
#define __PITCH_H_

/* types of pitch in SWOS - palette is set accordingly */
enum pitch_types {
    FROZEN,
    MUDDY,
    WET,
    SOFT,
    NORMAL,
    DRY,
    HARD
};

/* global informations about pitch */
typedef struct _Pitch_info {
    short  x;           /* x position in pitch                               */
    short  y;           /* y       -||-                                      */
    short  curx;
    short  cury;
    uchar  cur_color;
    schar  cur_pitch;
    schar  pitch_type;  /* SWOS pitch type (palette)                         */
    uchar  edit_mode:1; /* is edit mode active?                              */
    uchar  numbers:1;   /* write pattern numbers?                            */
    uchar  changed:1;   /* any pitch file changed?                           */
    char   *pal;        /* current pitch palette                             */
    ushort curtile;
    char   *tilescr;
} Pitch_info;

void DrawPitch(char *where, uint x, uint y, uint pitch, uint pitch_type,
               bool grid, bool numbers);
void SetPitchPalette(uint pattern_no);

#define SWOS_PATTERNS_LIMIT 296 /* maximum number of unique patterns per     */
                                /* pitch that SWOS can handle                */

extern const Mode PitchMode;

#endif