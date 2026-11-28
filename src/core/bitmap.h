// bitmap.h -- Delphi's TBitmap, on the same GDI the original used.
//
// A Bitmap is a bottom-up DIB section selected into its own memory DC, so
// BitBlt / TransparentBlt / SetPixel behave exactly as they did in the Delphi
// program, including GDI's palette matching between 8-bit images. Anything not
// wrapped here can be done on dc() with plain GDI calls.
//
// Colours are COLORREFs (0x00BBGGRR), which is also what Delphi's TColor is.
#pragma once

#include "win.h"

#include <array>
#include <cstdint>
#include <string>
#include <vector>

namespace gc {

using Palette = std::array<PALETTEENTRY, 256>;  // TMaxLogPalette.palPalEntry

class Bitmap {
public:
    Bitmap() = default;
    // New zero-filled bitmap. bpp is 1, 4, 8, 24 or 32.
    Bitmap(int width, int height, int bpp, const Palette *palette = nullptr);
    Bitmap(const Bitmap &other);             // deep copy (TBitmap.Assign)
    Bitmap &operator=(const Bitmap &other);  // deep copy (TBitmap.Assign)
    Bitmap(Bitmap &&other) noexcept;
    Bitmap &operator=(Bitmap &&other) noexcept;
    ~Bitmap();

    void load(const std::string &path);        // LoadFromFile; throws gc::Error
    void save(const std::string &path) const;  // SaveToFile; throws gc::Error
    // color_count (paletted only): size of the colour table, 0 for the maximum.
    void create(int width, int height, int bpp, const Palette *palette = nullptr,
                int color_count = 0);
    void clear();

    bool empty() const { return m_dib == nullptr; }
    int width() const { return m_width; }
    int height() const { return m_height; }
    int bpp() const { return m_bpp; }
    HDC dc() const { return m_dc; }  // Canvas.Handle

    // Bytes per row, including the DWORD padding.
    int stride() const { return m_stride; }
    // Pointer to row y counted from the top, like TBitmap.ScanLine.
    uint8_t *scanline(int y);
    const uint8_t *scanline(int y) const;

    // Canvas.Pixels. Reading outside the bitmap yields CLR_INVALID (-1);
    // writing to a paletted bitmap picks the nearest palette colour.
    COLORREF pixel(int x, int y) const;
    void set_pixel(int x, int y, COLORREF c);

    // Colour table of a paletted bitmap (GetPaletteEntries). Unused entries and
    // non-paletted bitmaps give black.
    Palette palette() const;
    int palette_size() const { return m_colors; }
    void set_palette_entry(int index, uint8_t r, uint8_t g, uint8_t b);  // SetDIBColorTable
    void set_palette(const Palette &p);

    // PixelFormat := pf8bit / pf24bit / pf32bit (converts the contents).
    void set_pixel_format(int bpp);
    // TBitmap.Width/Height := ...: keeps the overlapping contents.
    void set_size(int width, int height);

    void fill_rect(int left, int top, int right, int bottom, COLORREF c);  // Canvas.FillRect
    void frame_rect(int left, int top, int right, int bottom, COLORREF c); // Canvas.FrameRect
    void bit_blt(int x, int y, int w, int h, const Bitmap &src, int sx, int sy,
                 DWORD rop = SRCCOPY);
    void stretch_blt(int x, int y, int w, int h, const Bitmap &src, int sx, int sy, int sw,
                     int sh, DWORD rop = SRCCOPY);
    void transparent_blt(int x, int y, int w, int h, const Bitmap &src, int sx, int sy, int sw,
                         int sh, COLORREF transparent);
    // Canvas.Draw(x, y, src) for an opaque source.
    void draw(int x, int y, const Bitmap &src);
    // Canvas.Draw(x, y, src) with src.Transparent = True. With the default
    // TransparentMode (tmAuto) the colour is that of the bottom-left pixel.
    void draw_transparent(int x, int y, const Bitmap &src);
    void draw_transparent(int x, int y, const Bitmap &src, COLORREF transparent);

    // Width*height RGB triplets, top row first (for display).
    std::vector<uint8_t> to_rgb() const;

private:
    void release();
    void select_palette();
    bool load_uncompressed(const std::vector<uint8_t> &file);

    HDC m_dc = nullptr;
    HBITMAP m_dib = nullptr;
    HGDIOBJ m_old = nullptr;
    HPALETTE m_palette = nullptr;  // selected into m_dc for paletted bitmaps
    HPALETTE m_old_palette = nullptr;
    uint8_t *m_bits = nullptr;
    int m_width = 0;
    int m_height = 0;
    int m_bpp = 0;
    int m_stride = 0;
    int m_colors = 0;
    LONG m_xppm = 0;  // resolution from the loaded file, written back on save
    LONG m_yppm = 0;
};

inline COLORREF rgb(int r, int g, int b) { return RGB(r, g, b); }

} // namespace gc
