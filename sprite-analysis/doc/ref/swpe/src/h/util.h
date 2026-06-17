#ifndef __UTIL_H_
#define __UTIL_H_

char *int2str(int num, char *buf);
int str2int(uchar *buf);
void my_strncpy(char *dest, const char *src, uint len);
void FillBitmapInfo(BITMAPFILEHEADER *bmfh, BITMAPINFOHEADER *bmih,
                    uint num_colors, uint width, uint height);
uint usqrt(uint n);
char *my_strdup(const char *src);
int my_stricmp(const char *s1, const char *s2);
void Empty(void);
void SortNames(char **names, int n);

#undef toupper
#undef islower
#undef isdigit
#define islower(a) (a > 96 && a < 123)
#define toupper(a) (islower(a) ? a & 0xdf : a)
#define isdigit(a) (a >= '0' && a <= '9')

enum file_flags {
    FF_NONE         = 0,
    FF_READ         = 1,
    FF_WRITE        = 2,
    FF_SEQ_SCAN     = 4,
    FF_SHARE_READ   = 8,
    FF_SHARE_WRITE  = 16,
    FF_OPEN_ALWAYS  = 32
};

#define ERR_HANDLE INVALID_HANDLE_VALUE

/* had to use weird names because of namespace polution */
#ifdef DEBUG
void *omalloc_dbg(uint size, const char *file, const int line);
void *xmalloc_dbg(uint size, const char *file, const int line);
void xfree_dbg(void *p, char *file, int line);
#define omalloc(a) omalloc_dbg(a, __FILE__, __LINE__)
#define xmalloc(a) xmalloc_dbg(a, __FILE__, __LINE__)
#define xfree(a) xfree_dbg(a, __FILE__, __LINE__)
HANDLE FOpenDbg(const char *fname, const uint flags,
                const char *file, const int line);
HANDLE FCreateDbg(const char *fname, const uint flags,
                  const char *file, const int line);
void FCloseDbg(HANDLE h, const char *file, const int line);
#define FClose(a) FCloseDbg(a, __FILE__, __LINE__)
#define FOpen(a, b) FOpenDbg(a, b, __FILE__, __LINE__)
#define FCreate(a, b) FCreateDbg(a, b, __FILE__, __LINE__)
void SetTrackAlloc(bool state);
void ShowMemoryAndFilesUsage();
void SetTrackFiles(bool state);
#define free(a) xfree(a)
#else
void *omalloc(uint size);
void *xmalloc(uint size);
HANDLE FOpen(const char *fname, const uint flags);
HANDLE FCreate(const char *fname, const uint flags);
#define FClose(a) CloseHandle(a)
#define free(a) GlobalFree(a)
#define xfree(a) GlobalFree(a)
#endif

#endif