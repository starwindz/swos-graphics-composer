#include <dinput.h>
#include "global.h"
#include "debug.h"
#include "pattern.h"
#include "printstr.h"
#include "draw.h"
#include "pitch.h"
#include "util.h"
#include "dx.h"

static bool InitPitch();
static void InitPitchMode(uint old_mode);
static void FinishPitchMode();
static bool PitchKeyProc(uint code, uint data);
static byte *PitchDraw(byte *pbits, const uint pitch);
static void PitchSmoothScroll();

extern char *pitch_types[];
/* initialized by InitPatterns */
extern Pattern *patterns;

/* help for pitch mode */
static char pitch_help[] = {
    "arrows\t\t\t\t- scroll pitch\n"
    "+/-\t\t\t\t- \rchange pitch type\n(frozen, muddy etc.)\n"
    "ctrl + N\t\t\t- \rshow/hide pattern\nnumbers\n"
    "ctrl + E\t\t\t- toggle edit mode\n"
    "space/backspace\t\t- \rgo to next/previous\npitch\n"
    "page up/down\t\t- \rscroll up/down by\nabout half of screen\n"
    "home/end\t\t\t- \rgo to up-left/\n\rdown-right corner of\npitch\n"
    "F2\t\t\t\t\t- save pitch to bitmap\n"
    "insert\t\t\t\t- \rread pitch from\ncorresponding bitmap\n"
    "in edit mode:\n"
    "ctrl + arrows up/down\t- \rchange pattern number\nplus/minus one"
};

const Mode PitchMode = {
    InitPitch,
    InitPitchMode,
    FinishPitchMode,
    PitchKeyProc,
    PitchDraw,
    PatternsGetPalette,
    pitch_help,
    "PITCH MODE",
    VK_F7,
    0
};

/* true when smooth scrolling is active, on by default */
static byte smooth_scroll = TRUE;

/* for speeding up scroll when arrow is held longer */
uint scroll_offset = 1;

Pitch_info pt = {0};

/* flashing cursor constants */
#define CURSOR_INTERVAL 100
#define CURSOR_BASE_COLOR 52
#define MAX_CURSOR_FLASH_COLORS 8

/* scrolling limits */
/* turned to variable with DirectInput introduction */
static byte MAX_SCROLL_LINES;
#define PAGE_SCROLL_LINES 100

static bool SavePitch(uint pitch_no, uint pitch_type, bool export);
static void DrawCursor(char *where, uint pitch, uint x, uint y, uint color);
static void CursorFlashOn();
static void CursorFlashOff();
static void CALLBACK CursorFlashCallBack(HWND hWnd, uint msg, uint idEvent,
                                         uint time);
static void InsertPitch(uint pitch_no);

/* colors for pitch types */
const uchar pat_cols[MAX_PITCH_TYPES][COLOR_TABLE_SIZE] = {
    {72, 72, 48, 64, 72, 48, 56, 72, 48, 94, 94, 80, 77, 77, 66, 31, 31, 26,
     45, 45, 39, 68, 59, 43, 80, 78, 69},
    {56, 40, 0, 48, 40, 0, 40, 40, 0, 100, 93, 83, 88, 61, 0, 34, 22, 0, 47,
     29, 0, 42, 30, 4, 92, 78, 61},
    {24, 72, 0, 56, 72, 0, 24, 72, 0, 92, 97, 80, 66, 87, 24, 30, 45, 0, 36,
     55, 0, 51, 62, 0, 90, 91, 75},
    {24, 56, 0, 56, 56, 0, 24, 56, 0, 91, 97, 76, 43, 75, 18, 23, 35, 0, 30,
     45, 0, 47, 45, 0, 82, 82, 64},
    {56, 72, 0, 48, 72, 0, 72, 72, 0, 90, 96, 76, 64, 85, 23, 30, 45, 0, 37,
     55, 0, 62, 64, 1, 96, 92, 68},
    {72, 72, 0, 64, 72, 0, 56, 72, 0, 89, 92, 75, 67, 89, 24, 30, 45, 0, 36,
     55, 0, 67, 60, 0, 94, 82, 69},
    {72, 56, 0, 64, 56, 0, 56, 56, 0, 100, 93, 74, 90, 69, 0, 39, 30, 0, 52,
     39, 0, 40, 50, 0, 88, 77, 56},
};


