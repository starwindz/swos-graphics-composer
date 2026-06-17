#include <math.h>
#include <stdlib.h>
#include "global.h"
#include "swspr.h"
#include "printstr.h"
#include "dx.h"
#include "draw.h"
#include "picture.h"
#include "debug.h"
#include "pattern.h"
#include "pitch.h"
#include "hil.h"
#include "util.h"
#include "menu.h"
#include "versus.h"

static void GetKbdSpeedDelay(uint *speed, uint *delay);
static void SetKbdSpeedDelay(uint speed, uint delay);
static bool InitModeKeys();
static uint InputKeyProc(uint code, uint data);
static uint YNKeyProc(uint code, uint data);

const Mode *const modes[] = {
    &SpriteMode,
    &PictureMode,
    &PitchMode,
    &PatternMode,
    &HighlightsMode,
    &VersusMode
};

/* assert that all the modes are listed */
#ifdef DEBUG
int dummy_array[(sizeofarray(modes) == NUM_MODES) * 2 - 1];
#endif

extern Pictures_info p;
extern unsigned char pal[768]; /* basic palette (during SWOS menus)          */
extern const char prog_name[]; /* program information                        */
extern const char version[];
extern uint scroll_offset;     /* to reset pitch scrolling speed when key is */
                               /* released                                   */

/* function to show "save changes y/n" prompt */
static uint QuittingKeyProc(WPARAM wParam, LPARAM lParam);

/* array that holds mappings from keys to modes */
static uchar *modekeys;

static char *err_buf;        /* for storing errors from init funcs           */
#define ERR_BUF_SIZE 1024    /* size of error buffer                         */
static char *err_ptr;        /* auxillary pointer for more efficient copying */

static key_func *custom_keyfunc;  /* pointer to custom function to get input */

