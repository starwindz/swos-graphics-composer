#include "global.h"
#include "util.h"
#include "debug.h"
#include "dx.h"

/* int2str

   num - number to convert
   buf - buffer to store string

   Converts number to string. Return pointer to passed buffer.
*/
char *int2str(int num, char *buf)
{
    int i = 0, j, neg = FALSE;

    if (num < 0) {
        neg = TRUE;
        num = -num;
    }

    do {
        buf[i++] = num % 10 + 0x30;
        num /= 10;
    } while (num);

    if (neg)
        buf[i++] = '-';
    buf[i] = 0;

    for (j = 0; j < i / 2; j++) {
        char tmp = buf[j];
        buf[j] = buf[i - j - 1];
        buf[i - j - 1] = tmp;
    }
    return buf;
}


/* str2int

   buf - buffer with number as a string

   Converts string to number and returns it.
*/
int str2int(uchar *buf)
{
    int num = 0;

    while (isdigit(*buf)) {
        num *= 10;
        num += *buf++ - '0';
    }
    return num;
}


/* my_strdup

   src - string to duplicate

   returns: pointer to copy of string src, or empty string if no more memory

   Duplicates string. Memory for copy is allocated from heap.
*/
char *my_strdup(const char *src)
{
    char *p;

    if (p = omalloc(strlen(src) + 1)) {
        strcpy(p, src);
        return p;
    } else
        return "";
}


/* my_strncpy

   dest - ptr to destination string
   src  - ptr to source string
   len  - maximum length to copy

   Copies maximum len characters from src to dest. Dest must be big enough, and
   must not overlap with src.
*/
void my_strncpy(char *dest, const char *src, uint len)
{
    while (len-- && (*dest++ = *src++));
}


/* FillBitmapInfo

   bmfh       - ptr to bitmap file header struct
   bmih       - ptr to bitmap info struct
   num_colors - number of colors in palette
   width      - width of bitmap
   height     - height of bitmap

   Fills bmfh and bmih with all data needed for saving. Works only with 8-bit
   (paletised) bitmaps.
*/
void FillBitmapInfo(BITMAPFILEHEADER *bmfh, BITMAPINFOHEADER *bmih,
                    uint num_colors, uint width, uint height)
{
    uint size = width * height;

    bmfh->bfType = 'MB';
    bmfh->bfSize = sizeof(*bmfh) + sizeof(*bmih) +
                   num_colors * sizeof(RGBQUAD) + size;
    bmfh->bfReserved1 = 0;
    bmfh->bfReserved2 = 0;
    bmfh->bfOffBits = sizeof(*bmfh) + sizeof(*bmih) +
                      num_colors * sizeof(RGBQUAD);
    bmih->biSize = sizeof(*bmih);
    bmih->biWidth = width;
    bmih->biHeight = height;
    bmih->biPlanes = 1;
    bmih->biBitCount = 8;
    bmih->biCompression = BI_RGB;
    bmih->biSizeImage = size;
    bmih->biXPelsPerMeter = 0;
    bmih->biYPelsPerMeter = 0;
    bmih->biClrUsed = num_colors;
    bmih->biClrImportant = num_colors;
}


/* usqrt

   n - number for which to calculate square root

   Returns square root of n. Integer version.
*/
uint usqrt(uint n)
{
    uint s, p;

    for (s = 1, p = 3; s <= n; s += p, p += 2);
    return (p - 3) / 2;
}


/* my_stricmp

   s1 - pointer to first string
   s2 - pointer to second string

   Lexicographicly compares strings case insensitive. Returns an integer less
   than, equal, or greater than zero, indicating that first string is less
   than, equal, or greater than second string.
*/
int my_stricmp(const char *s1, const char *s2)
{
    char ch1, ch2;

    do {
        ch1 = toupper(*s1);
        ch2 = toupper(*s2);
        s1++;
        s2++;
    } while (ch1 && ch1 == ch2);
    return ch1 - ch2;
}


/* Empty

   Empty function when mode doesnt require FinishMode function
*/
void Empty()
{
   return;
}


#ifdef DEBUG
/* memory leak checking debug support */
typedef struct Mem_block {
    void *p;
    int size;
    const char *file;
    int line;
} Mem_block;
static Mem_block blocks[2000];
static int cur_block;
static int track_alloc;
static int total_mem;
static int total_requests;
static int max_memory;
static int max_requests;