/* InitPitch

   Dummy function. Pitch initialization is taken care by pattern mode.
*/
bool InitPitch()
{
    return TRUE;
}


/* InitPitchMode

   Called every time when switching to pitch mode.
*/
void InitPitchMode(uint old_mode)
{
    SetPitchPalette(pt.pitch_type);
    if (smooth_scroll) {
        MAX_SCROLL_LINES = 5;
        RegisterSWOSProc(PitchSmoothScroll);
    } else
        MAX_SCROLL_LINES = 15;
}


/* FinishPitchMode

   Called every time when switching from pitch mode.
*/
void FinishPitchMode()
{
    RegisterSWOSProc(NULL);
}


/* PitchKeyProc

   wParam - virtual key code
   lParam - key data

   Handle keys for pitch mode.
*/
bool PitchKeyProc(uint code, uint data)
{
    /* if smooth scroll is on, we'll handle arrows through it, other keys
       normally; lParam == -1 is signal that call is from our code */
    switch (code) {
    case VK_RIGHT:
    case VK_LEFT:
    case VK_UP:
    case VK_DOWN:
        if (smooth_scroll && data != -1 && !pt.edit_mode)
            return FALSE;
    }
    switch (code) {
    case VK_SPACE:
        pt.cur_pitch++;
        pt.cur_pitch = min(pt.cur_pitch, MAX_PITCH - 1);
        break;
    case VK_HOME:
        pt.x = pt.y = 0;
        if (pt.edit_mode)
            pt.curx = pt.cury = 0;
        break;
    case VK_END:
        pt.x = PITCH_W - WIDTH;
        pt.y = PITCH_H - HEIGHT;
        if (pt.edit_mode) {
            pt.curx = WIDTH - 16;
            pt.cury = HEIGHT - 8;
        }
        break;
    case VK_BACK:
        pt.cur_pitch--;
        pt.cur_pitch = max(pt.cur_pitch, 0);
        break;
    case VK_LEFT:
        if (!pt.edit_mode) {
            pt.x -= ++scroll_offset;
            scroll_offset = min(MAX_SCROLL_LINES, scroll_offset);
            pt.x = max(pt.x, 0);
        } else {
            pt.curx -= 16;
            if (pt.curx < 0) {
                pt.x -= 16;
                pt.x = max(pt.x, 0);
                pt.curx = 0;
            }
        }
        break;
    case VK_RIGHT:
        if (!pt.edit_mode) {
            pt.x += ++scroll_offset;
            scroll_offset = min(MAX_SCROLL_LINES, scroll_offset);
            pt.x = min(pt.x, PITCH_W - WIDTH);
        } else {
            pt.curx += 16;
            pt.curx = min(pt.curx, PITCH_W - 16 - 1);
            if (pt.curx >= WIDTH) {
                pt.x += 16;
                pt.x = min(pt.x, PITCH_W - WIDTH);
                pt.curx -= 16;
            }
        }
        break;
    case VK_UP:
        if (!pt.edit_mode) {
            pt.y -= ++scroll_offset;
            scroll_offset = min(MAX_SCROLL_LINES, scroll_offset);
            pt.y = max(pt.y, 0);
        } else {
            if (GetAsyncKeyState(VK_CONTROL) & 1 << 31) {
                uint x, y, patindex;
                x = (pt.x + pt.curx) / 16;
                y = (pt.y + pt.cury) / 16;
                patindex = S + 42 * y + x;
                if ((patterns[pt.cur_pitch].ptrs[patindex] -
                    (uint)patterns[pt.cur_pitch].data) / 256 <
                    patterns[pt.cur_pitch].maxpatterns - 1)
                {
                    (char*)patterns[pt.cur_pitch].ptrs[patindex] += 256;
                    patterns[pt.cur_pitch].changed = pt.changed = TRUE;
                    g.changed = TRUE;
                }
                pt.curtile++;
            } else {
                pt.cury -= 16;
                if (pt.cury < 0) {
                    pt.y -= 16;
                    pt.y = max(pt.y, 0);
                    pt.cury = 0;
                }
            }
        }
        break;
    case VK_DOWN:
        if (!pt.edit_mode) {
            pt.y += ++scroll_offset;
            scroll_offset = min(MAX_SCROLL_LINES, scroll_offset);
            pt.y = min(pt.y, PITCH_H - HEIGHT - 1);
        } else {
            if (GetAsyncKeyState(VK_CONTROL) & 1 << 31) {
                uint x, y, patindex;
                x = (pt.x + pt.curx) / 16;
                y = (pt.y + pt.cury) / 16;
                patindex = S + 42 * y + x;
                if (patterns[pt.cur_pitch].ptrs[patindex] >
                    (uint)patterns[pt.cur_pitch].data)
                {
                    (char*)patterns[pt.cur_pitch].ptrs[patindex] -= 256;
                    patterns[pt.cur_pitch].changed = pt.changed = TRUE;
                    g.changed = TRUE;
                }
                pt.curtile++;
            } else {
                pt.cury += 16;
                pt.cury = min(pt.cury, PITCH_H - 16 - 1);
                if (pt.cury >= HEIGHT) {
                    pt.y += 16;
                    pt.y = min(pt.y, PITCH_H - HEIGHT - 1);
                    pt.cury -= 16;
                }
            }
        }
        break;
    case VK_NEXT:
        pt.y += PAGE_SCROLL_LINES;
        pt.y = min(pt.y, PITCH_H - HEIGHT);
        if (pt.edit_mode) {
            pt.y = pt.y & ~15;
            pt.cury = HEIGHT - 8;
        }
        break;
    case VK_PRIOR:
        pt.y -= PAGE_SCROLL_LINES;
        pt.y = max(pt.y, 0);
        if (pt.edit_mode) {
            pt.y = pt.y & ~15;
            pt.cury = 0;
        }
        break;
    case VK_ADD:
        pt.pitch_type++;
        pt.pitch_type = min(pt.pitch_type, MAX_PITCH_TYPES - 1);
        SetPitchPalette(pt.pitch_type);
        break;
    case VK_SUBTRACT:
        pt.pitch_type--;
        pt.pitch_type = max(pt.pitch_type, 0);
        SetPitchPalette(pt.pitch_type);
        break;
    case VK_F2:
        if (!SavePitch(pt.cur_pitch, pt.pitch_type,
            GetAsyncKeyState(VK_SHIFT)))
            PrintWarning("Save failed", WARNING_INTERVAL, ALIGN_CENTER);
        break;
    case VK_INSERT:
        InsertPitch(pt.cur_pitch);
        pt.curtile++;
        break;
    case 'E':
        if (GetAsyncKeyState(VK_CONTROL) & 1 << 31) {
            if (pt.edit_mode ^= 1) {
                pt.x &= ~15;
                pt.y &= ~15;
                pt.curx = pt.cury = 0;
                CursorFlashOn();
            } else {
                CursorFlashOff();
            }
            pt.curtile++;
            MessageBeep(MB_OK);
        }
        break;
    case 'N':
        if (GetAsyncKeyState(VK_CONTROL) & 1 << 31) {
            pt.numbers ^= 1;
            pt.curtile++;
        }
        break;
    default:
        return FALSE;
    }
    return TRUE;
}


