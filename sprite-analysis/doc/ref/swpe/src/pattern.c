#include "global.h"
#include "debug.h"
#include "pattern.h"
#include "pitch.h"
#include "printstr.h"
#include "draw.h"
#include "util.h"

static bool InitPatterns();
static void InitPatternMode(uint old_mode);
static void FinishPatternMode();
static bool PatternsKeyProc(uint code, uint data);
static byte *PatternsDraw(byte *pbits, const uint pitch);
static bool MovePattern(uint new_pat);
static bool GotoPattern(uint new_pat);

extern uchar gamepal[768];
extern Pitch_info pt;

static schar zoomf = 1; /* zoom factor */

/* help for pattern mode */
static char patterns_help[] = {
    "arrows right/left\t- next/previous pitch\n"
    "arrows up/down\t\t- next/previous pattern\n"
    "home/end\t\t\t- first/last pattern\n"
    "page up/down\t\t- \r10 patterns forward/\nbackward\n"
    "space/backspace\t\t- change pitch type\n"
    "F2\t\t\t\t\t- save pattern to bitmap\n"
    "g\t\t\t\t\t- go to pattern\n"
    "c\t\t\t\t\t- change pattern number\n"
    "delete\t\t\t\t- delete pattern\n"
    "insert\t\t\t\t- \rreplace current\n\rpattern with\n\rcorresponding\n"
    "bitmap"
};

const Mode PatternMode = {
    InitPatterns,
    InitPatternMode,
    Empty,
    PatternsKeyProc,
    PatternsDraw,
    PatternsGetPalette,
    patterns_help,
    "PATTERN MODE",
    VK_F8,
    0
};

Patterns_info pat = {0};
Pattern *patterns;       /* information about patterns in every pitch        */

static void InsertPattern(uint pitch_no, uint pattern_no);
static bool SavePattern(uint pitch_no, uint pattern_no);
static bool YNPromptKeyProc(WPARAM wParam, LPARAM lParam);
static void DeleteCurrentPattern();

/* strings for pitch types */
char *pitch_types[] = {
    "frozen",
    "muddy",
    "wet",
    "soft",
    "normal",
    "dry",
    "hard"
};


/* shared by InitPatterns() and SavePattern() */
static char patname[] = "pitchx.dat";

/* InitPatterns

   Read everything needed to display patterns into memory. Also check second
   hash on copyright string.
*/
bool InitPatterns()
{
    int i, j;
    uint h;
    uchar buf[256], *p;

    patterns = xmalloc(MAX_PITCH * sizeof(Pattern));
    for (i = 0; i < MAX_PITCH; i++) {
        HANDLE hfile;
        uint fsize, tmp;
        patname[5] = i + 1 + '0';
        strcpy(&patname[7], "dat");
        if ((hfile = FOpen(patname, FF_READ | FF_SHARE_READ)) == ERR_HANDLE) {
            wsprintf(buf, "Can't open %s", patname);
            return SetErrorMsg(buf), FALSE;
        }

        fsize = GetFileSize(hfile, 0);
        patterns[i].num_ptrs = fsize / 4;
        patterns[i].ptrs = xmalloc(fsize);

        if (!ReadFile(hfile, patterns[i].ptrs, fsize, &tmp, 0) ||
            tmp != fsize) {
            wsprintf(buf, "Can't read file %s", patname);
            return SetErrorMsg(buf), FALSE;
        }

        FClose(hfile);
        strcpy(&patname[7], "blk");

        if ((hfile = FOpen(patname, FF_READ | FF_SHARE_READ)) == ERR_HANDLE) {
            wsprintf(buf, "Can't open %s", patname);
            return SetErrorMsg(buf), FALSE;
        }

        fsize = GetFileSize(hfile, 0);
        patterns[i].maxpatterns = fsize / 256;
        patterns[i].data = xmalloc(fsize);

        if (!ReadFile(hfile, patterns[i].data, fsize, &tmp, 0)) {
            wsprintf(buf, "Can't read file %s", patname);
            return SetErrorMsg(buf), FALSE;
        }
        FClose(hfile);
    }

    for (i = 0; i < MAX_PITCH; i++)
        for (j = 0; j < patterns[i].num_ptrs; j++)
            (uint)patterns[i].ptrs[j] += (uint)patterns[i].data;

    /* decrypt second pass - multiply */
    for (p = acopyright; p < acopyright + COPYRIGHT_LEN; p++)
        *p *= 61;

    pt.pal = xmalloc(sizeof(gamepal));
    memcpy(pt.pal, &gamepal, sizeof(gamepal));
    pt.tilescr = xmalloc(16 * 21 * 14 * 16);
    pt.curtile = 0;

    /* check HASH2 */
    for (p = acopyright, i = h = 0; i < COPYRIGHT_LEN; i++, p++) {
        h += *p * i * i;
    }

#ifdef DEBUG
    if (h != HASH2)
        SetErrorMsg("HASH2 mismatch, check COPYRIGHT_LEN");
#endif
    return h == HASH2;
}


