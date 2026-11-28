// pitch_encoder.h -- TPitchEncoder and TPaletteChanger.
#pragma once

#include "bitmap.h"
#include "globals.h"

namespace gc {

// TfrmMain.getUncoloredName.
std::string getUncoloredName(const std::string &a);

class PitchEncoder {
public:
    Bitmap bmpRender;

    void init();
    void close();
    void reset();
    void clear();
    // pls is passed by value: shadow adjustment replaces it locally, as in Delphi.
    void render(int lIdx, PitchLayerSetup pls);
    void renderMute(int pIdx, int lIdx, PitchLayerSetup pls);
    void putFlags();
};

class PaletteChanger {
public:
    Palette pitchPalettes[7]{};

    void load();
    void setPalette(Bitmap &bmp, int idx);
};

extern PitchEncoder gPitchEncoder;
extern PaletteChanger gPaletteChanger;

} // namespace gc