/* PitchDraw

   pbits  - pointer to bitmap bits
   pitch  - distance between lines

   Draw routine for pitch mode.
*/
static byte *PitchDraw(byte *pbits, const uint pitch)
{
    char buf[256];
    DrawPitch(pbits, pt.x, pt.y, pitch, pt.cur_pitch, pt.edit_mode,
              pt.numbers);
    wsprintf(buf, "PITCH %d - %s%s", pt.cur_pitch + 1,
             pitch_types[pt.pitch_type], pt.edit_mode ? " (edit mode)" : "");
    PrintString(buf, 0, 0, pbits, pitch, TRUE, -1, NO_ALIGNMENT);
    return pbits;
}


/* DrawPitch

   where      - ptr to memory to draw pitch to
   x          - x coordinate
   y          - y    -||-
   pitch      - distance between lines
   pitch_type - starting pattern number
   grid       - draw grid and cursor if set
   numbers    - draw pattern numbers if set

   Draws pitch at coordinates x and y to where. Uses pitch_type to see if
   drawing is really needed, by comparing it to old_pitch_type. Draws pattern
   numbers if numbers is set. The algorithm isn't very efficient, but it's
   simple. Since the tile screen is wider and taller than virtual screen by
   at least one and a half of pattern, there is no need to clip the cursor -
   it will always be inside the tile screen.
*/
void DrawPitch(char *where, uint x, uint y, uint pitch, uint pitch_type,
               bool grid, bool numbers)
{
    static uint old_pitch_type = 1;
    uint i, j, patindex, ofsx, ofsy, pat, from;

    patindex = y / 16 * 42 + x / 16;
    ofsx = x % 16;
    ofsy = y % 16;

    if (old_pitch_type != pitch_type || pt.curtile != patindex) {
        for (i = 0; i < 14; i++) {
            for (j = 0; j < 21; j++) {
                pat = S + patindex + 42 * i + j;
                from = patterns[pitch_type].ptrs[pat];
                if (pat < 2310) {
                    CopyPattern((char*)from, pt.tilescr + 16 * 16 * 21 * i +
                                16 * j, 16, 16, 16 * 21);
                    if (grid) {
                        VerLine(pt.tilescr, 16 * 21, j * 16, i * 16,
                                14 * 16 - 1, 254);
                    }
                    if (numbers) {
                        PrintSmallNumber((patterns[pitch_type].ptrs[pat] -
                                         (uint)patterns[pitch_type].data) /
                                         256, 1, 1, pt.tilescr + 16 * 16 * 21 *
                                         i + 16 * j, 16 * 21);
                    }
                }
            }
            if (grid)
                HorLine(pt.tilescr, 16 * 21, 0, 21 * 16, i * 16, 254);
        }
        pt.curtile = patindex;
        old_pitch_type = pitch_type;
    }

    if (grid && pt.curx + 17 < 16 * 21 && pt.cury + 17 < 14 * 16) {
        DrawCursor(pt.tilescr, 16 * 21, pt.curx, pt.cury,
                   CURSOR_BASE_COLOR + pt.cur_color);
    }

    for (i = 0; i < HEIGHT; i++) {
        memcpy(where + i * pitch, pt.tilescr + (i + ofsy) * 16 * 21 + ofsx,
               WIDTH);
    }
}