/* main message dispatch */
LRESULT APIENTRY WndProc(HWND hWnd, UINT msg, WPARAM wParam, LPARAM lParam)
{
    HDC hdc;
    char buf[256];
    static uint quit = FALSE, kbd_delay, kbd_speed;
    static char acant_init[] = "Can't init!\n\n";
    static HWND prev_win; /* window that had focus before us */
    uint new_kbd_delay, new_kbd_speed, state, i;
    static int x_click, y_click; /* coordinates of a mouse click */

    /* if program crashes, it still gets some messages (WM_PAINT most notably),
       and then chrashes couple more times; this way exception handler is
       called only once */
    if (g.crashed)
        return DefWindowProc(hWnd, msg, wParam, lParam);

    switch (msg) {
    case WM_CREATE:
        /* primary program initialization */
        g.hWnd = hWnd;

        /* see if we could use DirectInput */
        g.dinput = InitDirectInput();

        /* save current keyboard speed and delay, and set to max if not already
           at maximum */
        GetKbdSpeedDelay(&kbd_speed, &kbd_delay);
        if (kbd_delay || kbd_speed != 31)
            SetKbdSpeedDelay(31, 0);

        /* allocate memory for error reporting buffer */
        err_buf = (char *)xmalloc(1024);

        /* `can't init' message comes before anything else */
        strcpy(err_buf, acant_init);
        err_ptr = err_buf + sizeof(acant_init) - 1;

        /* initialize error messages reporting system, modekeys and menus */
        if (!InitMessages() || !InitModeKeys() || !InitMenus()) {
            MessageBox(NULL, err_buf, "Error", MB_OK | MB_ICONERROR);
            return -1;
        }

        /* set cursor to hourglass */
        SetCursor(LoadCursor(NULL, IDC_APPSTARTING));

        /* load ddraw.dll */
        LoadDirectDraw();

        /* now call init routines of each mode */
        for (i = 0; i < NUM_MODES; i++)
            if (!modes[i]->Init())
                break;

        /* if some mode init routine failed, message will be in err_buf */
        if (i != NUM_MODES) {
            MessageBox(NULL, err_buf, "Error", MB_OK | MB_ICONERROR);
            return -1;
        }

#ifdef DEBUG
        /* memory allocated so far is considered fixed, and will not be freed
           explicitely; total memory at this point and just before program end
           should be equal; same goes for files */
        SetTrackAlloc(TRUE);
        SetTrackFiles(TRUE);
#endif

        /* starting with sprite mode */
        modes[MODE_SPRITES]->InitMode(MODE_SPRITES);

        /* write name of the starting mode */
        PrintWarning(modes[MODE_SPRITES]->name, 700, ALIGN_UPRIGHT);

        /* hide cursor */
        ShowCursor(FALSE);

        /* register hot-key, action is to minimize/restore program */
        RegisterHotKey(hWnd, 0xBEEF, MOD_WIN, 'S');
        break;

    case WM_KEYDOWN:
        /* if we're about to quit, no further key processing */
        if (quit) {
            QuittingKeyProc(wParam, lParam);
            break;
        }

        /* if there is custom key function, let it handle the input */
        if (custom_keyfunc) {
            if (custom_keyfunc(wParam, lParam))
                UpdateScreen();
            return 0;
        }

        switch (wParam) {
        case VK_F1:
            g.show_help ^= 1;
            break;
        case 'A':
            /* display about */
            wsprintf(buf, "%s %s\n%s", prog_name, version, acopyright);
            PrintWarning(buf, 4000, ALIGN_CENTER);
            break;
#ifdef DEBUG
        case VK_F11:
            /* crash it baby! */
            *(uint*)(0) = 5;
            break;
#endif
        case VK_ESCAPE:
            WriteToLog(("WndProc(): Quitting program..."));
            quit = TRUE;
            modes[g.mode]->FinishMode();
            QuittingKeyProc(wParam, lParam);
            break;
        default:
            if (modekeys[wParam] < NUM_MODES) {
                uchar mode = modekeys[wParam];
                if (state = 0, modes[mode]->modifiers) {
                    state |= GetAsyncKeyState(VK_MENU);
                    state |= GetAsyncKeyState(VK_CONTROL) << 1;
                    state |= GetAsyncKeyState(VK_SHIFT) << 2;
                    state |= GetAsyncKeyState(VK_LWIN) << 3;
                    state |= GetAsyncKeyState(VK_RWIN) << 3;
                }
                if (state == modes[mode]->modifiers) {
                    /* it's a mode switch key */
                    SwitchToMode(mode);
                    break;
                }
            }
            /* dispatch to appropriate mode key handler - a handler must
               return TRUE if screen update is needed, FALSE otherwise */
            if (modes[g.mode]->KeyProc(wParam, lParam))
                break;
            return DefWindowProc(hWnd, msg, wParam, lParam);
        }
        UpdateScreen();
        break;

    case WM_KEYUP:
        switch(wParam) {
        case VK_UP:
        case VK_DOWN:
        case VK_LEFT:
        case VK_RIGHT:
            scroll_offset = 1;
        }
        break;

    case WM_USER_SAVE_ALL:
        SaveAllSprites();
        break;

    case WM_USER_INSERT_ALL:
        InsertAllSprites();
        break;

    case WM_SYSKEYDOWN:
        if (wParam == VK_RETURN && lParam & 1 << 29) {
            if (g.fscreen ^= 1) {
                WriteToLog(("WndProc(): Switching to fullscreen mode..."));
                if (!InitDirectDraw(hWnd)) {
                    WriteToLog(("WndProc(): Error initializing DirectX."));
                    FinishDirectDraw(hWnd);
                    g.fscreen = 0;
                    MessageBeep(MB_ICONERROR);
                    ShowCursor(TRUE);
                    MoveWindow(hWnd, g.r.left, g.r.top,g.r.right,g.r.bottom,1);
                    SetFocus(hWnd);
                    MessageBox(hWnd, "Can't go fullscreen!", "Error",
                               MB_OK | MB_TASKMODAL);
                    ShowCursor(FALSE);
                    SetWindowPos(g.hWnd, HWND_TOPMOST, g.r.left, g.r.top,
                                 g.r.right, g.r.bottom, SWP_NOMOVE);
                    break;
                }
                SetPalette(modes[g.mode]->GetPalette(), &g.pbits, TRUE);
                DoDraw(0);
            } else {
                WriteToLog(("WndProc(): Returning to window mode..."));
                FinishDirectDraw(hWnd);
                if (g.mode == MODE_PICTURES) {
                    /* gamma must be reapplied */
                    p.old_gamma = MAX_GAMMA + 1;
                    ApplyGammaToPalette();
                }
                SetPalette(modes[g.mode]->GetPalette(), &g.pbits, TRUE);
                SetWindowPos(g.hWnd, HWND_TOPMOST, g.r.left, g.r.top,
                             g.r.right, g.r.bottom, SWP_NOMOVE);
            }
        } else if (wParam == VK_F10) {
            SendMessage(hWnd, WM_KEYDOWN, wParam, lParam);
            return 0;
        }
        break;

    case WM_PAINT:
        if (!g.fscreen) {
            PAINTSTRUCT ps;
            hdc = BeginPaint(hWnd, &ps);
            DoDraw(hdc);
            EndPaint(hWnd, &ps);
            return 0;
        }
        /* if I put return 0 instead of break, timer is dead in full-screen
           (both 9x and 2k) */
        break;

    /* While initialising DirectX, WM_DISPLAYCHANGE gets sent to window
       procedure, and then UpdateScreen is called, with g.fullscreen set, but
       in that stage DX is not fully initialised, causing DoDraw to dereference
       NULL pointer (g.csurf) and cause acess violation. Therefore, we do
       update only if not fullscreen (presumably, if we are in fullscreen, we
       are the only ones who can change resolution). The same goes for
       WM_ERASEBKGND.
    */
    case WM_DISPLAYCHANGE:
        WriteToLog(("WndProc(): Got WM_DISPLAYCHANGE..."));
        if (!g.fscreen) {
            g.r.left = (LOWORD(lParam) - WIDTH) / 2;
            g.r.top = (HIWORD(lParam) - HEIGHT) / 2;
            MoveWindow(hWnd, g.r.left, g.r.top, g.r.right, g.r.bottom, TRUE);
        } /* assume fallthrough */

    case WM_ERASEBKGND:
        if (!g.fscreen)
            InvalidateRect(g.hWnd, NULL, FALSE);
        return TRUE;

    case WM_ACTIVATEAPP:
        if (wParam != 0 && g.fscreen) {
            WriteToLog(("WndProc(): Restoring full screen application."));
            RestoreSurfaces();
            SetPalette(modes[g.mode]->GetPalette(), &g.pbits, TRUE);
            DoDraw(0);
        }
        break;

    /* this is to compensate for moronic windows behaviour - when window that
       has on top attribute is exited, taskbar gets focus, instead of last
       active window */
    case WM_ACTIVATE:
        if (LOWORD(wParam) != WA_INACTIVE) {
            WriteToLog(("WndProc(): Previuos window: 0x%08x", lParam));
            prev_win = (HWND)lParam;
        }
        g.minimized = HIWORD(wParam);
        break;

    case WM_LBUTTONDBLCLK:
        if (GetAsyncKeyState(VK_CONTROL) & 1 << 31) {
            if (g.fscreen) {
                g.fscreen = 0;
                FinishDirectDraw(hWnd);
            }
            ShowWindow(hWnd, SW_MINIMIZE);
        }
        break;

    case WM_LBUTTONDOWN:
        if (g.fscreen)
            break;
        SetCapture(hWnd);
        x_click = LOWORD(lParam);
        y_click = HIWORD(lParam);
        return 0;

    case WM_LBUTTONUP:
        if (g.fscreen)
            break;
        ReleaseCapture();
        return 0;

    case WM_MOUSEMOVE:
        if (!g.fscreen &&
            (wParam & MK_LBUTTON) == MK_LBUTTON) {
            short x_move, y_move;
            int limit_x, limit_y, desktop_x, desktop_y;
            x_move = LOWORD(lParam) - x_click;
            y_move = HIWORD(lParam) - y_click;
            g.r.left += x_move;
            g.r.top += y_move;
            /* snap to desktop edges */
            if (g.r.left < 10 && g.r.left > -10)
                g.r.left = 0;
            if (g.r.top < 10 && g.r.top > -10)
                g.r.top = 0;
            desktop_x = GetSystemMetrics(SM_CXSCREEN);
            desktop_y = GetSystemMetrics(SM_CYSCREEN);
            limit_x = desktop_x - g.r.right - g.r.left;
            limit_y = desktop_y - g.r.bottom - g.r.top;
            if (limit_x < 10 && limit_x > -10)
                g.r.left = desktop_x - g.r.right;
            if (limit_y < 10 && limit_y > -10)
                g.r.top = desktop_y - g.r.bottom;
            MoveWindow(hWnd, g.r.left, g.r.top, g.r.right, g.r.bottom, TRUE);
        }
        break;

    case WM_RBUTTONDOWN:
        /* center window on right click */
        if (!g.fscreen) {
            g.r.left = (GetSystemMetrics(SM_CXSCREEN) - 4 * WIDTH) / 2;
            g.r.top = (GetSystemMetrics(SM_CYSCREEN) - 4 * HEIGHT) / 2;
            MoveWindow(hWnd, g.r.left, g.r.top, 4 * WIDTH, 4 * HEIGHT, TRUE);
        }
        return 0;

    case WM_HOTKEY:
        if (wParam == 0xBEEF) {
            WINDOWPLACEMENT wp;
            wp.length = sizeof(wp);
            if (!GetWindowPlacement(hWnd, &wp)) {
                WriteToLog(("Wndproc(): Failed to get window placement"));
                break;
            }
            ShowWindow(hWnd, wp.showCmd == SW_NORMAL ?
                       SW_MINIMIZE : SW_NORMAL);
        }
        break;

    case WM_CLOSE:
        PostMessage(hWnd, WM_KEYDOWN, VK_ESCAPE, 0);
        return 0;

    case WM_DESTROY:
        FinishDirectDraw(hWnd);
        FinishDirectInput();
#if 0
        DeleteObject(g.hbmp);
        DeleteDC(g.hdcMem);
#endif
        ShowCursor(TRUE);
        /* restore keyboard repeat rate and delay, if not altered */
        GetKbdSpeedDelay(&new_kbd_speed, &new_kbd_delay);
        if (!new_kbd_delay && new_kbd_speed == 31)
            SetKbdSpeedDelay(kbd_speed, kbd_delay);
        /* return focus to proper window */
        WriteToLog(("WndProc(): Returning focus to 0x%08x", prev_win));
        SetActiveWindow(prev_win);
        WriteToLog(("WndProc(): Last active mode was %s", modes[g.mode]->name));
		CleanUpPictures();
#ifdef DEBUG
        /* let's see if there's any leaks or open files... */
        ShowMemoryAndFilesUsage();
#endif
        PostQuitMessage(0);
        break;
    }

    return DefWindowProc(hWnd, msg, wParam, lParam);
}