/* debug support for open files checking */
typedef struct Open_file {
    HANDLE h;
    const char *fname;
    const char *file;
    int line;
} Open_file;
static Open_file files[500];
static int cur_file;
static int track_files;
static int total_files;
static int max_files;
#endif


/* omalloc

   size - size of requested memory block
   debug only:
   file -> filename that requested memory
   line -  line number of request in file

   This is ordinary malloc routine, returning pointer to memory block of
   consecutive size bytes, or NULL if the request could not be satisfied.
*/
#ifdef DEBUG
void *omalloc_dbg(uint size, const char *file, const int line)
#else
void *omalloc(uint size)
#endif
{
    void *p = GlobalAlloc(GMEM_FIXED, size);
#ifdef DEBUG
    if (track_alloc && p) {
        blocks[cur_block].p = p;
        blocks[cur_block].file = file;
        blocks[cur_block].line = line;
        blocks[cur_block++].size = size;
        total_mem += size;
        total_requests++;
        max_memory = max(max_memory, total_mem);
        max_requests = max(max_requests, total_requests);
    }
#endif
    return p;
}


/* xmalloc

   size - size of requested memory block
   debug only:
   file -> filename that requested memory
   line -  line number of request in file

   Routine behaviour is same as omalloc, except that it will never return NULL
   pointer - in that case, user will be notified of lack of memory and the
   program will be terminated. Will try several times, after waiting certain
   ammount of time, is system can't fulfill the request.
*/
#ifdef DEBUG
void *xmalloc_dbg(uint size, const char *file, const int line)
#else
void *xmalloc(uint size)
#endif
{
    void *p;
    extern Global_info g;
    int i;
    for (i = 0; i < 10; i++) {
        if (p = omalloc(size))
            break;
        Sleep(8 * i);
    }
    if (p) {
        return p;
    } else {
        WriteToLog(("xmalloc(): Memory allocation failure. Terminating "
                    "program."));
        if (g.fscreen) {
            FinishDirectDraw(g.hWnd);
            g.fscreen = FALSE;
        }
        ShowCursor(TRUE);
        g.crashed = TRUE;
        ShowWindow(g.hWnd, SW_HIDE);
        MessageBox(g.hWnd, "Out of memory!", "Error", MB_OK);
#ifdef DEBUG
        DebugBreak();
#endif
        ExitProcess(1);
        return NULL; /* ach... */
    }
}

#ifdef DEBUG
void SetTrackAlloc(bool state)
{
    track_alloc = state;
}

void ShowMemoryAndFilesUsage()
{
    int i;
    char buf[256];
    uint mb_flags;

    if (!total_mem && !total_files)
        return;

    mb_flags = MB_OK | (total_mem | total_files ? MB_ICONERROR : 0);
    wsprintf(buf, "Memory requests left: %d\nMemory not freed: %d bytes\n"
             "Maximum memory: %d bytes\nMaximum requests: %d\n"
             "Files open: %d\nMaximum files open: %d", total_requests,
             total_mem, max_memory, max_requests, total_files, max_files);
    MessageBox(NULL, buf, "Memory/Files report", mb_flags);
    if (total_mem)
        WriteToLog(("*** Memory leak report: ***"));
    for (i = 0; i < cur_block; i++) {
        if (!blocks[i].p)
            continue;
        WriteToLog(("%s(%d): %d bytes [%#x]", blocks[i].file, blocks[i].line,
                    blocks[i].size, blocks[i].p));
    }
    if (total_files)
        WriteToLog(("*** Open files report: ***"));
    for (i = 0; i < cur_file; i++) {
        if (files[i].h == ERR_HANDLE)
            continue;
        WriteToLog(("%s(%d): Open file with handle %#x", files[i].file,
                    files[i].line, files[i].h));
    }
}

void xfree_dbg(void *p, char *file, int line)
{
    int i;
	if (!p)
		return;
    GlobalFree(p);
    if (!track_alloc)
        return;
    for (i = 0; i < cur_block && blocks[i].p != p; i++);
    if (i >= cur_block) {
        WriteToLog(("*** %s(%d): freeing invalid pointer [%#x]",file,line,p));
        return;
    }
    total_requests--;
    total_mem -= blocks[i].size;
    blocks[i].p = NULL;
    blocks[i].size = 0;
    if (i < cur_block - 1)
        return;
    /* compact list */
    do {
        cur_block--;
    } while (i > 0 && !blocks[--i].p);
}
#endif