/* SavePitch

   pitch_no   - number of pitch to save
   pitch_type - type of pitch to save (determines palette)
   export     - if true, we are saving this bitmap with extra row that
                represents animated patterns

   Saves pitch with pitch_no and type pitch_type to bitmap. Name of bitmap is
   in format: pitch<number of pitch>-<pitch type (normal, frozen, etc.)>.bmp.
*/
bool SavePitch(uint pitch_no, uint pitch_type, bool export)
{
    char buf[128], buf2[128], *data;
    uint i, j;
    HANDLE hfile;
    RGBQUAD colors[256];
    BITMAPFILEHEADER bmfh;
    BITMAPINFOHEADER bmih;

    WriteToLog(("SavePitch(): Saving pitch no. %d, pitch type %s",
                pitch_no + 1, pitch_types[pitch_type]));

    if (!(data = omalloc(PITCH_W * PITCH_H)))
        return FALSE;

    wsprintf(buf, "pitch%d-%s.bmp", pitch_no + 1, pitch_types[pitch_type]);

    FillBitmapInfo(&bmfh, &bmih, 256, PITCH_W, PITCH_H);

    for (i = 0; i < 256; i++) {
        colors[i].rgbRed = pt.pal[3 * i];
        colors[i].rgbGreen = pt.pal[3 * i + 1];
        colors[i].rgbBlue = pt.pal[3 * i + 2];
        colors[i].rgbReserved = 0;
    }

    for (i = 0; i < 53; i++) {
        for (j = 0; j < 42; j++) {
            uint from = patterns[pt.cur_pitch].ptrs[S + 42 * i + j];
            CopyPattern((char*)from, data + 16 * 16 * 42 * i + 16 * j,
                        16, 16, PITCH_W);
        }
    }

    for (i = 0; i < PITCH_H / 2; i++) {
        char line[PITCH_W];
        memcpy(line, data + PITCH_W * i, PITCH_W);
        memcpy(data + PITCH_W * i, data + PITCH_W * (PITCH_H - 1 - i),PITCH_W);
        memcpy(data + PITCH_W * (PITCH_H - 1 - i), line, PITCH_W);
    }

    if ((hfile = FCreate(buf, FF_WRITE)) == ERR_HANDLE) {
        xfree(data);
        return FALSE;
    }

    do {
        if (!WriteFile(hfile, &bmfh, sizeof(bmfh), &i, 0))
            break;
        if (!WriteFile(hfile, &bmih, sizeof(bmih), &i, 0))
            break;
        if (!WriteFile(hfile, colors, sizeof(colors), &i, 0))
            break;
        if (!WriteFile(hfile, data, PITCH_W * PITCH_H, &i, 0))
            break;

        wsprintf(buf2, "Saved %s OK", buf);
        PrintWarning(buf2, WARNING_INTERVAL, ALIGN_CENTER);

        FClose(hfile);
        xfree(data);

        return TRUE;
    } while (FALSE);

    FClose(hfile);
    xfree(data);
    return FALSE;
}