/* InitPatternsMode

   Called every time when switching to pattern mode.
*/
void InitPatternMode(uint old_mode)
{
    SetPitchPalette(pt.pitch_type);
}


void CopyPattern(char *from, char *where, uint width, uint height, uint pitch)
{
    for (; height--; where += pitch, from += 16)
        memcpy(where, from, width);
}

void DrawPattern(char *where, uint pitch)
{
    char *from;
    pat.cur_pitch = min(pat.cur_pitch, MAX_PITCH - 1);
    pat.cur_pitch = max(pat.cur_pitch, 0);
    pat.cur_pattern = max(pat.cur_pattern, 0);
    pat.cur_pattern = min((uint)pat.cur_pattern,
                          patterns[pat.cur_pitch].maxpatterns - 1);
    from = (char*)patterns[pat.cur_pitch].data + 256 * pat.cur_pattern;
    CopyPattern(from, where + (HEIGHT / 2 - 8) * pitch + WIDTH / 2 - 8, 16, 16,
                pitch);
}


/* PatternsKeyProc

   code - virtual key code
   data - key data

   Handle keys for patterns mode.
*/
bool PatternsKeyProc(uint code, uint data)
{
    switch (code) {
    case VK_RIGHT:
        pat.cur_pitch++;
        break;
    case VK_HOME:
        pat.cur_pattern = 0;
        break;
    case VK_END:
        pat.cur_pattern = patterns[pat.cur_pitch].maxpatterns;
        break;
    case VK_LEFT:
        pat.cur_pitch--;
        break;
    case VK_DOWN:
        pat.cur_pattern++;
        break;
    case VK_UP:
        pat.cur_pattern--;
        break;
    case VK_NEXT:
        pat.cur_pattern += 10;
        break;
    case VK_PRIOR:
        pat.cur_pattern -= 10;
        break;
    case VK_ADD:
        zoomf++;
        zoomf = min(zoomf, MAX_ZOOM);
        break;
    case VK_SUBTRACT:
        zoomf--;
        zoomf = max(1, zoomf);
        break;
    case VK_SPACE:
        pt.pitch_type++;
        pt.pitch_type = min(pt.pitch_type, MAX_PITCH_TYPES - 1);
        SetPitchPalette(pt.pitch_type);
        break;
    case VK_BACK:
        pt.pitch_type--;
        pt.pitch_type = max(pt.pitch_type, 0);
        SetPitchPalette(pt.pitch_type);
        break;
    case VK_F2:
        if (!SavePattern(pat.cur_pitch, pat.cur_pattern))
            PrintWarning("Save failed", WARNING_INTERVAL, ALIGN_CENTER);
        break;
    case VK_INSERT:
        InsertPattern(pat.cur_pitch, pat.cur_pattern);
        break;
    case VK_DELETE:
        YNPrompt("Delete pattern", DeleteCurrentPattern);
        break;
    case 'C':
        InputNumber("Change pattern number to: ", 3, MovePattern);
        break;
    case 'G':
        InputNumber("Go to pattern: ", 3, GotoPattern);
        break;
    default:
        return FALSE;
    }
    return TRUE;
}


/* PatternsDraw

   pbits  - pointer to bitmap bits
   pitch  - distance between lines

   Draw routine for pattern mode.
*/
static byte *PatternsDraw(byte *pbits, const uint pitch)
{
    int i;
    char buf[256];
    for (i = 0; i < HEIGHT; i++)
        memset(pbits + i * pitch, 3, WIDTH);
    DrawPattern(pbits, pitch);
    Zoom(pbits, zoomf, pitch);
    wsprintf(buf, "PITCH %d - PATTERN %d", pat.cur_pitch + 1,
             pat.cur_pattern);
    PrintString(buf, 0, 0, pbits, pitch, TRUE, -1, NO_ALIGNMENT);
    return pbits;
}


/* PatternsGetPalette

   Returns valid palette for pattern mode, and is also shared by pitch mode.
*/
byte *PatternsGetPalette()
{
    return pt.pal;
}