uint QuittingKeyProc(WPARAM wParam, LPARAM lParam)
{
    switch (wParam) {
    case VK_ESCAPE:
        if (!g.changed)
            PostMessage(g.hWnd, WM_DESTROY, 0, 0);
        else
            PrintWarning("Save changes? (Y/N)", 0, ALIGN_CENTER);
        break;
    case 'Y':
        if (SaveChangesToSprites() && SaveChangesToPatterns())
            PostMessage(g.hWnd, WM_DESTROY, 0, 0);
        break;
    case 'N':
        WriteToLog(("QuittingKeyProc(): Not saving changes"));
        PostMessage(g.hWnd, WM_DESTROY, 0, 0);
        break;
    default:
        return FALSE;
    }
    return TRUE;
}


/* SetErrorMsg

   msg - message to add to buffer

   Each message is prepended with 'Reason\n'. It is possible to add more than
   one message to buffer. If any of init functions returns FALSE, err_buf is
   shown in messagebox.
*/
void SetErrorMsg(char *msg)
{
    char *sentinel = err_buf + ERR_BUF_SIZE - 2;
    static char areason[] = "Reason:\n";
    if (sentinel - err_ptr >= sizeof(areason)) {
        strcpy(err_ptr, areason);
        err_ptr += sizeof(areason) - 1;
    }
    while (err_ptr < sentinel && (*err_ptr++ = *msg++));
    WriteToLog((err_ptr == sentinel ?
        "SetErrorMsg(): Error buffer is too small" : ""));
    *err_ptr++ = '\n';
    *err_ptr++ = '\0';
}


