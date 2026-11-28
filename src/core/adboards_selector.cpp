// adboards_selector.cpp -- see adboards_selector.h.
#include "adboards_selector.h"

#include "rtl.h"

#include <charconv>

namespace gc {

AdboardsSelectorOnPitch gAdboardsSelectorOnPitch;

void AdboardsSelectorOnPitch::init()
{
    cnt = 0;

    const float rTbl[6] = {0.0f, 0.2f, 0.4f, 0.6f, 0.8f, 1.0f};
    const float gTbl[6] = {1.0f, 0.8f, 0.6f, 0.4f, 0.2f, 0.0f};
    const float bTbl[6] = {1.0f, 0.8f, 0.6f, 0.4f, 0.2f, 0.0f};

    for (int i = 0; i < 12; ++i) {
        const int k = i < 6 ? i : 11 - i;  // up the table, then back down
        colorArray[i].rgbtRed = static_cast<BYTE>(255.0 * rTbl[k]);
        colorArray[i].rgbtGreen = static_cast<BYTE>(255.0 * gTbl[k]);
        colorArray[i].rgbtBlue = static_cast<BYTE>(255.0 * bTbl[k]);
    }

    // init for other component detection
    layerSelectorSetupCnt = 11;
    //                        x    y    w    h   plsId
    layerSelectorSetup[0] = {11, 368, 21, 68, 14, "benches"};
    layerSelectorSetup[1] = {11, 464, 21, 68, 14, "benches"};
    layerSelectorSetup[2] = {32, 372, 32, 64, 15, "coaching-lines"};
    layerSelectorSetup[3] = {32, 468, 32, 64, 15, "coaching-lines"};
    layerSelectorSetup[4] = {32, 438, 32, 30, 16, "bench-staffs"};
    layerSelectorSetup[5] = {300, 106, 73, 24, 17, "goal-net"};
    layerSelectorSetup[6] = {300, 752, 73, 24, 17, "goal-net"};
    layerSelectorSetup[7] = {0, 16, 672, 48, 18, "crowd"};
    layerSelectorSetup[8] = {0, 816, 672, 48, 18, "crowd"};
    layerSelectorSetup[9] = {0, 64, 672, 25, 19, "staffs-top"};
    layerSelectorSetup[10] = {0, 808, 672, 8, 20, "staffs-bottom"};
}

void AdboardsSelectorOnPitch::close() { }

void AdboardsSelectorOnPitch::setup(float sFactor, int pIdx)
{
    if (sFactor == 0) {
        const std::string &itm = cmbPreviewPitchScaleFactor;
        const int p = pos("X", itm);
        const std::string num = copy_str(itm, 1, p - 1);
        float value = 0;
        const auto res = std::from_chars(num.data(), num.data() + num.size(), value);
        if (res.ec != std::errc() || res.ptr != num.data() + num.size())
            throw Error("'" + num + "' is not a valid floating point value");
        scaleFactor = value;
    } else {
        scaleFactor = sFactor;
    }

    if (pIdx < 0 || pIdx >= MAX_PITCH) throw Error("Pitch number out of range");
    for (int i = 0; i < 8; ++i) {
        adboardsPosInfo[i].setup(gPitchLayerSetup[pIdx][i + 6]);
        adboardsPosInfo[i].load();
    }
}

void AdboardsSelectorOnPitch::getAdboard(int cx, int cy)
{
    const double scale = scaleFactor;
    const auto scaled = [scale](int v) { return static_cast<int>(v * scale); };

    selectedLayerIndex = -1;
    selectedAdboardIndex = -1;

    selectedOtherLayerIndex = -1;

    int ox = 0, oy = 0, w = 0, h = 0;

    for (int i = 0; i < 8 && selectedLayerIndex == -1; ++i) {
        if (adboardsPosInfo[i].pitchLayerSetup.selectedFile == "blank") continue;

        const bool vertical = i >= 2 && i <= 5;
        const int w0 = vertical ? 6 : 128;
        const int h0 = vertical ? 128 : 6;
        const int num = i == 0 || i == 7 ? 3 : 2;

        for (int j = 0; j < num; ++j) {
            const AdboardSetup &a = adboardsPosInfo[i].adboardSetups[j];
            ox = scaled(a.tarX + a.offsetX);
            oy = scaled(a.tarY + a.offsetY);
            w = scaled(w0);
            h = scaled(h0);

            if (cx >= ox && cx <= ox + w && cy >= oy && cy <= oy + h) {
                selectedLayerIndex = i;
                selectedAdboardIndex = j;
                break;
            }
        }
    }

    const auto show = [&](const std::string &name) {
        shapeCursor.Visible = true;
        shapeCursor.Hint =
            name + " detected.\r\nClick right mouse button to select this component.";
        shapeCursor.ShowHint = true;
        timer.Enabled = true;

        shapeCursor.Left = ox - 2 - static_cast<int>(hScrollPosition);
        shapeCursor.Top = oy - 2 - static_cast<int>(vScrollPosition);
        shapeCursor.Width = w + 4;
        shapeCursor.Height = h + 4;
    };

    if (selectedLayerIndex != -1 && selectedAdboardIndex != -1) {
        show("Adboard");
        return;
    }

    // other component search
    for (int i = 0; i < layerSelectorSetupCnt; ++i) {
        const LayerSelectorSetup &s = layerSelectorSetup[i];
        ox = scaled(s._x);
        oy = scaled(s._y);
        w = scaled(s._w);
        h = scaled(s._h);

        if (cx >= ox && cx <= ox + w && cy >= oy && cy <= oy + h) {
            selectedOtherLayerIndex = s.plsId;
            selectedOtherLayerSubFolder = s.plsSubFolder;
            show(selectedOtherLayerSubFolder);
            return;
        }
    }

    shapeCursor.Visible = false;
    shapeCursor.ShowHint = false;
    timer.Enabled = false;
}

void AdboardsSelectorOnPitch::animateCursor()
{
    ++cnt;
    if (cnt > 11) cnt = 0;

    shapeCursor.PenColor = RGB(colorArray[cnt].rgbtRed, colorArray[cnt].rgbtGreen,
                               colorArray[cnt].rgbtBlue);
}

} // namespace gc