bool SavePattern(uint pitch_no, uint pattern_no)
{
    char buf[128], buf2[128], *data, pbits[16][16];
    uint i;
    RGBQUAD colors[256];
    BITMAPFILEHEADER bmfh;
    BITMAPINFOHEADER bmih;
    HANDLE hfile;

    WriteToLog(("SavePattern(): Saving pattern %d of pitch no. %d...",
                pattern_no, pitch_no + 1));

    wsprintf(buf, "pt%d-%d.bmp", pitch_no + 1, pattern_no);

    data = (char*)patterns[pitch_no].data + 256 * pattern_no;

    FillBitmapInfo(&bmfh, &bmih, 256, 16, 16);

    for (i = 0; i < 256; i++) {
        colors[i].rgbRed = pt.pal[3 * i];
        colors[i].rgbGreen = pt.pal[3 * i + 1];
        colors[i].rgbBlue = pt.pal[3 * i + 2];
        colors[i].rgbReserved = 0;
    }

    for (i = 0; i < 16; i++)
        memcpy(pbits[i], data + 16 * (15 - i), 16);

    if ((hfile = FCreate(buf, FF_WRITE)) == ERR_HANDLE)
        return FALSE;

    do {
        if (!WriteFile(hfile, &bmfh, sizeof(bmfh), &i, 0))
            break;
        if (!WriteFile(hfile, &bmih, sizeof(bmih), &i, 0))
            break;
        if (!WriteFile(hfile, colors, sizeof(colors), &i, 0))
            break;
        if (!WriteFile(hfile, pbits, 16 * 16, &i, 0))
            break;

        wsprintf(buf2, "Saved %s OK", buf);
        PrintWarning(buf2, WARNING_INTERVAL, ALIGN_CENTER);
        FClose(hfile);
        return TRUE;
    } while (FALSE);

    FClose(hfile);
    return FALSE;
}


void InsertPattern(uint pitch_no, uint pattern_no)
{
    char buf[128], buf2[128], *data, pbits[16][16];
    HANDLE hfile;
    BITMAPFILEHEADER bmfh;
    BITMAPINFOHEADER bmih;
    uint i;

    WriteToLog(("InsertPattern(): Replacing pattern %d of pitch no. %d",
                pattern_no, pitch_no + 1));

    wsprintf(buf, "pt%d-%d.bmp", pitch_no + 1, pattern_no);

    data = (char*)patterns[pitch_no].data + 256 * pattern_no;

    hfile = FOpen(buf, FF_READ | FF_SHARE_READ | FF_SEQ_SCAN);
    if (hfile == ERR_HANDLE) {
        wsprintf(buf2, "%s not found.", buf);
        PrintWarning(buf2, WARNING_INTERVAL, ALIGN_CENTER);
        return;
    }


    do {
        if (!ReadFile(hfile, &bmfh, sizeof(bmfh), &i, 0))
            break;
        if (i != sizeof(bmfh))
            break;
        if (!ReadFile(hfile, &bmih, sizeof(bmih), &i, 0))
            break;
        if (i != sizeof(bmih))
            break;

        if (bmfh.bfType != 'MB')
            break;
        if (bmih.biWidth != 16 || bmih.biHeight != 16)
            break;
        if (bmih.biBitCount != 8 || bmih.biCompression != BI_RGB)
            break;

        if (SetFilePointer(hfile, bmfh.bfOffBits, 0, FILE_BEGIN) !=
            bmfh.bfOffBits)
            break;
        if (!ReadFile(hfile, &pbits, sizeof(pbits), &i, 0))
            break;
        if (i != sizeof(pbits))
            break;

        for (i = 0; i < 16; i++)
            memcpy(data + 16 * (15 - i), pbits[i], 16);

        wsprintf(buf2, "Pattern replaced with %s OK", buf);
        pt.curtile++;
        PrintWarning(buf2, WARNING_INTERVAL, ALIGN_CENTER);
        FClose(hfile);

        patterns[pitch_no].changed = pat.changed = g.changed = TRUE;

        return;
    } while (FALSE);

    FClose(hfile);
    wsprintf(buf2, "Error replacing pattern with %s", buf);
    PrintWarning(buf2, WARNING_INTERVAL, ALIGN_CENTER);
}