/* RegisterKeyFunction

   f - pointer to function to collect all input
   returns: pointer to previous function, NULL if there was none
*/
key_func *RegisterKeyFunction(key_func *f)
{
    key_func *p = custom_keyfunc;
    custom_keyfunc = f;
    return p;
}


/* InitModeKeys

   Allocate memory and fill modekeys, array that maps virtual key codes to
   modes.
*/
static bool InitModeKeys()
{
    int i;
    memset(modekeys = xmalloc(256), NUM_MODES, 256);
    for (i = 0; i < NUM_MODES; i++)
        modekeys[modes[i]->vkey] = i;
    return TRUE;
}


/* GetKbdSpeedDelay

   speed - ptr to var that gets keyboard speed
   delay - ptr to var that gets keyboard delay

   Reads keyboard speed and delay.
*/
void GetKbdSpeedDelay(uint *speed, uint *delay)
{
    SystemParametersInfo(SPI_GETKEYBOARDDELAY, 0, delay, SPIF_UPDATEINIFILE);
    SystemParametersInfo(SPI_GETKEYBOARDSPEED, 0, speed, SPIF_UPDATEINIFILE);
}


/* SetKbdSpeedDelay

   speed - keyboard speed value to set
   delay - keyboard delay value to set

   Sets keyboard speed and delay.
*/
void SetKbdSpeedDelay(uint speed, uint delay)
{
    SystemParametersInfo(SPI_GETKEYBOARDDELAY, delay, 0, SPIF_UPDATEINIFILE);
    SystemParametersInfo(SPI_GETKEYBOARDSPEED, speed, 0, SPIF_UPDATEINIFILE);
}


