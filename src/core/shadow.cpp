// shadow.cpp -- TShadowEncoder and TShadowMaker (analysis_u.pas).
#include "shadow.h"

#include "rtl.h"

#include <algorithm>

namespace gc {

ShadowEncoder gShadowEncoder;
ShadowMaker gShadowMaker;

namespace {

// Number of bytes from the start of row y to the end of the bitmap's pixel
// buffer (rows are stored bottom-up, so row 0 is the last one in memory).
int bytes_from_row(const Bitmap &bmp, int y) { return (y + 1) * bmp.stride(); }

std::string shadow_file_name(const PitchLayerSetup &pls)
{
    return gCurDir + "\\engine\\component\\misc\\shadow\\" + pls.subFolder + "-" +
           pls.selectedFile + ".bmp";
}

std::string shadow_color_name(int shadowColor)
{
    switch (shadowColor) {
    case 0: return "none";
    case 1: return "green";
    case 2: return "gray";
    case 3: return "blue";
    case 4: return "red";
    default: return "none";
    }
}

// The part save and saveMute share: the file name with the colour tag.
std::string tagged_name(const std::string &srcSelected, const std::string &col)
{
    const int p1 = pos("[", srcSelected);
    if (p1 == 0) return srcSelected + "-" + "[" + col + "]";
    return copy_str(srcSelected, 1, p1 - 2) + "-" + "[" + col + "]";
}

void copy_tagged_layer(const PitchLayerSetup &pls, const std::string &srcSelected,
                       const std::string &tarSelected)
{
    const std::string dir = gCurDir + "\\engine\\component\\" + pls.folder + "\\" +
                            pls.subFolder + "\\" + pls.subFolder + "-";
    copy_file(dir + srcSelected + ".bmp", dir + tarSelected + ".bmp", false);
}

} // namespace

// --- TShadowEncoder ------------------------------------------------------

void ShadowEncoder::draw(Bitmap &bmp, const PitchLayerSetup &pls)
{
    if (pls.selectedFile == "blank") return;

    // Load Palette
    loadPalette();

    // Load Shadow Pixel Array (16 x 16)
    const std::string fn = shadow_file_name(pls);
    if (!file_exists(fn)) {
        host().show_message(fn + " not found");
        return;
    }
    Bitmap bmpShadow;
    bmpShadow.load(fn);

    // Make Shadow Effect
    //// WARNING
    // Top and Bottom crowd pattern should be removed for shadow masking
    for (int j = 4; j <= 51; ++j) {
        for (int i = 0; i <= 41; ++i) {
            for (int n = 0; n <= 15; ++n) {
                for (int m = 0; m <= 15; ++m) {
                    const int x = i * 16 + m;
                    const int y = j * 16 + n;

                    const int p = searchPalNo(static_cast<int>(bmp.pixel(x, y)));
                    const COLORREF _c = bmpShadow.pixel(x, y);
                    const int _p = searchPalNo(static_cast<int>(_c));
                    if (_p == 0) continue;

                    auto put = [&](int idx) {
                        bmp.set_pixel(x, y, static_cast<COLORREF>(getColor(idx)));
                    };

                    //// SHADOW COLOR CONVERSION
                    // 0, 7, 9 -> Shadow Pattern Color (Pitch Grass Color -> Shadow Pattern Color)
                    if (p == 0 || p == 7 || p == 9 || p == 79) bmp.set_pixel(x, y, _c);

                    if (j == 51) continue;

                    if (p == 193) put(36);   // Light Wood -> Dark Wood
                    if (p == 36) put(132);   // Dark Wood -> Darkest Wood
                    if (p == 2) put(118);    // White -> Gray
                    if (p == 54 || p == 55) put(118);             // Gray-like -> Gray
                    if (p == 56 || p == 34 || p == 58) put(55);   // Gray-like -> Gray-like
                    if (p == 113) put(51);   // Gray-like -> Dark Gray-like
                    if (p == 183) put(182);  // Gray-like -> Dark Gray-like
                    if (p == 10) put(170);   // Red -> Dark Red
                    if (p == 15) put(41);    // Yellow -> Dark Yellow
                    if (p == 14) put(174);   // Green -> Dark Green
                    if (p == 11) put(72);    // Light Blue -> Dark Blue
                    // Goal Net Green-like -> Goal Net Dark Green-like
                    if (p == 81) put(80);
                    if (p == 80) put(135);
                }
            }
        }
    }
}

void ShadowEncoder::drawQuick(Bitmap &bmp, const PitchLayerSetup &pls)
{
    if (pls.selectedFile == "blank") return;

    // Load Palette
    loadPalette();

    // Load Shadow Pixel Array (16 x 16)
    const std::string fn = shadow_file_name(pls);
    if (!file_exists(fn)) {
        host().show_message(fn + " not found");
        return;
    }
    Bitmap bmpShadow;
    bmpShadow.load(fn);

    // Raw scan line bytes, as in Delphi: no look at either bitmap's pixel
    // format. (Some shadow files are 4-bit; their bytes are then read past the
    // end of the row, into the row above, exactly as the original did.)
    uint8_t *row[880];
    const uint8_t *rowShadow[880];
    for (int j = 0; j < 880; ++j) {
        row[j] = bmp.scanline(j);  // throws like Delphi when the bitmap is too small
        rowShadow[j] = bmpShadow.scanline(j);
    }

    // Make Shadow Effect
    //// WARNING
    // Top and Bottom crowd pattern should be removed for shadow masking
    for (int j = 4; j <= 51; ++j) {
        for (int i = 0; i <= 41; ++i) {
            for (int n = 0; n <= 15; ++n) {
                for (int m = 0; m <= 15; ++m) {
                    const int x = i * 16 + m;
                    const int y = j * 16 + n;

                    // NOTE(port): guard against reading or writing outside the
                    // pixel buffers (only possible with absurdly narrow files).
                    if (x >= bytes_from_row(bmp, y) || x >= bytes_from_row(bmpShadow, y))
                        continue;

                    const int p = row[y][x];
                    const int _p = rowShadow[y][x];

                    if (_p == 0) continue;

                    //// SHADOW COLOR CONVERSION
                    // 0, 7, 9 -> Shadow Pattern Color (Pitch Grass Color -> Shadow Pattern Color)
                    if (p == 0 || p == 7 || p == 9 || p == 79)
                        row[y][x] = static_cast<uint8_t>(_p);

                    if (j == 51) continue;

                    if (p == 193) row[y][x] = 36;   // Light Wood -> Dark Wood
                    if (p == 36) row[y][x] = 132;   // Dark Wood -> Darkest Wood
                    if (p == 2) row[y][x] = 118;    // White -> Gray
                    if (p == 54 || p == 55) row[y][x] = 118;            // Gray-like -> Gray
                    if (p == 56 || p == 34 || p == 58) row[y][x] = 55;  // Gray-like -> Gray-like
                    if (p == 113) row[y][x] = 51;   // Gray-like -> Dark Gray-like
                    if (p == 183) row[y][x] = 182;  // Gray-like -> Dark Gray-like
                    if (p == 10) row[y][x] = 170;   // Red -> Dark Red
                    if (p == 15) row[y][x] = 41;    // Yellow -> Dark Yellow
                    if (p == 14) row[y][x] = 174;   // Green -> Dark Green
                    if (p == 11) row[y][x] = 72;    // Light Blue -> Dark Blue
                    // Goal Net Green-like -> Goal Net Dark Green-like
                    if (p == 81) row[y][x] = 80;
                    if (p == 80) row[y][x] = 135;
                }
            }
        }
    }
}

int ShadowEncoder::getColor(int p)
{
    return static_cast<int>(
            RGB(pitchPalette[p].peRed, pitchPalette[p].peGreen, pitchPalette[p].peBlue));
}

void ShadowEncoder::loadPalette()
{
    Bitmap bmp;
    bmp.load(gCurDir + "\\engine\\palettes\\normal.bmp");
    pitchPalette = bmp.palette();
}

int ShadowEncoder::searchPalNo(int c)
{
    const int r = GetRValue(c);
    const int g = GetGValue(c);
    const int b = GetBValue(c);

    for (int k = 0; k <= 255; ++k) {
        if (r == pitchPalette[k].peRed && g == pitchPalette[k].peGreen &&
            b == pitchPalette[k].peBlue)
            return k;
    }
    return -1;
}

// --- TShadowMaker --------------------------------------------------------

void ShadowMaker::shadowBlt(const PitchLayerSetup &pls, Bitmap &tarBmp, const Bitmap &srcBmp)
{
    setup(pls);
    load();

    if (shadowColor == 1) {  // Green
        tarBmp.transparent_blt(0, 0, 672, 880, srcBmp, 0, 0, 672, 880, RGB(112, 144, 0));
    }
    // NOTE(port): for every other colour the original exits here; the per-pixel
    // recolouring that followed the `exit` was dead code.
}

void ShadowMaker::getFromUI() { shadowColor = gMainControls.cmbShadowColor; }

void ShadowMaker::initData() { shadowColor = 1; }

// The colour is encoded in the file name, "name-[gray]"; .sdc files are no
// longer read or written by the original.
void ShadowMaker::load()
{
    const PitchLayerSetup &pls = pitchLayerSetup;

    const int p1 = pos("[", pls.selectedFile);
    const int p2 = pos("]", pls.selectedFile);
    if (p1 == 0) {
        shadowColor = 1;
        return;
    }
    const std::string col = copy_str(pls.selectedFile, p1 + 1, p2 - p1 - 1);
    if (col == "none") shadowColor = 0;
    else if (col == "green") shadowColor = 1;
    else if (col == "gray") shadowColor = 2;
    else if (col == "blue") shadowColor = 3;
    else if (col == "red") shadowColor = 4;
    else shadowColor = 0;
}

void ShadowMaker::save(int lIdx, bool uiUpdate)
{
    const std::string col = shadow_color_name(shadowColor);

    const PitchLayerSetup pls = pitchLayerSetup;
    const std::string srcSelected = pls.selectedFile;
    const std::string tarSelected = tagged_name(srcSelected, col);

    if (srcSelected == tarSelected) return;
    if (pos("[", srcSelected) == 0 && pos("[green]", tarSelected) > 0) return;

    copy_tagged_layer(pls, srcSelected, tarSelected);

    // for UI
    const int pIdx = gMainControls.cmbPitchNo;
    // NOTE(port): the original indexed the array even with no layer selected.
    if (pIdx >= 0 && pIdx < MAX_PITCH && lIdx >= 0 && lIdx < MAX_PITCH_LAYER)
        gPitchLayerSetup[pIdx][lIdx].selectedFile = tarSelected;
    gCurrentPitchLayerSetup.selectedFile = tarSelected;

    // for internal
    pitchLayerSetup.selectedFile = tarSelected;

    if (uiUpdate) {
        host().update_pitch_layer_item(gMainControls.lvwPitchLayerSetup);
        host().pitch_layer_exit();
        host().pitch_layer_virtual_exit();
        host().pitch_layer_click();
    }
}

void ShadowMaker::saveMute(int pIdx, int lIdx, bool uiUpdate)
{
    const std::string col = shadow_color_name(shadowColor);

    const PitchLayerSetup pls = pitchLayerSetup;
    const std::string srcSelected = pls.selectedFile;
    const std::string tarSelected = tagged_name(srcSelected, col);

    if (srcSelected == tarSelected) return;

    copy_tagged_layer(pls, srcSelected, tarSelected);

    // for UI
    if (pIdx >= 0 && pIdx < MAX_PITCH && lIdx >= 0 && lIdx < MAX_PITCH_LAYER)
        gPitchLayerSetup[pIdx][lIdx].selectedFile = tarSelected;
    gCurrentPitchLayerSetup.selectedFile = tarSelected;

    // for internal
    pitchLayerSetup.selectedFile = tarSelected;

    if (uiUpdate) {
        host().update_pitch_layer_item(gMainControls.lvwPitchLayerSetup);
        host().pitch_layer_exit();
        host().pitch_layer_virtual_exit();
        host().pitch_layer_click();
    }
}

void ShadowMaker::setToUI()
{
    gMainControls.cmbShadowColor = shadowColor;
    host().main_controls_changed();
}

void ShadowMaker::setup(const PitchLayerSetup &pls) { pitchLayerSetup = pls; }

bool ShadowMaker::layerCheck(const PitchLayerSetup &pls)
{
    return pos("benches", pls.subFolder) > 0 || pos("coaching-lines", pls.subFolder) > 0 ||
           pos("bench-staffs", pls.subFolder) > 0 || pos("goal-net", pls.subFolder) > 0 ||
           pos("crowd", pls.subFolder) > 0 || pos("staffs-top", pls.subFolder) > 0 ||
           pos("staffs-bottom", pls.subFolder) > 0;
}

bool ShadowMaker::layerCheckForAdjustColor(const PitchLayerSetup &pls)
{
    return pos("benches", pls.subFolder) > 0 || pos("coaching-lines", pls.subFolder) > 0 ||
           pos("bench-staffs", pls.subFolder) > 0 || pos("crowd", pls.subFolder) > 0 ||
           pos("staffs-top", pls.subFolder) > 0 || pos("staffs-bottom", pls.subFolder) > 0;
}

// pIdx is the shadow colour. Works on the raw scan line bytes, one per column,
// whatever the pixel format, as the original did.
void ShadowMaker::replaceShadowColorInBitmap(Bitmap &bitmap, int pIdx)
{
    uint8_t from80, from81;
    switch (pIdx) {
    case 0: from80 = 0; from81 = 0; break;      // None
    case 2: from80 = 50; from81 = 181; break;   // Gray
    case 3: from80 = 199; from81 = 202; break;  // Blue
    case 4: from80 = 132; from81 = 44; break;   // Red
    default: return;                            // Green: unchanged
    }

    for (int y = 0; y < bitmap.height(); ++y) {
        uint8_t *row = bitmap.scanline(y);
        // NOTE(port): below 8 bits per pixel the original ran past the end of
        // the row; on the top row that was past the end of the bitmap.
        const int width = std::min(bitmap.width(), bytes_from_row(bitmap, y));
        for (int x = 0; x < width; ++x) {
            if (row[x] == 80) row[x] = from80;
            if (row[x] == 81) row[x] = from81;
        }
    }
}

void ShadowMaker::adjustColor()
{
    const RGBTRIPLE c = gOuterColor;
    if (c.rgbtRed > c.rgbtGreen && c.rgbtRed > c.rgbtBlue) shadowColor = 4;        // Red
    else if (c.rgbtBlue > c.rgbtRed && c.rgbtBlue > c.rgbtGreen) shadowColor = 3;  // Blue
    else if (c.rgbtRed == c.rgbtGreen) shadowColor = 2;                            // Gray
    else shadowColor = 1;                                                          // Green
}

} // namespace gc
