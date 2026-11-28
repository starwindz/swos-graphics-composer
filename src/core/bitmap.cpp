// bitmap.cpp -- see bitmap.h.
#include "bitmap.h"

#include "rtl.h"

#include <algorithm>
#include <cstring>
#include <utility>

namespace gc {

Bitmap::Bitmap(int width, int height, int bpp, const Palette *palette)
{
    create(width, height, bpp, palette);
}

Bitmap::Bitmap(const Bitmap &other) { *this = other; }

Bitmap &Bitmap::operator=(const Bitmap &other)
{
    if (this == &other) return *this;
    if (other.empty()) { release(); return *this; }
    const Palette p = other.palette();
    create(other.m_width, other.m_height, other.m_bpp, &p, other.m_colors);
    m_xppm = other.m_xppm;
    m_yppm = other.m_yppm;
    GdiFlush();
    std::memcpy(m_bits, other.m_bits, static_cast<size_t>(m_stride) * m_height);
    return *this;
}

Bitmap::Bitmap(Bitmap &&other) noexcept { *this = std::move(other); }

Bitmap &Bitmap::operator=(Bitmap &&other) noexcept
{
    if (this == &other) return *this;
    release();
    m_dc = std::exchange(other.m_dc, nullptr);
    m_dib = std::exchange(other.m_dib, nullptr);
    m_old = std::exchange(other.m_old, nullptr);
    m_palette = std::exchange(other.m_palette, nullptr);
    m_old_palette = std::exchange(other.m_old_palette, nullptr);
    m_bits = std::exchange(other.m_bits, nullptr);
    m_width = std::exchange(other.m_width, 0);
    m_height = std::exchange(other.m_height, 0);
    m_bpp = std::exchange(other.m_bpp, 0);
    m_stride = std::exchange(other.m_stride, 0);
    m_colors = std::exchange(other.m_colors, 0);
    m_xppm = std::exchange(other.m_xppm, 0);
    m_yppm = std::exchange(other.m_yppm, 0);
    return *this;
}

Bitmap::~Bitmap() { release(); }

void Bitmap::release()
{
    if (m_dc) {
        if (m_old_palette) SelectPalette(m_dc, m_old_palette, TRUE);
        if (m_old) SelectObject(m_dc, m_old);
        DeleteDC(m_dc);
    }
    if (m_palette) DeleteObject(m_palette);
    if (m_dib) DeleteObject(m_dib);
    m_palette = nullptr;
    m_old_palette = nullptr;
    m_dc = nullptr;
    m_dib = nullptr;
    m_old = nullptr;
    m_bits = nullptr;
    m_width = m_height = m_bpp = m_stride = m_colors = 0;
    m_xppm = m_yppm = 0;
}

void Bitmap::clear() { release(); }

// TBitmapCanvas selects the bitmap's palette into its DC. It matters: without a
// logical palette selected, GDI matches the colours of 24 and 32 bit sources
// differently when drawing onto a paletted bitmap. (Like Delphi's, the logical
// palette is not updated by later colour table changes; GDI matches against the
// colour table.)
void Bitmap::select_palette()
{
    if (!m_dc || m_colors <= 0) return;
    struct {
        WORD version;
        WORD count;
        PALETTEENTRY entries[256];
    } log{0x300, static_cast<WORD>(m_colors), {}};
    const Palette p = palette();
    for (int i = 0; i < m_colors && i < 256; ++i) log.entries[i] = p[i];
    m_palette = CreatePalette(reinterpret_cast<const LOGPALETTE *>(&log));
    if (!m_palette) return;
    m_old_palette = SelectPalette(m_dc, m_palette, TRUE);
    RealizePalette(m_dc);
}

void Bitmap::create(int width, int height, int bpp, const Palette *palette, int color_count)
{
    release();
    if (width <= 0 || height <= 0) return;

    struct {
        BITMAPINFOHEADER h;
        RGBQUAD colors[256];
    } bi{};
    bi.h.biSize = sizeof(BITMAPINFOHEADER);
    bi.h.biWidth = width;
    bi.h.biHeight = height;  // bottom-up
    bi.h.biPlanes = 1;
    bi.h.biBitCount = static_cast<WORD>(bpp);
    bi.h.biCompression = BI_RGB;
    const int full = bpp <= 8 ? 1 << bpp : 0;
    const int colors = full && color_count > 0 && color_count < full ? color_count : full;
    bi.h.biClrUsed = static_cast<DWORD>(colors);
    for (int i = 0; i < colors && palette; ++i) {
        bi.colors[i].rgbRed = (*palette)[i].peRed;
        bi.colors[i].rgbGreen = (*palette)[i].peGreen;
        bi.colors[i].rgbBlue = (*palette)[i].peBlue;
    }

    void *bits = nullptr;
    m_dib = CreateDIBSection(nullptr, reinterpret_cast<BITMAPINFO *>(&bi), DIB_RGB_COLORS, &bits,
                             nullptr, 0);
    if (!m_dib) throw Error("Out of system resources (CreateDIBSection)");
    m_dc = CreateCompatibleDC(nullptr);
    m_old = SelectObject(m_dc, m_dib);
    m_bits = static_cast<uint8_t *>(bits);
    m_width = width;
    m_height = height;
    m_bpp = bpp;
    m_stride = ((width * bpp + 31) / 32) * 4;
    m_colors = colors;
    select_palette();
}

// Uncompressed files are copied bit for bit, as Delphi did: LoadImage would
// renumber the pixels of a paletted image whose colour table has duplicates.
// Returns false for formats that need GDI's help (RLE, bit fields).
bool Bitmap::load_uncompressed(const std::vector<uint8_t> &file)
{
    constexpr size_t kFileHeader = sizeof(BITMAPFILEHEADER);
    if (file.size() < kFileHeader + sizeof(BITMAPCOREHEADER) || file[0] != 'B' || file[1] != 'M')
        return false;
    BITMAPFILEHEADER fh;
    std::memcpy(&fh, file.data(), kFileHeader);
    DWORD header_size = 0;
    std::memcpy(&header_size, file.data() + kFileHeader, sizeof(header_size));

    int width = 0, height = 0, bpp = 0;
    DWORD used = 0;
    size_t entry = sizeof(RGBQUAD);
    LONG xppm = 0, yppm = 0;
    if (header_size == sizeof(BITMAPCOREHEADER)) {  // OS/2 bitmap
        BITMAPCOREHEADER h;
        std::memcpy(&h, file.data() + kFileHeader, sizeof(h));
        width = h.bcWidth;
        height = h.bcHeight;
        bpp = h.bcBitCount;
        entry = sizeof(RGBTRIPLE);
    } else {
        if (header_size < sizeof(BITMAPINFOHEADER) ||
            file.size() < kFileHeader + sizeof(BITMAPINFOHEADER))
            return false;
        BITMAPINFOHEADER h;
        std::memcpy(&h, file.data() + kFileHeader, sizeof(h));
        if (h.biCompression != BI_RGB) return false;
        width = h.biWidth;
        height = h.biHeight;
        bpp = h.biBitCount;
        used = h.biClrUsed;
        xppm = h.biXPelsPerMeter;
        yppm = h.biYPelsPerMeter;
    }
    const bool top_down = height < 0;
    height = std::abs(height);
    if (bpp != 1 && bpp != 4 && bpp != 8 && bpp != 24 && bpp != 32) return false;
    if (width <= 0 || height <= 0 || width > 32768 || height > 32768) return false;

    const int full = bpp <= 8 ? 1 << bpp : 0;
    const int colors = full && used > 0 && used < static_cast<DWORD>(full)
            ? static_cast<int>(used) : full;
    const size_t table = kFileHeader + header_size;
    size_t data = table + colors * entry;
    if (fh.bfOffBits >= data && fh.bfOffBits < file.size()) data = fh.bfOffBits;
    if (data > file.size()) return false;

    Palette p{};
    for (int i = 0; i < colors; ++i) {
        const uint8_t *e = file.data() + table + i * entry;  // blue, green, red
        p[i] = PALETTEENTRY{e[2], e[1], e[0], 0};
    }
    // The bitmap gets the full colour table, whatever the file used (Delphi
    // saved a 17-colour source with 256 entries).
    create(width, height, bpp, colors ? &p : nullptr);
    m_xppm = xppm;
    m_yppm = yppm;

    const size_t row = static_cast<size_t>(m_stride);
    for (int y = 0; y < height; ++y) {  // y counts the rows as stored
        const size_t from = data + y * row;
        if (from >= file.size()) break;  // a truncated file leaves zeros
        const int target = top_down ? height - 1 - y : y;
        std::memcpy(m_bits + target * row, file.data() + from,
                    std::min(row, file.size() - from));
    }
    return true;
}

void Bitmap::load(const std::string &path)
{
    if (!file_exists(path)) throw Error("Cannot open file \"" + path + "\"");
    if (load_uncompressed(read_bytes(path))) return;

    HBITMAP dib = static_cast<HBITMAP>(LoadImageW(nullptr, widen(path).c_str(), IMAGE_BITMAP, 0, 0,
                                                  LR_LOADFROMFILE | LR_CREATEDIBSECTION));
    if (!dib) throw Error("Bitmap image is not valid: " + path);
    DIBSECTION ds{};
    if (GetObjectW(dib, sizeof(ds), &ds) != sizeof(ds)) {
        DeleteObject(dib);
        throw Error("Bitmap image is not valid: " + path);
    }
    release();
    m_dib = dib;
    m_dc = CreateCompatibleDC(nullptr);
    m_old = SelectObject(m_dc, m_dib);
    m_bits = static_cast<uint8_t *>(ds.dsBm.bmBits);
    m_width = ds.dsBm.bmWidth;
    m_height = std::abs(ds.dsBm.bmHeight);
    m_bpp = ds.dsBm.bmBitsPixel;
    m_stride = ((m_width * m_bpp + 31) / 32) * 4;
    m_colors = m_bpp <= 8 ? (ds.dsBmih.biClrUsed ? static_cast<int>(ds.dsBmih.biClrUsed)
                                                 : 1 << m_bpp)
                          : 0;
    select_palette();
}

void Bitmap::save(const std::string &path) const
{
    if (empty()) throw Error("Cannot save an empty bitmap: " + path);
    GdiFlush();
    const size_t image = static_cast<size_t>(m_stride) * m_height;
    BITMAPINFOHEADER h{};
    h.biSize = sizeof(h);
    h.biWidth = m_width;
    h.biHeight = m_height;
    h.biPlanes = 1;
    h.biBitCount = static_cast<WORD>(m_bpp);
    h.biCompression = BI_RGB;
    h.biSizeImage = static_cast<DWORD>(image);
    h.biClrUsed = static_cast<DWORD>(m_colors);
    h.biXPelsPerMeter = m_xppm;
    h.biYPelsPerMeter = m_yppm;

    BITMAPFILEHEADER f{};
    f.bfType = 0x4D42;
    f.bfOffBits = static_cast<DWORD>(sizeof(f) + sizeof(h) + m_colors * sizeof(RGBQUAD));
    f.bfSize = static_cast<DWORD>(f.bfOffBits + image);

    std::vector<uint8_t> out(f.bfSize);
    std::memcpy(out.data(), &f, sizeof(f));
    std::memcpy(out.data() + sizeof(f), &h, sizeof(h));
    if (m_colors) {
        RGBQUAD q[256]{};
        GetDIBColorTable(m_dc, 0, static_cast<UINT>(m_colors), q);
        std::memcpy(out.data() + sizeof(f) + sizeof(h), q, m_colors * sizeof(RGBQUAD));
    }
    std::memcpy(out.data() + f.bfOffBits, m_bits, image);
    write_bytes(path, out.data(), out.size());
}

uint8_t *Bitmap::scanline(int y)
{
    if (y < 0 || y >= m_height) throw Error("Scan line index out of range");
    GdiFlush();
    return m_bits + static_cast<size_t>(m_height - 1 - y) * m_stride;
}

const uint8_t *Bitmap::scanline(int y) const { return const_cast<Bitmap *>(this)->scanline(y); }

COLORREF Bitmap::pixel(int x, int y) const
{
    return m_dc ? GetPixel(m_dc, x, y) : CLR_INVALID;
}

void Bitmap::set_pixel(int x, int y, COLORREF c)
{
    if (m_dc) SetPixel(m_dc, x, y, c);
}

Palette Bitmap::palette() const
{
    Palette p{};
    if (m_dc && m_colors) {
        RGBQUAD q[256]{};
        GetDIBColorTable(m_dc, 0, static_cast<UINT>(m_colors), q);
        for (int i = 0; i < m_colors && i < 256; ++i)
            p[i] = PALETTEENTRY{q[i].rgbRed, q[i].rgbGreen, q[i].rgbBlue, 0};
    }
    return p;
}

void Bitmap::set_palette_entry(int index, uint8_t r, uint8_t g, uint8_t b)
{
    if (!m_dc || index < 0 || index >= m_colors) return;
    GdiFlush();
    const RGBQUAD q{b, g, r, 0};
    SetDIBColorTable(m_dc, static_cast<UINT>(index), 1, &q);
}

void Bitmap::set_palette(const Palette &p)
{
    for (int i = 0; i < m_colors && i < 256; ++i)
        set_palette_entry(i, p[i].peRed, p[i].peGreen, p[i].peBlue);
}

void Bitmap::set_pixel_format(int bpp)
{
    if (empty() || bpp == m_bpp) return;
    Palette p = palette();
    if (bpp == 8 && m_bpp > 8) {
        // Delphi dithers nothing here: it maps onto the system halftone palette.
        HPALETTE half = CreateHalftonePalette(nullptr);
        GetPaletteEntries(half, 0, 256, p.data());
        DeleteObject(half);
    }
    Bitmap out(m_width, m_height, bpp, &p);
    out.bit_blt(0, 0, m_width, m_height, *this, 0, 0);
    *this = std::move(out);
}

void Bitmap::set_size(int width, int height)
{
    if (!empty() && width == m_width && height == m_height) return;
    const Palette p = palette();
    Bitmap out(width, height, m_bpp ? m_bpp : 24, &p);
    if (!out.empty()) {
        out.fill_rect(0, 0, width, height, RGB(255, 255, 255));
        if (!empty()) out.bit_blt(0, 0, m_width, m_height, *this, 0, 0);
    }
    *this = std::move(out);
}

void Bitmap::fill_rect(int left, int top, int right, int bottom, COLORREF c)
{
    if (!m_dc) return;
    const RECT r{left, top, right, bottom};
    HBRUSH brush = CreateSolidBrush(c);
    FillRect(m_dc, &r, brush);
    DeleteObject(brush);
}

void Bitmap::frame_rect(int left, int top, int right, int bottom, COLORREF c)
{
    if (!m_dc) return;
    const RECT r{left, top, right, bottom};
    HBRUSH brush = CreateSolidBrush(c);
    FrameRect(m_dc, &r, brush);
    DeleteObject(brush);
}

void Bitmap::bit_blt(int x, int y, int w, int h, const Bitmap &src, int sx, int sy, DWORD rop)
{
    if (m_dc && src.m_dc) BitBlt(m_dc, x, y, w, h, src.m_dc, sx, sy, rop);
}

void Bitmap::stretch_blt(int x, int y, int w, int h, const Bitmap &src, int sx, int sy, int sw,
                         int sh, DWORD rop)
{
    if (!m_dc || !src.m_dc) return;
    SetStretchBltMode(m_dc, COLORONCOLOR);
    StretchBlt(m_dc, x, y, w, h, src.m_dc, sx, sy, sw, sh, rop);
}

void Bitmap::transparent_blt(int x, int y, int w, int h, const Bitmap &src, int sx, int sy,
                             int sw, int sh, COLORREF transparent)
{
    if (m_dc && src.m_dc)
        TransparentBlt(m_dc, x, y, w, h, src.m_dc, sx, sy, sw, sh, transparent);
}

void Bitmap::draw(int x, int y, const Bitmap &src)
{
    bit_blt(x, y, src.width(), src.height(), src, 0, 0);
}

void Bitmap::draw_transparent(int x, int y, const Bitmap &src)
{
    if (!src.empty()) draw_transparent(x, y, src, src.pixel(0, src.height() - 1));
}

void Bitmap::draw_transparent(int x, int y, const Bitmap &src, COLORREF transparent)
{
    transparent_blt(x, y, src.width(), src.height(), src, 0, 0, src.width(), src.height(),
                    transparent);
}

std::vector<uint8_t> Bitmap::to_rgb() const
{
    std::vector<uint8_t> out(static_cast<size_t>(m_width) * m_height * 3);
    if (empty()) return out;
    Bitmap tmp(m_width, m_height, 24);
    tmp.bit_blt(0, 0, m_width, m_height, *this, 0, 0);
    size_t o = 0;
    for (int y = 0; y < m_height; ++y) {
        const uint8_t *row = tmp.scanline(y);
        for (int x = 0; x < m_width; ++x, o += 3) {
            out[o] = row[x * 3 + 2];
            out[o + 1] = row[x * 3 + 1];
            out[o + 2] = row[x * 3];
        }
    }
    return out;
}

} // namespace gc
