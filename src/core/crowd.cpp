// crowd.cpp -- see crowd.h.
#include "crowd.h"

#include "rtl.h"

#include <random>

namespace gc {

CrowdMaker gCrowdMaker;
CrowdCreatorForm gCrowdCreatorForm;

namespace {

const COLORREF kTransparent = RGB(112, 144, 0);

// TStrings[index]
const std::string &item(const ComboBoxState &cmb, int index)
{
    if (index < 0 || index >= static_cast<int>(cmb.Items.size()))
        throw Error("List index out of bounds (" + int_to_str(index) + ")");
    return cmb.Items[static_cast<size_t>(index)];
}

std::string layer_file(const PitchLayerSetup &pls, const char *ext)
{
    return gCurDir + "\\engine\\component\\" + pls.folder + "\\" + pls.subFolder + "\\" +
           pls.subFolder + "-" + pls.selectedFile + ext;
}

// Columns of the stairs for stairNum + 2 stairs; other counts keep what the
// array held.
void stair_positions(int stairs, int (&stairPos)[6])
{
    if (stairs == 2) {
        stairPos[0] = 12;
        stairPos[1] = 29;
    } else if (stairs == 3) {
        stairPos[0] = 12;
        stairPos[1] = 29;
        stairPos[2] = 20;
    } else if (stairs == 4) {
        stairPos[0] = 10;
        stairPos[1] = 17;
        stairPos[2] = 24;
        stairPos[3] = 31;
    }
}

} // namespace

void CrowdMaker::make()
{
    CrowdCreatorForm &frm = gCrowdCreatorForm;
    const std::string dir = gCurDir + "\\engine\\crowd\\";

    Bitmap bmpSrc, bmpSrc2, bmpTar;

    // load base .bmp
    bmpTar.load(dir + "base.bmp");

    // load spritesheet .bmp
    bmpSrc.load(dir + "spritesheet.bmp");

    // -- sprite array
    bmpTar.bit_blt(0, 0, 672 - 16, 16, bmpSrc, 0, 16 * commonSetup.crowdSprite);

    // -- set width of crowd span
    int colSt, colEn, colGap;
    if (frm.cmbCrowdSideStandType.Text() != "blank") {
        colSt = 0;
        colEn = 31;
        colGap = 5;
    } else {
        colSt = 0;
        colEn = 41;
        colGap = 0;
        for (int i = 0; i < static_cast<int>(frm.cmbCommonFense.Items.size()); ++i) {
            if (frm.cmbCommonFense.Items[static_cast<size_t>(i)] == "blank") {
                frm.cmbCommonFense.ItemIndex = i;
                break;
            }
        }
    }

    // NOTE(port): arrIdx and stairPos were uninitialised locals; they start at 0
    // and, as before, keep their last value where no case assigns them.
    int arrIdx = 0;
    int stairPos[6] = {};

    // -- top crowd
    // ---- 1st ~ 3rd row crowd
    for (int j = 1; j <= commonSetup.stageNum + 3; ++j) {
        for (int i = colSt; i <= colEn; ++i) {
            if (j % 2 == 1)
                arrIdx = i % 2 == 1 ? 4 : 2;
            else
                arrIdx = i % 2 == 1 ? 8 : 6;
            blt(bmpTar, bmpSrc, j, colGap + i, arrIdx);
        }
    }

    // ---- stairs
    stair_positions(topSetup.stairNum + 2, stairPos);
    for (int k = 0; k < topSetup.stairNum + 2 && k < 6; ++k) {
        for (int j = 1; j <= commonSetup.stageNum + 3; ++j) {
            arrIdx = j % 2 == 1 ? 10 : 12;
            blt(bmpTar, bmpSrc, j, stairPos[k], arrIdx);
        }
    }

    // ---- vip stage
    int row = 0;
    if (topSetup.vipStage == 1)
        row = 1;
    else if (topSetup.vipStage == 2)
        row = 3;
    const int vipGap = frm.cmbCrowdSideStandType.Text() != "blank" ? 0 : 4;

    if (row != 0)
        bmpTar.transparent_blt(0, 16 * row, 672, 16, bmpSrc, 0,
                               16 * (12 + vipGap + topSetup.stairNum), 672, 16, kTransparent);

    // ---- lower panel
    for (int i = colSt; i <= colEn; ++i) {
        row = commonSetup.stageNum + 3 + 1;
        const int col = colGap + i;
        bmpTar.bit_blt(16 * col, 16 * row, 16, 16, bmpSrc, 0, 16 * (topSetup.lowerPanel + 20));
    }

    // ---- crowd stand shadow (top)
    if (frm.cmbCrowdSideStandType.Text() != "blank") {
        bmpSrc2.load(dir + "stand-shadow\\" + int_to_str(commonSetup.stageNum) + ".bmp");
        bmpTar.transparent_blt(0, 0, 672, 16 * 7, bmpSrc2, 0, 0, 672, 16 * 7, kTransparent);
    }

    // ---- fense (top)
    if (frm.cmbCrowdSideStandType.Text() != "blank") {
        bmpSrc2.load(dir + "fense\\" + item(frm.cmbCommonFense, commonSetup.fense) + ".bmp");
        bmpTar.transparent_blt(0, 0, 672, 16 * 7, bmpSrc2, 0, 0, 672, 16 * 7, kTransparent);
    }

    // -- side crowd
    // ---- stand
    bmpSrc2.load(dir + "side\\" + item(frm.cmbCrowdSideStandType, sideSetup.standType) + ".bmp");
    bmpTar.transparent_blt(0, 0, 672, 880, bmpSrc2, 0, 0, 672, 880, kTransparent);

    // -- bottom crowd
    // ---- 1st ~ 4th row crowd
    const int st = commonSetup.stageNum + 3 == 3 ? 51 : 50;

    for (int j = 1; j <= commonSetup.stageNum + 3 + 1; ++j) {
        for (int i = colSt; i <= colEn; ++i) {
            const bool odd = i % 2 == 1;
            if (commonSetup.stageNum + 3 == 3) {
                if (j == 1)
                    arrIdx = odd ? 25 : 23;
                else if (j == 2)
                    arrIdx = odd ? 29 : 27;
                else if (j == 3)
                    arrIdx = odd ? 33 : 31;
                else if (j == 4)
                    arrIdx = odd ? 29 : 27;
            } else {
                if (j == 1)
                    arrIdx = odd ? 25 : 23;
                else if (j == 2)
                    arrIdx = odd ? 29 : 27;
                else if (j == 3)
                    arrIdx = odd ? 29 : 27;
                else if (j == 4)
                    arrIdx = odd ? 33 : 31;
                else if (j == 5)
                    arrIdx = odd ? 29 : 27;
            }
            blt(bmpTar, bmpSrc, st + j - 1, colGap + i, arrIdx);
        }
    }

    // ---- stairs
    stair_positions(bottomSetup.stairNum + 2, stairPos);
    for (int k = 0; k < bottomSetup.stairNum + 2 && k < 6; ++k) {
        for (int j = 1; j <= commonSetup.stageNum + 4; ++j) {
            if (commonSetup.stageNum + 3 == 3) {
                if (j == 1)
                    arrIdx = 41;
                else if (j == 2)
                    arrIdx = 35;
                else
                    arrIdx = 37;
            } else {
                if (j == 1)
                    arrIdx = 41;
                else if (j == 2 || j == 3)
                    arrIdx = 35;
                else
                    arrIdx = 37;
            }
            blt(bmpTar, bmpSrc, st + j - 1, stairPos[k], arrIdx);
        }
    }

    // ---- crowd stand shadow (bottom)
    if (frm.cmbCrowdSideStandType.Text() != "blank") {
        bmpSrc2.load(dir + "stand-shadow\\" + int_to_str(commonSetup.stageNum) + ".bmp");
        bmpTar.transparent_blt(0, 16 * 48, 672, 16 * 7, bmpSrc2, 0, 16 * 48, 672, 16 * 7,
                               kTransparent);
    }

    // ---- fense (bottom)
    if (frm.cmbCrowdSideStandType.Text() != "blank") {
        bmpSrc2.load(dir + "fense\\" + item(frm.cmbCommonFense, commonSetup.fense) + ".bmp");
        bmpTar.transparent_blt(0, 16 * 48, 672, 16 * 7, bmpSrc2, 0, 16 * 48, 672, 16 * 7,
                               kTransparent);
    }

    // save to final layer .bmp
    bmpTar.save(layer_file(pitchLayerSetup, ".bmp"));
}

void CrowdMaker::initData()
{
    // common
    commonSetup.stageNum = 0;
    commonSetup.crowdSprite = 0;
    commonSetup.fense = 0;

    // top
    topSetup.stairNum = 2;
    topSetup.vipStage = -1;
    topSetup.lowerPanel = 0;
    topSetup.adboardsEnabled = 0;

    // srcBmpFilename, srcX, srcY, tarX, tarY, offsetX, offsetY,
    // textColor, backgroundColor, upperBorderColor, lowerBorderColor, shadowColor
    topSetup.adboardSetups[0] = {"swos.bmp", 0, 0, 104, 65, 0, 0, 0, 0, 5, 2, 1};
    topSetup.adboardSetups[1] = {"swos.bmp", 0, 0, 440 - 3, 65, 0, 0, 0, 0, 5, 2, 1};
    topSetup.adboardSetups[2] = {"swos.bmp", 0, 18, 272, 65, 0, 0, 0, 0, 5, 2, 1};

    // bottom
    bottomSetup.stairNum = 2;

    // side
    sideSetup.standType = 0;
}

void CrowdMaker::load()
{
    const std::string fn = layer_file(pitchLayerSetup, ".crs");
    if (!file_exists(fn)) {
        initData();
        save();
        return;
    }

    LineReader fp(fn);

    // common
    commonSetup.stageNum = fp.read_int();
    commonSetup.crowdSprite = fp.read_int();
    commonSetup.fense = fp.read_int();

    // top
    topSetup.stairNum = fp.read_int();
    topSetup.vipStage = fp.read_int();
    topSetup.lowerPanel = fp.read_int();
    topSetup.adboardsEnabled = fp.read_int();
    for (AdboardSetup &a : topSetup.adboardSetups) {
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
        a.shadowColor = fp.read_int();
    }

    // bottom
    bottomSetup.stairNum = fp.read_int();

    // side
    sideSetup.standType = fp.read_int();
}

void CrowdMaker::save()
{
    std::vector<std::string> out;
    const auto put = [&out](int v) { out.push_back(int_to_str(v)); };

    // common
    put(commonSetup.stageNum);
    put(commonSetup.crowdSprite);
    put(commonSetup.fense);

    // top
    put(topSetup.stairNum);
    put(topSetup.vipStage);
    put(topSetup.lowerPanel);
    put(topSetup.adboardsEnabled);
    for (int i = 0; i < 3; ++i) {
        AdboardSetup &a = topSetup.adboardSetups[i];
        a.textColor = 0;
        a.backgroundColor = 0;
        a.shadowColor = 0;

        a.tarX = i == 0 ? 104 : i == 1 ? 440 - 3 : 272;
        a.tarY = 65;

        a.offsetX = 0;
        a.offsetY = 0;

        out.push_back(a.srcBmpFilename);
        for (int v : {a.srcX, a.srcY, a.tarX, a.tarY, a.offsetX, a.offsetY, a.textColor,
                      a.backgroundColor, a.upperBorderColor, a.lowerBorderColor, a.shadowColor})
            put(v);
    }

    // bottom
    put(bottomSetup.stairNum);

    // side
    put(sideSetup.standType);

    write_lines(layer_file(pitchLayerSetup, ".crs"), out);
}

void CrowdMaker::getFromUI()
{
    const CrowdCreatorForm &f = gCrowdCreatorForm;

    // common
    commonSetup.stageNum = f.cmbCommonStageNum.ItemIndex;
    commonSetup.crowdSprite = f.cmbCommonCrowdSprite.ItemIndex;
    commonSetup.fense = f.cmbCommonFense.ItemIndex;

    // top
    topSetup.stairNum = f.cmbCrowdTopStairNum.ItemIndex;
    topSetup.vipStage = f.cmbCrowdTopVIPStage.ItemIndex;
    topSetup.lowerPanel = f.cmbCrowdTopLowerPanel.ItemIndex;
    topSetup.adboardsEnabled = f.cmbCrowdTopAdboardsEnabled.ItemIndex;

    topSetup.adboardSetups[0].upperBorderColor = f.cmbAdboardSetupUpperBorderColorLeft.ItemIndex;
    topSetup.adboardSetups[0].lowerBorderColor = f.cmbAdboardSetupLowerBorderColorLeft.ItemIndex;

    topSetup.adboardSetups[1].upperBorderColor = f.cmbAdboardSetupUpperBorderColorRight.ItemIndex;
    topSetup.adboardSetups[1].lowerBorderColor = f.cmbAdboardSetupLowerBorderColorRight.ItemIndex;

    topSetup.adboardSetups[2].upperBorderColor = f.cmbAdboardSetupUpperBorderColorCenter.ItemIndex;
    topSetup.adboardSetups[2].lowerBorderColor = f.cmbAdboardSetupLowerBorderColorCenter.ItemIndex;

    // bottom
    bottomSetup.stairNum = f.cmbCrowdBottomStairNum.ItemIndex;

    // side
    sideSetup.standType = f.cmbCrowdSideStandType.ItemIndex;
}

void CrowdMaker::blt(Bitmap &bmpTar, const Bitmap &bmpSrc, int row, int col, int arrIdx)
{
    bmpTar.bit_blt(16 * col, 16 * row, 16, 16, bmpSrc, 16 * arrIdx,
                   16 * commonSetup.crowdSprite);
}

// --- TfrmCrowdCreator ------------------------------------------------------

void CrowdCreatorForm::FormActivate()
{
    gAdboardEncoder.setToUI();
    fillFilelist();

    btnCreateClick();
}

void CrowdCreatorForm::btnCreateClick()
{
    gCrowdMaker.pitchLayerSetup = gCurrentPitchLayerSetup;

    gCrowdMaker.getFromUI();
    gCrowdMaker.make();

    host().pitch_layer_click();
}

void CrowdCreatorForm::randomizeCombobox(ComboBoxState &cmb)
{
    static std::mt19937 engine{std::random_device{}()};
    const int n = static_cast<int>(cmb.Items.size());
    cmb.setItemIndex(n > 0 ? std::uniform_int_distribution<int>(0, n - 1)(engine) : 0);
}

void CrowdCreatorForm::btnRandomizeClick()
{
    randomizeCombobox(cmbCommonStageNum);
    randomizeCombobox(cmbCommonCrowdSprite);
    randomizeCombobox(cmbCommonFense);

    randomizeCombobox(cmbCrowdTopStairNum);
    randomizeCombobox(cmbCrowdTopVIPStage);
    randomizeCombobox(cmbCrowdTopLowerPanel);

    randomizeCombobox(cmbCrowdBottomStairNum);
    randomizeCombobox(cmbCrowdSideStandType);

    btnCreateClick();
}

void CrowdCreatorForm::fillFilelist()
{
    const auto fill = [](ComboBoxState &cmb, const std::string &dir) {
        cmb.Items.clear();
        cmb.ItemIndex = -1;
        for (const std::string &itm : list_files(dir, "*.bmp")) {
            const int p = pos(".bmp", itm);  // case-sensitive, as before
            cmb.Items.push_back(copy_str(itm, 1, p - 1));
        }
    };

    fill(cmbCommonFense, gCurDir + "\\engine\\crowd\\fense");
    randomizeCombobox(cmbCommonFense);

    fill(cmbCrowdSideStandType, gCurDir + "\\engine\\crowd\\side");
    randomizeCombobox(cmbCrowdSideStandType);
}

} // namespace gc
