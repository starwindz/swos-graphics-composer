// amiga_palette.cpp -- see amiga_palette.h.
#include "amiga_palette.h"

#include "globals.h"
#include "pitch_encoder.h"
#include "rtl.h"

#include <cstdlib>

namespace gc {

AmigaPaletteConverter gAmigaPaletteConverter;

namespace {

// NOTE(port): the original wrote past the scan lines of a wrong-sized bitmap.
void require_pitch(const Bitmap &bmp, int bpp)
{
    if (bmp.width() < 672 || bmp.height() < 880 || bmp.bpp() != bpp)
        throw Error("Scan line index out of range (expected a 672x880 pitch bitmap)");
}

} // namespace

void AmigaPaletteConverter::init() { convTableCreated = false; }

void AmigaPaletteConverter::close() { }

void AmigaPaletteConverter::loadPalette()
{
    Bitmap bmp;

    bmp.load(gCurDir + "\\engine\\palettes\\normal.bmp");
    pal256 = bmp.palette();

    bmp.load(gCurDir + "\\engine\\palettes\\amiga\\template.bmp");
    const Palette p = bmp.palette();
    for (int i = 0; i < 16; ++i) pal16[i] = p[i];

    for (int i = 0; i <= 255; ++i) convTable[i] = getNearestPal(i);
    convTable[80] = 8;
    convTable[81] = 8;
}

int AmigaPaletteConverter::getDistance(PALETTEENTRY p1, PALETTEENTRY p2)
{
    const int r = std::abs(p1.peRed - p2.peRed);
    const int g = std::abs(p1.peGreen - p2.peGreen);
    const int b = std::abs(p1.peBlue - p2.peBlue);
    return r * r + g * g + b * b;
}

int AmigaPaletteConverter::getNearestPal(int i)
{
    int minDistance = 200000;
    int pIndex = 0;
    for (int j = 0; j <= 15; ++j) {
        const int distance = getDistance(pal256[i], pal16[j]);
        if (distance <= minDistance) {  // the last of equally near entries wins
            pIndex = j;
            minDistance = distance;
        }
    }
    return pIndex;
}

int AmigaPaletteConverter::searchPal256Index(int c)
{
    return searchPal256IndexRGB(GetRValue(c), GetGValue(c), GetBValue(c));
}

int AmigaPaletteConverter::searchPal256IndexRGB(int r, int g, int b)
{
    for (int k = 0; k <= 255; ++k)
        if (r == pal256[k].peRed && g == pal256[k].peGreen && b == pal256[k].peBlue) return k;
    return 0;
}

void AmigaPaletteConverter::convertOld1(const Bitmap &bmp256, Bitmap &bmp16)
{
    Bitmap src(bmp256);
    src.set_pixel_format(32);
    bmp16.load(gCurDir + "\\engine\\palettes\\amiga\\normal.bmp");
    bmp16.set_pixel_format(32);
    require_pitch(src, 32);
    require_pitch(bmp16, 32);

    // Convert palette
    for (int y = 0; y < 880; ++y) {
        const uint8_t *row256 = src.scanline(y);
        uint8_t *row16 = bmp16.scanline(y);
        for (int x = 0; x < 672; ++x) {
            const int p256Index = searchPal256IndexRGB(row256[x * 4 + 2], row256[x * 4 + 1],
                                                       row256[x * 4]);
            const int p16Index = convTable[p256Index];
            row16[x * 4 + 2] = pal16[p16Index].peRed;
            row16[x * 4 + 1] = pal16[p16Index].peGreen;
            row16[x * 4] = pal16[p16Index].peBlue;
        }
    }
}

void AmigaPaletteConverter::convertOld2(Bitmap &bmp16)
{
    Bitmap bmp;
    bmp.load(gCurDir + "\\engine\\palettes\\amiga\\template.bmp");
    require_pitch(bmp, 8);
    require_pitch(gPitchEncoder.bmpRender, 8);

    // Convert palette
    for (int y = 0; y < 880; ++y) {
        const uint8_t *row256 = gPitchEncoder.bmpRender.scanline(y);
        uint8_t *row = bmp.scanline(y);
        for (int x = 0; x < 672; ++x) row[x] = static_cast<uint8_t>(convTable[row256[x]]);
    }

    gPitchEncoder.bmpRender = bmp;
    bmp16 = bmp;
}

void AmigaPaletteConverter::convert(Bitmap &bmp16)
{
    require_pitch(gPitchEncoder.bmpRender, 8);

    // Convert palette
    for (int y = 0; y < 880; ++y) {
        uint8_t *row = gPitchEncoder.bmpRender.scanline(y);
        for (int x = 0; x < 672; ++x) row[x] = static_cast<uint8_t>(convTable[row[x]]);
    }

    bmp16 = gPitchEncoder.bmpRender;
}

} // namespace gc