/* SortNames

   names -> array of char pointers to sort
   n     -  number of strings

   Sort given list of character pointers. Using improved bubble sort algorithm.
*/
void SortNames(char **names, int n)
{
    bool sort_flag;
    int i, last;

    do {
        sort_flag = FALSE;
        for (i = 0, last = n - 1; i < last; i++) {
            if (my_stricmp(names[i], names[i + 1]) > 0) {
                /* interchange strings */
                char *tmp = names[i];
                names[i] = names[i + 1];
                names[i + 1] = tmp;
                /* we did some sorting in this cycle */
                sort_flag = TRUE;
            }
        }
        last--;
    } while (sort_flag);
}


#ifdef DEBUG
static void RecordFile(HANDLE h,const char *fname, const char *file,
                       const int line)
{
    if (track_files && h != ERR_HANDLE) {
        files[cur_file].h = h;
        files[cur_file].fname = fname;
        files[cur_file].file = file;
        files[cur_file++].line = line;
        total_files++;
        max_files = max(max_files, total_files);
    }
}

void SetTrackFiles(bool state)
{
    track_files = state;
}
#endif

static void TranslateFlags(const uint flags, uint *access, uint *share_mode,
                           uint *attribs)
{
    *access = 0;
    if (flags & FF_READ)
        *access |= GENERIC_READ;
    if (flags & FF_WRITE)
        *access |= GENERIC_WRITE;
    *share_mode = 0;
    if (flags & FF_SHARE_READ)
        *share_mode |= FILE_SHARE_READ;
    if (flags & FF_SHARE_WRITE)
        *share_mode |= FILE_SHARE_WRITE;
    *attribs = 0;
    if (flags & FF_SEQ_SCAN)
        *attribs |= FILE_FLAG_SEQUENTIAL_SCAN;
}

#ifdef DEBUG
HANDLE FOpenDbg(const char *fname, const uint flags,
                   const char *file, const int line)
#else
HANDLE FOpen(const char *fname, const uint flags)
#endif
{
    HANDLE h;
    uint access, share_mode, attribs, creation = OPEN_EXISTING;
    TranslateFlags(flags, &access, &share_mode, &attribs);
    if (flags & FF_OPEN_ALWAYS)
        creation = OPEN_ALWAYS;
    h = CreateFile(fname, access, share_mode, NULL, creation, attribs, NULL);
#if DEBUG
    RecordFile(h, fname, file, line);
#endif
    return h;
}


/* FCreate

   fname -> name of file to create
   flags -  control creation of file
   debug only:
   file -> source file name that called us
   line -  line number of request in file
*/
#ifdef DEBUG
HANDLE FCreateDbg(const char *fname, const uint flags,
                     const char *file, const int line)
#else
HANDLE FCreate(const char *fname, const uint flags)
#endif
{
    HANDLE h;
    uint access, share_mode, attribs, creation = CREATE_ALWAYS;
    TranslateFlags(flags, &access, &share_mode, &attribs);
    if (flags & FF_OPEN_ALWAYS)
        creation = OPEN_ALWAYS;
    h = CreateFile(fname, access, share_mode, NULL, creation, attribs, NULL);
#if DEBUG
    RecordFile(h, fname, file, line);
#endif
    return h;
}

#ifdef DEBUG
/* FCloseDbg

   h    -  file handle to close
   file -> source file name that called us
   line -  line number of request in file

   Close file and check if the handle is valid. If it's not, issue a warning
   into log file.
*/
void FCloseDbg(HANDLE h, const char *file, const int line)
{
    int i;
    CloseHandle(h);
    if (!track_files)
        return;
    for (i = 0; i < cur_file && files[i].h != h; i++);
    if (i >= cur_file) {
        WriteToLog(("*** %s(%d): closing invalid file handle [%#x]",
                    file, line, h));
        return;
    }
    total_files--;
    files[i].h = ERR_HANDLE;
    if (i < cur_file - 1)
        return;
    /* compact list */
    do {
        cur_file--;
    } while (i > 0 && files[--i].h == ERR_HANDLE);
}
#endif