/* SetPitchPalette

   pitch_type - type of palette

   Sets pitch palette to specified type using pat_cols.
*/
void SetPitchPalette(uint pitch_type)
{
    uint i;
    /* indices of colors that need to be changed with pitch type */
    static uchar where[] = {0, 7, 9, 78, 79, 80, 81, 106, 107};

    WriteToLog(("SetPitchPalette(): Switching to pitch type %s palette",
               pitch_types[pt.pitch_type]));

    /* copy corresponding colors from pat_cols */
    for (i = 0; i < sizeof(where); i++) {
        pt.pal[3 * where[i]] = (pat_cols[pitch_type][3 * i] & ~1) << 1;
        pt.pal[3 * where[i] + 1] = (pat_cols[pitch_type][3 * i + 1] & ~1) << 1;
        pt.pal[3 * where[i] + 2] = (pat_cols[pitch_type][3 * i + 2] & ~1) << 1;
    }

    SetPalette(pt.pal, &g.pbits, TRUE);
}


static bool timer = FALSE;

/* CursorFlashOn

   Starts cursor flashing. Turns on cursor timer.
*/
void CursorFlashOn()
{
    if (timer)
        KillTimer(g.hWnd, PITCH_TIMER_ID);
    SetTimer(g.hWnd, PITCH_TIMER_ID, CURSOR_INTERVAL,
             (TIMERPROC)CursorFlashCallBack);
    timer = TRUE;
}


/* CursorFlahsOff

   Ends cursor flashing. Turns off cursor timer.
*/
void CursorFlashOff()
{
    KillTimer(g.hWnd, PITCH_TIMER_ID);
    timer = FALSE;
    UpdateScreen();
}


/* CursorFlashCallBack

   hWnd    - handle of window associated with timer
   msg     - WM_TIMER message
   idEvent - timer's identifier
   time    - number of miliseconds since Windows has started

   Parameters are ignored. Cycles one cursor color, and redraws pitch.
*/
void CALLBACK CursorFlashCallBack(HWND hWnd, uint msg, uint idEvent, uint time)
{
    pt.cur_color++;
    pt.cur_color %= MAX_CURSOR_FLASH_COLORS;
    pt.curtile++;
    UpdateScreen();
}


/* DrawCursor

   where - ptr to memory to draw cursor
   pitch - distance between lines
   x     - x coordinate
   y     - y    -||-
   color - cusor color

   Draws cursor - two lines thick rectangle 17 x 17, in specified color.
*/
void DrawCursor(char *where, uint pitch, uint x, uint y, uint color)
{
    HorLine(where, pitch, x, x + 16, y, color);
    HorLine(where, pitch, x, x + 16, y + 1, color);
    HorLine(where, pitch, x, x + 16, y + 16, color);
    HorLine(where, pitch, x, x + 16, y + 16 - 1, color);
    VerLine(where, pitch, x, y, y + 16, color);
    VerLine(where, pitch, x + 1, y, y + 16, color);
    VerLine(where, pitch, x + 16, y, y + 16, color);
    VerLine(where, pitch, x + 16 - 1, y, y + 16, color);
}


