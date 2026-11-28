// amiga_palette.h -- TAmigaPaletteConverter (analysis_u.pas): maps the 256
// colour PC pitch onto the 16 colour Amiga palette.
#pragma once

#include "bitmap.h"

namespace gc {

class AmigaPaletteConverter {
public:
    void init();
    void close();

    void loadPalette();  // engine\palettes\normal.bmp and amiga\template.bmp
    int getDistance(PALETTEENTRY p1, PALETTEENTRY p2);
    int getNearestPal(int i);
    int searchPal256Index(int c);  // c is a COLORREF
    int searchPal256IndexRGB(int r, int g, int b);

    void convertOld1(const Bitmap &bmp256, Bitmap &bmp16);
    // Converts gPitchEncoder.bmpRender in place; bmp16 receives a copy for the
    // Amiga preview.
    void convertOld2(Bitmap &bmp16);
    void convert(Bitmap &bmp16);

private:
    Palette pal256{};
    Palette pal16{};
    int convTable[256]{};
    bool convTableCreated = false;
};

extern AmigaPaletteConverter gAmigaPaletteConverter;

} // namespace gc
