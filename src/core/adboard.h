// adboard.h -- TAdboardEncoder (.ads -> .bmp), TAdboardGenerator and
// TRandomAdboardPool.
#pragma once

#include "bitmap.h"
#include "globals.h"

#include <string>
#include <vector>

namespace gc {

struct AdboardCharSetup {
    int no = 0;
    std::string ch;
    int width = 0;
    int height = 0;
    int xPos = 0;
    int yPos = 0;
};

class AdboardEncoder {
public:
    AdboardSetup adboardSetups[3];
    int currentAdboard = 0;
    int workAdboard = 0;
    // interface
    PitchLayerSetup pitchLayerSetup;
    int outX = 0, outY = 0;

    void init();
    void close();
    void setup(const PitchLayerSetup &pls);
    void initData();
    void load();
    void save();
    void draw();
    void setToUI();    // fills gAdboardSetupForm (see adboard.cpp's section below)
    void getFromUI();  // reads gAdboardSetupForm
    void move(int dx, int dy);
    void moveReset();
    void makeRandomOld();
    void makeRandom();
    void randomizeAdboardsSub(const PitchLayerSetup &pls, int idx, bool chk);
    void randomizeRevolvingAdboardsSub(int pIdx, int lIdx, bool chk);

    // Private in the original, but reachable there from the same unit
    // (TShadowMaker, TfrmMain.SpeedButton2Click).
    RGBTRIPLE getShadowColor1Func(int idx);
    RGBTRIPLE getShadowColor2Func(int idx);
    void bitBltRotate(Bitmap &dBmp, int dx, int dy, int w, int h, const Bitmap &sBmp, int sx,
                      int sy, int angle);
    void transparentBltRotate(Bitmap &dBmp, int dx, int dy, int w, int h, const Bitmap &sBmp,
                              int sx, int sy, int r, int g, int b, int angle);

private:
    void drawPixel(Bitmap &bmp, int x, int y, RGBTRIPLE rgbc);
    void drawLine(Bitmap &bmp, int x1, int y1, int x2, int y2, RGBTRIPLE rgbc);
    void drawRect(Bitmap &bmp, int x1, int y1, int x2, int y2, RGBTRIPLE rgbc);
    void drawFillRect(Bitmap &bmp, int x1, int y1, int x2, int y2, RGBTRIPLE rgbc);
    void drawUpperBorder(Bitmap &bmp, const PitchLayerSetup &pls);
    void drawLowerBorder(Bitmap &bmp, const PitchLayerSetup &pls);
    void drawShadow(Bitmap &bmp, const PitchLayerSetup &pls);
    void drawText(Bitmap &bmp, const PitchLayerSetup &pls);
    void drawBackground(Bitmap &bmp, const PitchLayerSetup &pls);
    RGBTRIPLE getUpperBorderColor();
    RGBTRIPLE getLowerBorderColor();
    RGBTRIPLE getShadowColor1();
    RGBTRIPLE getShadowColor2();
    RGBTRIPLE getTextColor();
    RGBTRIPLE getBackgroundColor();
    RGBTRIPLE getBorderColor(int idx);
    int getWidth(const PitchLayerSetup &pls);
    int getHeight(const PitchLayerSetup &pls);
    int getAngle(const PitchLayerSetup &pls);
};

// A csDropDownList TComboBox, as far as the program logic cares.
struct ComboBoxState {
    std::vector<std::string> Items;
    int ItemIndex = -1;
    bool Enabled = true;

    // ItemIndex := i; an index outside the list deselects, as the control does.
    void setItemIndex(int i)
    {
        ItemIndex = i >= 0 && i < static_cast<int>(Items.size()) ? i : -1;
    }
    std::string Text() const
    {
        return ItemIndex >= 0 && ItemIndex < static_cast<int>(Items.size())
                   ? Items[static_cast<size_t>(ItemIndex)]
                   : std::string();
    }
};

// The controls of TfrmAdboardSetup (adboard_setup_u). setToUI/getFromUI use the
// combo boxes; the initial values are those of the .dfm.
struct AdboardSetupForm {
    ComboBoxState cmbAdboardSetupTextColor{{"White", "White 2", "Gray", "Black"}, 0};
    ComboBoxState cmbAdboardSetupBackgroundColor{
        {"Black", "Orange", "Red", "Dark Red", "Blue 1", "Blue 2"}, 0};
    ComboBoxState cmbAdboardSetupUpperBorderColor{
        {"None", "White", "Black", "White 2", "Gray", "Blue", "Red"}, 1};
    ComboBoxState cmbAdboardSetupLowerBorderColor{
        {"None", "White", "Black", "White 2", "Gray", "Blue", "Red"}, 2};
    ComboBoxState cmbAdboardSetupShadowColor{{"None", "Green", "Gray", "Blue", "Red"}, 1};
    int trkMoveSpeed = 1;        // Position, 1..4
    bool movementEnabled = true; // Enabled of trkMoveSpeed and the five move buttons
};

class AdboardGenerator {
public:
    AdboardCharSetup adboardCharSetup[256];
    int adboardCharSetupCnt = 0;
    std::vector<std::string> adboardText;
    int adboardTextCnt = 0;
    std::string charSetupHeader;
    std::string outFnHeader;

    void loadAdboardText(const std::string &fn);
    void loadAdboardCharSetup(const std::string &fn);
    void generate(const std::string &fnHeader);
    AdboardCharSetup getAdboardCharSetup(const std::string &ch);
};

class RandomAdboardPool {
public:
    std::vector<std::string> adboardBmpFiles;
    int adboardBmpFilesCnt = 0;
    std::vector<AdboardSetup> adboardPoolSetup;
    int adboardPoolSetupCnt = 0;

    void init();
    void close();
    void makeAdboardPoolSetup();
};

extern AdboardEncoder gAdboardEncoder;
extern RandomAdboardPool gRandomAdboardPool;
extern AdboardSetupForm gAdboardSetupForm;

} // namespace gc