/* InsertPitch

   pitch_no - pitch number to replace

   Replaces pitch with specified number with pitch read from bitmap.
*/
void InsertPitch(uint pitch_no)
{
    HANDLE hfile;
    static char pitch_fname[] = "pitchx.bmp";
    char buf[128], *pitch;
    char data[42 * 53][256], (*d)[256] = data, *tmp, line[42 * 16];
    uint where[53][42] = {0}, sums[53 * 42];
    int i, j, k, l, ok = FALSE, cur_pattern = -1;
    BITMAPFILEHEADER bmfh;
    BITMAPINFOHEADER bmih;

    if (pitch_no > 5)
        return;

    pitch_fname[5] = pitch_no + '1';

    WriteToLog(("InsertPitch(): Inserting %s...", pitch_fname));

    if ((hfile = FOpen(pitch_fname, FF_READ | FF_SHARE_READ)) == ERR_HANDLE) {
        wsprintf(buf, "%s not found.", pitch_fname);
        PrintWarning(buf, WARNING_INTERVAL, ALIGN_CENTER);
        return;
    }

    do {
        /* variables explanation:
           data        - unique patterns stack
           cur_pattern - patterns stack pointer
           sums        - sums of patterns in stack (stack of sums)
           where       - indices of patterns for pitch
           pitch       - pitch pixels from bitmap
           d           - current pattern pointer

           Create index and data files from bitmap. Data file will contain only
           unique patterns, and every duplicate pattern will have same index in
           index file.
        */

        /* allocate memory for pitch and read pixels - memory must be
           allocated from heap, because there's not enough stack for alloca  */
        pitch = omalloc(PITCH_W * PITCH_H);
        if (!pitch)
            break;

        if (!ReadFile(hfile, &bmfh, sizeof(bmfh), &i, 0) || i != sizeof(bmfh))
            break;
        if (!ReadFile(hfile, &bmih, sizeof(bmih), &i, 0) || i != sizeof(bmih))
            break;
        if (bmfh.bfType != 'MB')
            break;

        /* dimensions must be PITCH_W x PITCH_H and must be no compression */
        if (bmih.biWidth != PITCH_W || bmih.biHeight != PITCH_H)
            break;
        if (bmih.biBitCount != 8 || bmih.biCompression != BI_RGB)
            break;

        if (!SetFilePointer(hfile, bmfh.bfOffBits, 0, FILE_BEGIN))
            break;

        if (!ReadFile(hfile, pitch, PITCH_W * PITCH_H, &i, 0))
            break;
        if (i != PITCH_W * PITCH_H)
            break;

        /* turn around bitmap pixels */
        for (i = 0; i < PITCH_H / 2; i++) {
            memcpy(line, (char*)pitch + i * PITCH_W, PITCH_W);
            memcpy((char*)pitch + i * PITCH_W, (char*)pitch + (PITCH_H - i - 1)
                   * PITCH_W, PITCH_W);
            memcpy((char*)pitch + PITCH_W * (PITCH_H - i - 1), line, PITCH_W);
        }

        /* if this is not training pitch, insert blank pattern with index zero,
           so that subsequent patterns will start with index 1 (for animated
           patterns) */
        if (pitch_no != 5) {
            memset(d, 0, 256);
            d++; cur_pattern++;
            sums[0] = 0;
        }

        /* do for every 16 x 16 pattern... */
        for (i = 0; i < 53; i++) {
            for (j = 0; j < 42; j++) {
                uint match = FALSE, cur_sum = 0;

                /* calculate sum for current pattern */
                for (k = 0; k < 16; k++) {
                    for (l = 0; l < 16; l++) {
                        cur_sum += *(pitch + PITCH_W * i * 16 + j * 16 + k *
                                     PITCH_W + l);
                    }
                }

                /* see if we already had that pattern, and set match if so */
                for (k = cur_pattern; k >= 0; k--) {
                    if (sums[k] == cur_sum) {
                        for (l = 0; l < 16; l++) {
                            char *where = &data[k][l * 16];
                            char *from = pitch + PITCH_W * i * 16 + j * 16 +
                                         PITCH_W * l;
                            if (memcmp(where, from, 16))
                                break;
                        }
                        if (l == 16) {
                            match = TRUE;
                            break;
                        }
                    }
                }

                /* if there is a match, just write pattern index, otherwise
                   also copy pattern to stack and bump paterns stack pointer */
                if (match) {
                    where[i][j] = k;
                } else {
                    for (k = 0; k < 16; k++) {
                        char *where = (char*)d + k * 16;
                        memcpy(where, pitch + i * PITCH_W * 16 + j * 16 +
                               PITCH_W * k, 16);
                    }
                    where[i][j] = ++cur_pattern;
                    sums[cur_pattern] = cur_sum;
                    d++;
                }
                /* training pitch doesn't have animated patterns */
                if (pitch_no != 5 && cur_pattern > 0 && cur_pattern < 25 &&
                    cur_pattern & 1) {
                    /* pattern number is in range 1..24, and is odd, make it a
                       copy of previous; this pattern won't be in index */
                    for (k = 0; k < 16; k++) {
                        char *where = (char*)d + k * 16;
                        memcpy(where, pitch + i * PITCH_W * 16 + j * 16 +
                               PITCH_W * k, 16);
                    }
                    /* don't match this pattern, match previous for indices */
                    sums[++cur_pattern] = cur_sum + 1;
                    d++;
                }
            }
        }

        /* increase cur_pattern - it is zero based index */
        tmp = (char*)omalloc(256 * ++cur_pattern);
        if (!tmp)
            break;
        xfree(patterns[pitch_no].data);
        memcpy(tmp, data, cur_pattern * 256);

        for (i = 0; i < S; i++) {
            (patterns[pitch_no].ptrs[i])-= (uint)patterns[pitch_no].data;
            if (patterns[pitch_no].ptrs[i] / 256 >= (uint)cur_pattern)
                patterns[pitch_no].ptrs[i] = (cur_pattern - 1) * 256;
            patterns[pitch_no].ptrs[i] += (uint)tmp;
        }

        for (i = 53 * 42; i < patterns[pitch_no].num_ptrs; i++) {
            patterns[pitch_no].ptrs[i] -= (uint)patterns[pitch_no].data;
            if (patterns[pitch_no].ptrs[i] / 256 >= (uint)cur_pattern)
                patterns[pitch_no].ptrs[i] = (cur_pattern - 1) * 256;
            patterns[pitch_no].ptrs[i] += (uint)tmp;
        }

        patterns[pitch_no].data = (uint*)tmp;

        for (i = 0; i < 53; i++)
            for (j = 0; j < 42; j++)
                (char*)patterns[pitch_no].ptrs[S + 42 * i + j] = where[i][j] *
                                                                 256 + tmp;
        patterns[pitch_no].maxpatterns = cur_pattern;
        patterns[pitch_no].changed = pt.changed = g.changed = TRUE;

        ok = TRUE;
    } while (FALSE);

    if (!ok)
        PrintWarning("Error inserting pitch", WARNING_INTERVAL, ALIGN_CENTER);
    else {
        uint interval = WARNING_INTERVAL;
        if (cur_pattern <= SWOS_PATTERNS_LIMIT) {
            wsprintf(buf, "Pitch replaced with %s OK.", pitch_fname);
        } else {
            wsprintf(buf, "To many unique patterns: %d\n"
                          "SWOS can handle only %d",
                          cur_pattern, SWOS_PATTERNS_LIMIT);
            interval = 4000;
        }
        PrintWarning(buf, interval, ALIGN_CENTER);
    }

    if (pitch)
        xfree(pitch);
    FClose(hfile);
}