/* static variables for number input support */
static char *in_prompt;
static byte in_max_digits;
static bool (*in_f)(uint);

#define DIGITS_BUF_SIZE 10

static byte dig_buf[DIGITS_BUF_SIZE + 1];
static byte dig_buf_ptr;

/* InputNumber

   prompt     -> string to display
   max_digits -  maximum digits for input
   f          -> callback function when input is successfuly collected

   Inputs number from user, and calls callback function if successfull. Real
   work is done in InputKeyProc(). When input collecting is active, mode
   handlers do not get any keyboard input.
*/
void InputNumber(char *prompt, byte max_digits, bool (*f)(uint))
{
    char buf[128];
    in_prompt = prompt;
    in_max_digits = min(max_digits, DIGITS_BUF_SIZE);
    in_f = f;
    RegisterKeyFunction(InputKeyProc);
    dig_buf_ptr = 0;
    wsprintf(buf, "%s%c", prompt, '\f');
    PrintWarning(buf, 0, ALIGN_CENTER);
    /* clear help not to interfere with input string */
    g.show_help = FALSE;
}


/* InputKeyProc

   Processes input from user. Handles only numbers for now.
*/
static uint InputKeyProc(uint code, uint data)
{
    int num, tens, clear = TRUE;
    char buf[128];

    switch(code) {
    case '0': case '1': case '2': case '3': case '4':
    case '5': case '6': case '7': case '8': case '9':
        if (dig_buf_ptr < in_max_digits)
            dig_buf[dig_buf_ptr++] = code;
        break;
    case VK_BACK:
        dig_buf_ptr -= dig_buf_ptr > 0;
        break;
    case VK_RETURN:
        if (!dig_buf_ptr)
            break;
        num = 0; tens = 1;
        while (dig_buf_ptr > 0) {
            num += tens * (dig_buf[--dig_buf_ptr] - '0');
            tens *= 10;
        }
        clear = in_f(num); /* assume fallthrough */
    case VK_ESCAPE:
        RegisterKeyFunction(NULL);
        in_f = NULL;
        if (clear)
            PrintWarning("", 0, NO_ALIGNMENT);
        return TRUE;
    default:
        return FALSE;
    }

    dig_buf[dig_buf_ptr] = '\0';
    wsprintf(buf, "%s%s%c", in_prompt, dig_buf, '\f');
    PrintWarning(buf, 0, ALIGN_CENTER);
    return TRUE;
}


/* function to be called if user presses 'y' */
static void (*yn_f)();

/* YNPrompt

   prompt     -> string to display
   f          -> callback function to call when user presses 'y'

   Draws y/n prompt and calls callback function if user pressed 'y'. Real
   work is done in YNKeyProc(). When input collecting is active, mode
   handlers do not get any keyboard input.
*/
void YNPrompt(char *prompt, void (*f)())
{
    char buf[128];
    yn_f = f;
    RegisterKeyFunction(YNKeyProc);
    wsprintf(buf, "%s? (y/n)", prompt);
    PrintWarning(buf, 0, ALIGN_CENTER);
    g.show_help = FALSE;
}


/* YNKeyProc

   Handles input for y/n prompt. Calls user supplied procedure if user pressed
   'y'.
*/
uint YNKeyProc(uint code, uint data)
{
    switch (code) {
    case 'Y':
    case 'N':
    case VK_ESCAPE:
        PrintWarning("", 0, NO_ALIGNMENT);
        if (code == 'Y')
            yn_f();
        RegisterKeyFunction(NULL);
        yn_f = NULL;
        return TRUE;
    }
    return FALSE;
}


/* SwitchToMode

   mode - mode to switch to

   Switch to this mode, finish previous, write name of new mode in upper right
   corner.
*/
void SwitchToMode(uint mode)
{
    uint old_mode = g.mode;
    WriteToLog(("SwitchToMode(): Switching to %s...", modes[mode]->name));
    g.mode = mode;
    modes[old_mode]->FinishMode();
    modes[mode]->InitMode(old_mode);
    PrintWarning(modes[mode]->name, 700, ALIGN_UPRIGHT);
}