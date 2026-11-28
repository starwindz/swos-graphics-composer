// adboard.cpp -- see adboard.h.
#include "adboard.h"

#include "adboard_ops.h"
#include "project.h"
#include "rtl.h"

#include <algorithm>
#include <cstring>
#include <random>

namespace gc {

AdboardEncoder gAdboardEncoder;
RandomAdboardPool gRandomAdboardPool;
AdboardSetupForm gAdboardSetupForm;

namespace {

// Delphi Math.RandomRange: [from, to).
int random_range(int from, int to)
{
    static std::mt19937 engine{std::random_device{}()};
    const int low = std::min(from, to);
    const int high = std::max(from, to);
    if (low == high) return low;
    return std::uniform_int_distribution<int>(low, high - 1)(engine);
}

RGBTRIPLE triple(int r, int g, int b)
{
    RGBTRIPLE c;
    c.rgbtRed = static_cast<BYTE>(r);
    c.rgbtGreen = static_cast<BYTE>(g);
    c.rgbtBlue = static_cast<BYTE>(b);
    return c;
}

COLORREF color_of(RGBTRIPLE c) { return RGB(c.rgbtRed, c.rgbtGreen, c.rgbtBlue); }

// 'adboards-normal', 'adboards-top', 'adboards-bottom', 'adboards-bottom-2'
bool is_horizontal(const std::string &sub)
{
    return sub == "adboards-normal" || sub == "adboards-top" || sub == "adboards-bottom" ||
           sub == "adboards-bottom-2";
}
bool is_left(const std::string &sub)
{
    return sub == "adboards-left-top" || sub == "adboards-left-bottom";
}
bool is_right(const std::string &sub)
{
    return sub == "adboards-right-top" || sub == "adboards-right-bottom";
}

int adboard_count(const std::string &sub)
{
    return sub == "adboards-normal" || sub == "adboards-bottom-2" ? 3 : 2;
}

// <gCurDir>\engine\component\<folder>\<sub>\<sub>-<selected><ext>
std::string layer_file(const PitchLayerSetup &pls, const char *ext)
{
    return gCurDir + "\\engine\\component\\" + pls.folder + "\\" + pls.subFolder + "\\" +
           pls.subFolder + "-" + pls.selectedFile + ext;
}

// Copies <sub>-default.bmp to <sub>-<selected>.bmp.
// NOTE(port): the original inserts an extra 'field\' before pls.folder (which
// already is 'field'), so the source never exists and CopyFile does nothing;
// draw() then writes the target anyway. Kept as it was.
void copy_default_layer(const PitchLayerSetup &pls)
{
    const std::string base = gCurDir + "\\engine\\component\\field\\" + pls.folder + "\\" +
                             pls.subFolder + "\\" + pls.subFolder + "-";
    copy_file(base + "default.bmp", base + pls.selectedFile + ".bmp", false);
}

// TBitmap32.LoadFromFile: the picture as a 32-bit DIB.
Bitmap load_bitmap32(const std::string &fn)
{
    Bitmap file;
    file.load(fn);
    Bitmap out(file.width(), file.height(), 32);
    out.bit_blt(0, 0, file.width(), file.height(), file, 0, 0);
    return out;
}

// TBitmap32.Rotate90 (clockwise) and Rotate270 (counter-clockwise) into a
// bitmap resized to (height, width).
Bitmap rotate32(const Bitmap &src, int angle)
{
    const int w = src.width();
    const int h = src.height();
    Bitmap dst(h, w, 32);
    for (int y = 0; y < h; ++y) {
        const uint8_t *s = src.scanline(y);
        for (int x = 0; x < w; ++x) {
            const int tx = angle == 90 ? h - 1 - y : y;
            const int ty = angle == 90 ? x : w - 1 - x;
            std::memcpy(dst.scanline(ty) + tx * 4, s + x * 4, 4);
        }
    }
    return dst;
}

// The part bitBltRotate and transparentBltRotate share for angle 90 / 270: the
// w x h source rectangle, rotated.
Bitmap rotated_source(int w, int h, const Bitmap &sBmp, int sx, int sy, int angle)
{
    const std::string dir = gCurDir + "\\engine\\adboards\\";
    Bitmap bmp32_1 = load_bitmap32(dir + (w == 128 ? "blank-128x6.bmp" : "blank-6x128.bmp"));
    bmp32_1.bit_blt(0, 0, w, h, sBmp, sx, sy);
    return rotate32(bmp32_1, angle);
}

} // namespace

// --- TAdboardEncoder -------------------------------------------------------

void AdboardEncoder::init() { }

void AdboardEncoder::close() { }

void AdboardEncoder::setup(const PitchLayerSetup &pls) { pitchLayerSetup = pls; }

void AdboardEncoder::draw()
{
    const PitchLayerSetup pls = pitchLayerSetup;
    const int n = adboard_count(pls.subFolder);

    Bitmap bmpAdboard;
    Bitmap bmpLayer;
    bmpLayer.load(gCurDir + "\\engine\\component\\blank.bmp");

    if (pls.selectedFile != "blank") {
        for (int i = 0; i < n; ++i) {
            const AdboardSetup &a = adboardSetups[i];
            bmpAdboard.load(gCurDir + "\\engine\\adboards\\" + a.srcBmpFilename);

            workAdboard = i;

            bitBltRotate(bmpLayer, a.tarX + a.offsetX, a.tarY + a.offsetY, 128, 6, bmpAdboard,
                         a.srcX, a.srcY, getAngle(pls));

            drawText(bmpLayer, pls);
            drawBackground(bmpLayer, pls);

            drawUpperBorder(bmpLayer, pls);
            drawLowerBorder(bmpLayer, pls);
            drawShadow(bmpLayer, pls);
        }
    }

    bmpLayer.save(layer_file(pls, ".bmp"));
}

void AdboardEncoder::drawBackground(Bitmap &bmp, const PitchLayerSetup &pls)
{
    const AdboardSetup &a = adboardSetups[workAdboard];
    if (pos("-chars-", a.srcBmpFilename) == 0) return;
    if (a.backgroundColor == 0) return;

    const std::string dir = gCurDir + "\\engine\\adboards\\";
    Bitmap bkBmp;
    bkBmp.load(dir + "adboards-chars-background-color.bmp");

    const int idx = a.backgroundColor;
    const int ox = a.tarX + a.offsetX;
    const int oy = a.tarY + a.offsetY;
    const int angle = getAngle(pls);

    Bitmap _bmp;
    if (angle == 0) {
        _bmp.load(dir + "blank-128x6.bmp");
        bitBltRotate(_bmp, 0, 0, 128, 6, bkBmp, 0, 12 * idx, 0);
        _bmp.transparent_blt(0, 0, 128, 6, bmp, ox, oy, 128, 6, RGB(0, 0, 0));
        bmp.bit_blt(ox, oy, 128, 6, _bmp, 0, 0);
    } else if (angle == 270 || angle == 90) {
        _bmp.load(dir + "blank-6x128.bmp");
        bitBltRotate(_bmp, 0, 0, 128, 6, bkBmp, 0, 12 * idx, angle);
        _bmp.transparent_blt(0, 0, 6, 128, bmp, ox, oy, 6, 128, RGB(0, 4, 0));
        bmp.bit_blt(ox, oy, 6, 128, _bmp, 0, 0);
    }
}

void AdboardEncoder::drawFillRect(Bitmap &bmp, int x1, int y1, int x2, int y2, RGBTRIPLE rgbc)
{
    const COLORREF c = color_of(rgbc);
    HPEN pen = CreatePen(PS_SOLID, 1, c);
    HBRUSH brush = CreateSolidBrush(c);
    HGDIOBJ oldPen = SelectObject(bmp.dc(), pen);
    HGDIOBJ oldBrush = SelectObject(bmp.dc(), brush);
    Rectangle(bmp.dc(), x1, y1, x2 + 1, y2 + 1);
    SelectObject(bmp.dc(), oldBrush);
    SelectObject(bmp.dc(), oldPen);
    DeleteObject(brush);
    DeleteObject(pen);
}

void AdboardEncoder::drawLine(Bitmap &bmp, int x1, int y1, int x2, int y2, RGBTRIPLE rgbc)
{
    HPEN pen = CreatePen(PS_SOLID, 1, color_of(rgbc));
    HGDIOBJ old = SelectObject(bmp.dc(), pen);
    MoveToEx(bmp.dc(), x1, y1, nullptr);
    LineTo(bmp.dc(), x2, y2);
    SelectObject(bmp.dc(), old);
    DeleteObject(pen);
}

void AdboardEncoder::drawLowerBorder(Bitmap &bmp, const PitchLayerSetup &pls)
{
    const AdboardSetup &a = adboardSetups[workAdboard];
    if (a.lowerBorderColor == 0) return;

    if (is_horizontal(pls.subFolder)) {
        const int ox = a.tarX + a.offsetX;
        const int oy = a.tarY + 6 + a.offsetY;
        drawLine(bmp, ox, oy, ox + 128, oy, getLowerBorderColor());
    } else if (is_left(pls.subFolder)) {
        const int ox = a.tarX + 6 + a.offsetX;
        const int oy = a.tarY + a.offsetY;
        drawLine(bmp, ox, oy, ox, oy + 128, getLowerBorderColor());
    } else if (is_right(pls.subFolder)) {
        const int ox = a.tarX - 1 + a.offsetX;
        const int oy = a.tarY + a.offsetY;
        drawLine(bmp, ox, oy, ox, oy + 128, getLowerBorderColor());
    }
}

void AdboardEncoder::drawPixel(Bitmap &bmp, int x, int y, RGBTRIPLE rgbc)
{
    bmp.set_pixel(x, y, color_of(rgbc));
}

void AdboardEncoder::drawRect(Bitmap &bmp, int x1, int y1, int x2, int y2, RGBTRIPLE rgbc)
{
    drawLine(bmp, x1, y1, x2, y1, rgbc);
    drawLine(bmp, x2, y1, x2, y2, rgbc);
    drawLine(bmp, x2, y2, x1, y2, rgbc);
    drawLine(bmp, x1, y2, x1, y1, rgbc);
}

void AdboardEncoder::drawShadow(Bitmap &bmp, const PitchLayerSetup &pls)
{
    const AdboardSetup &a = adboardSetups[workAdboard];
    if (a.shadowColor == 0) return;

    if (is_horizontal(pls.subFolder)) {
        const int ox = a.tarX + a.offsetX;
        const int oy = a.tarY + 7 + a.offsetY;
        drawLine(bmp, ox + 1, oy, ox + 1 + 128, oy, getShadowColor1());
        drawLine(bmp, ox + 2, oy + 1, ox + 2 + 128, oy + 1, getShadowColor2());
    } else if (is_left(pls.subFolder)) {
        const int ox = a.tarX + 7 + a.offsetX;
        const int oy = a.tarY + a.offsetY;
        drawLine(bmp, ox, oy + 1, ox, oy + 1 + 128, getShadowColor1());
        drawLine(bmp, ox + 1, oy + 2, ox + 1, oy + 2 + 128, getShadowColor2());
    } else if (is_right(pls.subFolder)) {
        const int ox = a.tarX + a.offsetX;
        const int oy = a.tarY + a.offsetY;
        drawLine(bmp, ox, oy + 128, ox, oy + 128 + 1, getShadowColor1());
        drawLine(bmp, ox + 1, oy + 128, ox + 1, oy + 128 + 2, getShadowColor2());
    }
}

void AdboardEncoder::drawText(Bitmap &bmp, const PitchLayerSetup &pls)
{
    const AdboardSetup &a = adboardSetups[workAdboard];
    if (pos("-chars-", a.srcBmpFilename) == 0) return;

    if (a.textColor != 0) {
        const int ox = a.tarX + a.offsetX;
        const int oy = a.tarY + a.offsetY;
        const int w = getWidth(pls);
        const int h = getHeight(pls);

        for (int j = oy; j <= oy + h; ++j) {
            for (int i = ox; i <= ox + w; ++i) {
                const COLORREF c = bmp.pixel(i, j);
                // Find pixel of text font (white)
                if (GetRValue(c) == 252 && GetGValue(c) == 252 && GetBValue(c) == 252)
                    bmp.set_pixel(i, j, color_of(getTextColor()));
            }
        }
    }
}

void AdboardEncoder::drawUpperBorder(Bitmap &bmp, const PitchLayerSetup &pls)
{
    const AdboardSetup &a = adboardSetups[workAdboard];
    if (a.upperBorderColor == 0) return;

    if (is_horizontal(pls.subFolder)) {
        const int ox = a.tarX + a.offsetX;
        const int oy = a.tarY - 1 + a.offsetY;
        drawLine(bmp, ox, oy, ox + 128, oy, getUpperBorderColor());
    } else if (is_left(pls.subFolder)) {
        const int ox = a.tarX - 1 + a.offsetX;
        const int oy = a.tarY + a.offsetY;
        drawLine(bmp, ox, oy, ox, oy + 128, getUpperBorderColor());
    } else if (is_right(pls.subFolder)) {
        const int ox = a.tarX + 6 + a.offsetX;
        const int oy = a.tarY + a.offsetY;
        drawLine(bmp, ox, oy, ox, oy + 128, getUpperBorderColor());
    }
}

// NOTE(port): in the colour getters an unknown index left the Delphi result
// uninitialised; here it is black.

RGBTRIPLE AdboardEncoder::getBackgroundColor() { return triple(0, 0, 0); }

RGBTRIPLE AdboardEncoder::getBorderColor(int idx)
{
    switch (idx) {
    case 1: return triple(252, 252, 252);  // White
    case 2: return triple(0, 0, 0);        // Black
    case 3: return triple(232, 208, 176);  // White 2
    case 4: return triple(152, 152, 152);  // Gray
    case 5: return triple(0, 0, 252);      // Blue
    case 6: return triple(60, 0, 20);      // Red
    default: return triple(0, 0, 0);       // None
    }
}

void AdboardEncoder::getFromUI()
{
    AdboardSetup &a = adboardSetups[currentAdboard];
    const AdboardSetupForm &f = gAdboardSetupForm;
    a.textColor = f.cmbAdboardSetupTextColor.ItemIndex;
    a.backgroundColor = f.cmbAdboardSetupBackgroundColor.ItemIndex;
    a.upperBorderColor = f.cmbAdboardSetupUpperBorderColor.ItemIndex;
    a.lowerBorderColor = f.cmbAdboardSetupLowerBorderColor.ItemIndex;
    a.shadowColor = f.cmbAdboardSetupShadowColor.ItemIndex;
}

RGBTRIPLE AdboardEncoder::getLowerBorderColor()
{
    return getBorderColor(adboardSetups[workAdboard].lowerBorderColor);
}

RGBTRIPLE AdboardEncoder::getShadowColor1Func(int idx)
{
    switch (idx) {
    case 1: return triple(60, 88, 0);   // Green 1
    case 2: return triple(44, 44, 44);  // Gray 1
    case 3: return triple(0, 0, 52);    // Blue 1
    case 4: return triple(40, 12, 0);   // Red 1
    default: return triple(0, 0, 0);
    }
}

RGBTRIPLE AdboardEncoder::getShadowColor1()
{
    return getShadowColor1Func(adboardSetups[workAdboard].shadowColor);
}

RGBTRIPLE AdboardEncoder::getShadowColor2Func(int idx)
{
    switch (idx) {
    case 1: return triple(72, 108, 0);  // Green 2
    case 2: return triple(56, 56, 56);  // Gray 2
    case 3: return triple(0, 0, 108);   // Blue 2
    case 4: return triple(60, 0, 20);   // Red 2
    default: return triple(0, 0, 0);
    }
}

RGBTRIPLE AdboardEncoder::getShadowColor2()
{
    return getShadowColor2Func(adboardSetups[workAdboard].shadowColor);
}

RGBTRIPLE AdboardEncoder::getTextColor()
{
    switch (adboardSetups[workAdboard].textColor) {
    case 0: return triple(252, 252, 252);  // White
    case 1: return triple(232, 208, 176);  // White 2
    case 2: return triple(152, 152, 152);  // Gray
    case 3: return triple(11, 11, 11);     // Black
    default: return triple(0, 0, 0);
    }
}

RGBTRIPLE AdboardEncoder::getUpperBorderColor()
{
    return getBorderColor(adboardSetups[workAdboard].upperBorderColor);
}

void AdboardEncoder::initData()
{
    // srcBmpFilename, srcX, srcY, tarX, tarY, offsetX, offsetY,
    // textColor, backgroundColor, upperBorderColor, lowerBorderColor, shadowColor
    const auto board = [](int tarX, int tarY, int srcY = 0, int upper = 5) {
        return AdboardSetup{"swos.bmp", 0, srcY, tarX, tarY, 0, 0, 0, 0, upper, 2, 1};
    };
    const auto set = [this](const AdboardSetup &a, const AdboardSetup &b, const AdboardSetup &c) {
        adboardSetups[0] = a;
        adboardSetups[1] = b;
        adboardSetups[2] = c;
    };
    const AdboardSetup none{};
    const std::string &sub = pitchLayerSetup.subFolder;

    if (sub == "adboards-normal")
        set(board(112, 90), board(432, 90), board(272, 90, 18));
    else if (sub == "adboards-top")
        set(board(104, 116 - 4), board(440 - 3, 116 - 4), none);
    else if (sub == "adboards-bottom")
        set(board(104, 780 + 3), board(440 - 3, 780 + 3), none);
    else if (sub == "adboards-bottom-2")
        set(board(112, 801), board(432, 801), board(272, 801, 18, 1));
    else if (sub == "adboards-left-top")
        set(board(69, 112), board(69, 246), none);
    else if (sub == "adboards-left-bottom")
        set(board(69, 528), board(69, 662), none);
    else if (sub == "adboards-right-top")
        set(board(597, 112), board(597, 246), none);
    else if (sub == "adboards-right-bottom")
        set(board(597, 528), board(597, 662), none);
}

void AdboardEncoder::load()
{
    const PitchLayerSetup pls = pitchLayerSetup;
    const std::string fn = layer_file(pls, ".ads");

    if (!file_exists(fn)) {
        initData();
        save();
        return;
    }

    LineReader fp(fn);
    for (AdboardSetup &a : adboardSetups) {
        a.srcBmpFilename = fp.readln();
        a.srcX = fp.read_int();
        a.srcY = fp.read_int();
        a.tarX = fp.read_int();
        a.tarY = fp.read_int();
        a.offsetX = fp.read_int();
        a.offsetY = fp.read_int();

        a.textColor = fp.read_int();
        a.backgroundColor = fp.read_int();
        a.upperBorderColor = fp.read_int();
        a.lowerBorderColor = fp.read_int();
        const std::string dm = fp.readln();
        if (gAdjustObjectShadowColor &&
            (pls.subFolder == "adboards-normal" || pls.subFolder == "adboards-bottom-2"))
            a.shadowColor = gAdjustedAdboardsShadowColor;
        else
            a.shadowColor = str_to_int(dm);
    }
}

void AdboardEncoder::move(int dx, int dy)
{
    AdboardSetup &a = adboardSetups[currentAdboard];
    a.offsetX += dx;
    a.offsetY += dy;

    outX = a.tarX + a.offsetX;
    outY = a.tarY + a.offsetY;
}

void AdboardEncoder::moveReset()
{
    AdboardSetup &a = adboardSetups[currentAdboard];
    a.offsetX = 0;
    a.offsetY = 0;

    outX = a.tarX + a.offsetX;
    outY = a.tarY + a.offsetY;
}

void AdboardEncoder::save()
{
    std::vector<std::string> out;
    for (const AdboardSetup &a : adboardSetups) {
        out.push_back(a.srcBmpFilename);
        for (int v : {a.srcX, a.srcY, a.tarX, a.tarY, a.offsetX, a.offsetY, a.textColor,
                      a.backgroundColor, a.upperBorderColor, a.lowerBorderColor, a.shadowColor})
            out.push_back(int_to_str(v));
    }
    write_lines(layer_file(pitchLayerSetup, ".ads"), out);
}

void AdboardEncoder::setToUI()
{
    const AdboardSetup &a = adboardSetups[currentAdboard];
    AdboardSetupForm &f = gAdboardSetupForm;

    const bool chars = pos("-chars-", a.srcBmpFilename) > 0;
    f.cmbAdboardSetupTextColor.Enabled = chars;
    f.cmbAdboardSetupBackgroundColor.Enabled = chars;

    f.cmbAdboardSetupTextColor.setItemIndex(a.textColor);
    f.cmbAdboardSetupBackgroundColor.setItemIndex(a.backgroundColor);
    f.cmbAdboardSetupUpperBorderColor.setItemIndex(a.upperBorderColor);
    f.cmbAdboardSetupLowerBorderColor.setItemIndex(a.lowerBorderColor);
    f.cmbAdboardSetupShadowColor.setItemIndex(a.shadowColor);
}

// NOTE(port): getAngle/getWidth/getHeight were undefined for a layer that is
// not an adboard layer; here they give 0.

int AdboardEncoder::getAngle(const PitchLayerSetup &pls)
{
    if (is_left(pls.subFolder)) return 270;
    if (is_right(pls.subFolder)) return 90;
    return 0;
}

int AdboardEncoder::getHeight(const PitchLayerSetup &pls)
{
    if (is_horizontal(pls.subFolder)) return 6;
    if (is_left(pls.subFolder) || is_right(pls.subFolder)) return 128;
    return 0;
}

int AdboardEncoder::getWidth(const PitchLayerSetup &pls)
{
    if (is_horizontal(pls.subFolder)) return 128;
    if (is_left(pls.subFolder) || is_right(pls.subFolder)) return 6;
    return 0;
}

void AdboardEncoder::makeRandomOld()
{
    static const char *const fnAdboards[9] = {
        "games.bmp",
        "games-and-movies-and-etc.bmp",
        "games-and-movies-and-etc_II.bmp",
        "companies.bmp",
        "adboards-chars-nx5-0.bmp",
        "adboards-chars-nx5-1.bmp",
        "adboards-chars-nx5-2.bmp",
        "adboards-chars-nx5-3.bmp",
        "adboards-chars-nx5-4.bmp"};

    const PitchLayerSetup pls = pitchLayerSetup;
    const int n = adboard_count(pls.subFolder);

    if (pls.selectedFile == "default" || pls.selectedFile == "blank") return;

    for (int i = 0; i < n; ++i) {
        int fnIdx, xIdx, yIdx;
        for (;;) {
            fnIdx = random_range(0, 9);
            xIdx = random_range(0, 2);
            yIdx = random_range(0, 24);

            if (fnIdx == 1 && xIdx == 1 && yIdx > 10) continue;
            break;
        }

        AdboardSetup &a = adboardSetups[i];
        a.srcBmpFilename = fnAdboards[fnIdx];
        a.srcX = 144 * xIdx;
        a.srcY = 12 * yIdx;

        if (fnIdx >= 2)  // adboard-chars
            a.backgroundColor = random_range(0, 6);
        else
            a.backgroundColor = 0;

        a.upperBorderColor = random_range(1, 6);
        a.lowerBorderColor = random_range(1, 6);
        a.shadowColor = 1;
    }
}

void AdboardEncoder::makeRandom()
{
    const int n = adboard_count(pitchLayerSetup.subFolder);

    for (int i = 0; i < n; ++i) {
        const int r = random_range(0, gRandomAdboardPool.adboardPoolSetupCnt);
        // NOTE(port): an empty pool was an out-of-bounds access.
        if (r >= static_cast<int>(gRandomAdboardPool.adboardPoolSetup.size()))
            throw Error("The pool of random adboards is empty");
        const AdboardSetup &p = gRandomAdboardPool.adboardPoolSetup[static_cast<size_t>(r)];

        AdboardSetup &a = adboardSetups[i];
        a.srcBmpFilename = p.srcBmpFilename;
        a.srcX = p.srcX;
        a.srcY = p.srcY;

        a.backgroundColor = 0;
        a.upperBorderColor = 2;
        a.lowerBorderColor = 2;
        a.shadowColor = 1;
    }
}

void AdboardEncoder::randomizeRevolvingAdboardsSub(int pIdx, int lIdx, bool chk)
{
    PitchLayerSetup pls = gPitchLayerSetup[pIdx][lIdx];

    if (!chk) {
        pls.selectedFile = "blank";

        gPitchLayerSetup[pIdx][lIdx].selectedFile = pls.selectedFile;
        host().update_pitch_layer_item(lIdx);
    } else {
        const std::string selFile =
            gProject.projectName + "-pitch" + int_to_str(pIdx + 1) + "-auto";
        if (pls.selectedFile != selFile) {
            pls.selectedFile = selFile;

            copy_default_layer(pls);

            setup(pls);
            load();
            makeRandom();
            draw();
            save();

            gPitchLayerSetup[pIdx][lIdx].selectedFile = pls.selectedFile;
            host().update_pitch_layer_item(lIdx);
        }
    }
}

void AdboardEncoder::randomizeAdboardsSub(const PitchLayerSetup &pls_, int idx, bool chk)
{
    PitchLayerSetup pls = pls_;
    const int pitchNo = gMainControls.cmbPitchNo;

    if (!chk) {
        pls.selectedFile = "blank";

        gPitchLayerSetup[pitchNo][idx].selectedFile = pls.selectedFile;
        host().update_pitch_layer_item(idx);
    } else {
        const std::string selFile =
            gProject.projectName + "-pitch" + int_to_str(pitchNo + 1) + "-auto";
        if (pls.selectedFile != selFile) {
            pls.selectedFile = selFile;

            gPitchLayerSetup[pitchNo][idx].selectedFile = pls.selectedFile;
            host().update_pitch_layer_item(idx);

            copy_default_layer(pls);

            setup(pls);

            restoreAdboards(idx);

            draw();
            save();
        }
    }
}

void AdboardEncoder::bitBltRotate(Bitmap &dBmp, int dx, int dy, int w, int h, const Bitmap &sBmp,
                                  int sx, int sy, int angle)
{
    if (angle == 0) {
        dBmp.bit_blt(dx, dy, w, h, sBmp, sx, sy);
    } else if (angle == 90 || angle == 270) {
        const Bitmap bmp32_2 = rotated_source(w, h, sBmp, sx, sy, angle);
        dBmp.bit_blt(dx, dy, h, w, bmp32_2, 0, 0);
    }
}

void AdboardEncoder::transparentBltRotate(Bitmap &dBmp, int dx, int dy, int w, int h,
                                          const Bitmap &sBmp, int sx, int sy, int r, int g, int b,
                                          int angle)
{
    if (angle == 0) {
        dBmp.transparent_blt(dx, dy, w, h, sBmp, sx, sy, w, h, rgb(r, g, b));
    } else if (angle == 90 || angle == 270) {
        const Bitmap bmp32_2 = rotated_source(w, h, sBmp, sx, sy, angle);
        dBmp.transparent_blt(dx, dy, h, w, bmp32_2, 0, 0, h, w, rgb(r, g, b));
    }
}

// --- TAdboardGenerator -----------------------------------------------------

void AdboardGenerator::generate(const std::string &fnHeader)
{
    const int rows = 24;
    const int cols = 2;
    const int pages = adboardTextCnt / (rows * cols) + 1;

    outFnHeader = fnHeader;

    const std::string dir = gCurDir + "\\engine\\adboards\\";
    Bitmap inBmp;
    inBmp.load(dir + charSetupHeader + ".bmp");
    std::vector<Bitmap> outBmp(static_cast<size_t>(pages));
    for (Bitmap &b : outBmp) b.load(dir + "adboards-chars-template.bmp");

    for (int i = 0; i < adboardTextCnt; ++i) {
        const int page = i / (rows * cols);
        const int i2 = i % (rows * cols);
        const int row = i2 % rows;
        const int col = i2 / rows;

        // one Delphi Char (UTF-16 code unit) at a time
        std::vector<AdboardCharSetup> acs;
        int totWidth = 0;
        for (wchar_t ch : widen(adboardText[static_cast<size_t>(i)])) {
            acs.push_back(getAdboardCharSetup(narrow(std::wstring_view(&ch, 1))));
            totWidth += acs.back().width + 1;
        }
        const int leftX = static_cast<int>((128 - totWidth) / 2.0);

        int x = 0;
        for (const AdboardCharSetup &c : acs) {
            const int bx = leftX + x + col * 143;
            const int by = row * 12;
            outBmp[static_cast<size_t>(page)].bit_blt(bx, by, c.width, c.height, inBmp, c.xPos,
                                                      c.yPos);
            x += c.width + 1;
        }
    }

    for (int i = 0; i < pages; ++i)
        outBmp[static_cast<size_t>(i)].save(dir + outFnHeader + "-" + int_to_str(i) + ".bmp");
}

AdboardCharSetup AdboardGenerator::getAdboardCharSetup(const std::string &ch)
{
    for (int i = 0; i < adboardCharSetupCnt; ++i)
        if (adboardCharSetup[i].ch == ch) return adboardCharSetup[i];
    // NOTE(port): with nothing loaded the original read before the array.
    return adboardCharSetupCnt > 0 ? adboardCharSetup[adboardCharSetupCnt - 1]
                                   : AdboardCharSetup{};
}

void AdboardGenerator::loadAdboardCharSetup(const std::string &fn)
{
    charSetupHeader = fn;

    LineReader fp(gCurDir + "\\engine\\" + charSetupHeader + ".csv");

    fp.readln();
    int cnt = 0;
    while (!fp.eof()) {
        const std::vector<std::string> ts = comma_text(fp.readln());
        if (ts.size() < 6 || cnt >= 256) throw Error("Invalid character setup file: " + fn);
        AdboardCharSetup &c = adboardCharSetup[cnt++];

        c.no = str_to_int(ts[0]);
        c.ch = ts[1];
        c.width = str_to_int(ts[2]);
        c.height = str_to_int(ts[3]);
        c.xPos = str_to_int(ts[4]);
        c.yPos = str_to_int(ts[5]);
    }

    adboardCharSetupCnt = cnt;
}

void AdboardGenerator::loadAdboardText(const std::string &fn)
{
    LineReader fp(gCurDir + "\\engine\\" + fn);

    int cnt = 0;
    while (!fp.eof()) {
        const std::string dm = fp.readln();
        if (pos("//", dm) > 0 || pos(";", dm) > 0) continue;
        ++cnt;
        adboardText.resize(static_cast<size_t>(cnt));
        adboardText[static_cast<size_t>(cnt - 1)] = dm;
    }
    adboardTextCnt = cnt;
}

// --- TRandomAdboardPool ----------------------------------------------------

void RandomAdboardPool::close()
{
    adboardBmpFiles.clear();
    adboardPoolSetup.clear();
}

void RandomAdboardPool::init()
{
    adboardBmpFiles = {"games.bmp",
                       "games-and-movies-and-etc.bmp",
                       "games-and-movies-and-etc_II.bmp",
                       "companies.bmp",
                       "non-commercial.bmp",
                       "commercial.bmp"};
    adboardBmpFilesCnt = static_cast<int>(adboardBmpFiles.size());

    makeAdboardPoolSetup();
}

void RandomAdboardPool::makeAdboardPoolSetup()
{
    const int h = 288;
    const int w = 288;
    std::vector<uint8_t> pixels(static_cast<size_t>(w) * h);
    Bitmap bmp;

    gProgessStatus.init();
    adboardPoolSetup.clear();
    adboardPoolSetupCnt = 0;
    for (int k = 0; k < adboardBmpFilesCnt; ++k) {
        const std::string &name = adboardBmpFiles[static_cast<size_t>(k)];
        gProgessStatus.setPosition("Creating pool of random adboards...", k + 1,
                                   adboardBmpFilesCnt);

        // the first w bytes of each of the first h scan lines
        bmp.load(gCurDir + "\\engine\\adboards\\" + name);
        if (bmp.height() < h || bmp.stride() < w) {
            gProgessStatus.close();
            throw Error("Adboard bitmap is smaller than 288x288: " + name);
        }
        for (int j = 0; j < h; ++j)
            std::memcpy(&pixels[static_cast<size_t>(j) * w], bmp.scanline(j), w);

        // make pool
        for (int j = 0; j < 24; ++j) {
            for (int i = 0; i < 2; ++i) {
                const int x = i * 144;
                const int y = j * 12;
                const uint8_t *line = &pixels[static_cast<size_t>(y + 1) * w];

                int mCnt = 0;
                for (int m = 1; m <= 127; ++m) {
                    if (line[x] == line[x + m]) {
                        ++mCnt;
                    } else {
                        mCnt = 0;
                        break;
                    }
                }

                if (mCnt != 127) {  // otherwise a blank adboard
                    AdboardSetup a{};
                    a.srcBmpFilename = name;
                    a.srcX = x;
                    a.srcY = y;
                    adboardPoolSetup.push_back(std::move(a));
                    ++adboardPoolSetupCnt;
                }
            }
        }
    }
    gProgessStatus.close();
}

} // namespace gc
