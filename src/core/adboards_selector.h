// adboards_selector.h -- TAdboardsSelectorOnPitch: finds the component under
// the mouse on the pitch preview. The cursor shape and its timer are plain
// state which the UI displays.
#pragma once

#include "adboard.h"

#include <string>

namespace gc {

// TLayerSelectorSetup
struct LayerSelectorSetup {
    int _x = 0, _y = 0, _w = 0, _h = 0;
    int plsId = 0;
    std::string plsSubFolder;
};

// shpPitchPreview
struct ShapeCursor {
    bool Visible = false;
    bool ShowHint = false;
    std::string Hint = "Right click to show options";
    // relative to the preview viewport, in screen pixels
    int Left = 216, Top = 104, Width = 97, Height = 57;
    COLORREF PenColor = RGB(255, 255, 0);
};

// timPitchPreview (interval 150 ms): while Enabled the UI calls animateCursor().
struct SelectorTimer {
    bool Enabled = false;
    int Interval = 150;
};

class AdboardsSelectorOnPitch {
public:
    AdboardEncoder adboardsPosInfo[8];  // layers 6..13 of the pitch last set up
    float scaleFactor = 1.0f;

    // Inputs the UI keeps up to date: the text of cmbPreviewPitchScaleFactor
    // ("1X", "1.25X", ...) and imgPitchPreview.HScroll/VScroll.Position.
    std::string cmbPreviewPitchScaleFactor = "1X";
    float hScrollPosition = 0.0f;
    float vScrollPosition = 0.0f;

    // Outputs
    ShapeCursor shapeCursor;
    SelectorTimer timer;

    int selectedLayerIndex = -1;      // 0..7 = layer 6..13
    int selectedAdboardIndex = -1;    // 0..2
    int selectedOtherLayerIndex = -1; // pitch layer index of another component
    std::string selectedOtherLayerSubFolder;

    RGBTRIPLE colorArray[12]{};
    int cnt = 0;

    LayerSelectorSetup layerSelectorSetup[20];
    int layerSelectorSetupCnt = 0;

    AdboardsSelectorOnPitch() { init(); }

    void init();
    void close();
    // sFactor 0 takes the factor from cmbPreviewPitchScaleFactor. Loads the .ads
    // files of the eight adboard layers (creating missing ones).
    void setup(float sFactor, int pIdx);
    // (cx, cy): mouse position in the scaled image, i.e. including the scroll offset.
    void getAdboard(int cx, int cy);
    void animateCursor();
};

extern AdboardsSelectorOnPitch gAdboardsSelectorOnPitch;

} // namespace gc