bool SaveChangesToPatterns()
{
    int i, j;
    HANDLE hfile;

    if (!pat.changed && !pt.changed)
        return TRUE;

    WriteToLog(("SaveChangesToPatterns(): Saving changes to patterns..."));

    for (i = 0; i < MAX_PITCH; i++) {
        if (patterns[i].changed) {
            patname[5] = i + 1 + '0';
            strcpy(&patname[7], "dat");
            if ((hfile = FCreate(patname, FF_WRITE)) == ERR_HANDLE)
                return FALSE;

            for (j = 0; j < patterns[i].num_ptrs; j++)
                (uint)patterns[i].ptrs[j] -= (uint)patterns[i].data;

            if (!WriteFile(hfile, patterns[i].ptrs, patterns[i].num_ptrs * 4,
                &j, 0) || j != patterns[i].num_ptrs * 4)
            {
                for (j = 0; j < patterns[i].num_ptrs; j++)
                    (uint)patterns[i].ptrs[j] += (uint)patterns[i].data;
                FClose(hfile);
                return FALSE;
            }

            FClose(hfile);
            strcpy(&patname[7], "blk");

            if ((hfile = FCreate(patname, FF_WRITE)) == ERR_HANDLE)
                return FALSE;

            if (!WriteFile(hfile, patterns[i].data, patterns[i].maxpatterns *
                256, &j, 0) || (uint)j != patterns[i].maxpatterns * 256) {
                FClose(hfile);
                return FALSE;
            }

            FClose(hfile);
            for (j = 0; j < patterns[i].num_ptrs; j++)
                (uint)patterns[i].ptrs[j] += (uint)patterns[i].data;

            patterns[i].changed = FALSE;
        }
    }
    pat.changed = pt.changed = FALSE;
    return TRUE;
}


/* MovePattern

   new_pat - new number for current pattern

   Swaps current and pattern with number new_pat. Return if input text needs to
   be cleared.
*/
bool MovePattern(uint new_pat)
{
    byte tmp[256]; /* temporary pattern storage */
    uint cur_pat = pat.cur_pattern;
    byte *data = (byte*)patterns[pat.cur_pitch].data;

    if (new_pat > patterns[pat.cur_pitch].maxpatterns - 1) {
        PrintWarning("Pattern number out of range", WARNING_INTERVAL,
                     ALIGN_CENTER);
        return FALSE;
    }

    if (cur_pat == new_pat)
        return TRUE;

    /* swap current and new_pat pattern */
    WriteToLog(("MovePattern(): Swapping pattern %d with pattern %d",
                cur_pat, new_pat));
    memcpy(tmp, data + cur_pat * 256, 256);
    memcpy(data + cur_pat * 256, data + new_pat * 256, 256);
    memcpy(data + new_pat * 256, tmp, 256);

    patterns[pat.cur_pitch].changed = g.changed = pat.changed = TRUE;
    pat.cur_pattern = new_pat;

    return TRUE;
}


/* DeleteCurrentPattern

   Delets current pattern, and shift following patterns by one. In index sets
   referencing cells to pattern zero.
*/
static void DeleteCurrentPattern()
{
    uint cur_pat = pat.cur_pattern, cur_pitch = pat.cur_pitch;
    byte *pat_ptr = (byte*)patterns[cur_pitch].data + 256 * cur_pat;
    int i;

    memcpy(pat_ptr, pat_ptr + 256,
           (patterns[cur_pitch].maxpatterns-- - cur_pat - 1) * 256);
    g.changed = pt.changed = patterns[pat.cur_pitch].changed = TRUE;

    /* see if any cell is referencing this pattern and change it to zero */
    for (i = 0; i < patterns[cur_pitch].num_ptrs; i++) {
        patterns[cur_pitch].ptrs[i] -= (uint)patterns[cur_pitch].data;

        /* anything referencing deleted pattern goes to zero */
        if (patterns[cur_pitch].ptrs[i] / 256 == cur_pat)
            patterns[pat.cur_pitch].ptrs[i] = 0;

        /* following patterns will be shifted */
        if (patterns[cur_pitch].ptrs[i] / 256 > cur_pat)
            patterns[pat.cur_pitch].ptrs[i] -= 256;

        patterns[cur_pitch].ptrs[i] += (uint)patterns[cur_pitch].data;
    }
    /* force refresh */
    pt.curtile++;
}


/* GotoPattern

   new_pat - number of pattern to go to

   Checks if pattern is valid, and if so, shows it.
*/
bool GotoPattern(uint new_pat)
{
    if (new_pat > patterns[pat.cur_pitch].maxpatterns - 1) {
        PrintWarning("Pattern number out of range", WARNING_INTERVAL,
                     ALIGN_CENTER);
        return FALSE;
    }
    pat.cur_pattern = new_pat;
    pt.curtile++;
    return TRUE;
}