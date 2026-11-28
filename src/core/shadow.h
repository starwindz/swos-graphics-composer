// shadow.h -- TShadowEncoder and TShadowMaker.
#pragma once

#include "bitmap.h"
#include "globals.h"

namespace gc {

class ShadowEncoder {
public:
    void draw(Bitmap &bmp, const PitchLayerSetup &pls);
    void drawQuick(Bitmap &bmp, const PitchLayerSetup &pls);

private:
    Palette pitchPalette{};
    int searchPalNo(int c);
    int getColor(int p);
    void loadPalette();
};

class ShadowMaker {
public:
    int shadowColor = 0;
    bool enabled = false;
    PitchLayerSetup pitchLayerSetup;  // interface

    void setup(const PitchLayerSetup &pls);
    void initData();
    void load();                                   // load from .sdc
    void save(int lIdx, bool uiUpdate);            // save to .sdc
    void saveMute(int pIdx, int lIdx, bool uiUpdate);
    void shadowBlt(const PitchLayerSetup &pls, Bitmap &tarBmp, const Bitmap &srcBmp);
    void setToUI();    // writes gMainControls.cmbShadowColor etc.
    void getFromUI();
    bool layerCheck(const PitchLayerSetup &pls);
    bool layerCheckForAdjustColor(const PitchLayerSetup &pls);
    void replaceShadowColorInBitmap(Bitmap &bitmap, int pIdx);
    void adjustColor();
};

extern ShadowEncoder gShadowEncoder;
extern ShadowMaker gShadowMaker;

} // namespace gc