void PitchSmoothScroll()
{
    char keys[256];
    int redraw;

    /* edit mode requires carefulness */
    if (pt.edit_mode)
        return;

    if (g.dinput) {
        if (!DIGetKbdState(keys)) {
            /* this is normal if we lose focus */
            if (g.hWnd != GetActiveWindow())
                return;
            /* ach... some ghastly error with DirectInput; be done with it */
            FinishDirectInput();
            g.dinput = FALSE;
            return;
        }
    } else {
        if (!GetKeyboardState(keys)) {
            RegisterSWOSProc(NULL);
            smooth_scroll = FALSE;
            return;
        }
    }
    redraw = 0;
    /* we're only interested in arrows; other keys can get too fast... */
    if (keys[g.dinput ? DIK_RIGHT : VK_RIGHT] & 0x80)
        redraw |= PitchKeyProc(VK_RIGHT, -1);
    if (keys[g.dinput ? DIK_LEFT : VK_LEFT] & 0x80)
        redraw |= PitchKeyProc(VK_LEFT, -1);
    if (keys[g.dinput ? DIK_UP : VK_UP] & 0x80)
        redraw |= PitchKeyProc(VK_UP, -1);
    if (keys[g.dinput ? DIK_DOWN : VK_DOWN] & 0x80)
        redraw |= PitchKeyProc(VK_DOWN, -1);
    if (redraw)
        UpdateScreen();
}