// adboard_ops.cpp -- see adboard_ops.h.
#include "adboard_ops.h"

#include "adboards_selector.h"
#include "pitch_dat_blk.h"
#include "pitch_encoder.h"
#include "project.h"
#include "rtl.h"
#include "sprite_encoder.h"

#include <algorithm>
#include <cmath>

namespace gc {

AdboardsLayoutForm gAdboardsLayoutForm;
RevAdboardsAnimation gRevAdboardsAnimation;
AdboardSelectorForm gAdboardSelectorForm;
SetAdboardsForm gSetAdboardsForm;

namespace {

bool is_adboard_layer(const PitchLayerSetup &pls)
{
    return pos("adboards-", pls.subFolder) > 0;
}

// load, new random boards, draw, save
void randomize_layer(const PitchLayerSetup &pls)
{
    gAdboardEncoder.setup(pls);
    gAdboardEncoder.load();
    gAdboardEncoder.makeRandom();
    gAdboardEncoder.draw();
    gAdboardEncoder.save();
}

// The check box that belongs to an adboard layer, or nullptr.
bool *layout_checkbox(const std::string &subFolder)
{
    AdboardsLayoutForm &f = gAdboardsLayoutForm;
    if (subFolder == "adboards-normal") return &f.chkAdboardsNormal;
    if (subFolder == "adboards-top") return &f.chkAdboardsTop;
    if (subFolder == "adboards-left-top") return &f.chkAdboardsLeftTop;
    if (subFolder == "adboards-right-top") return &f.chkAdboardsRightTop;
    if (subFolder == "adboards-left-bottom") return &f.chkAdboardsLeftBottom;
    if (subFolder == "adboards-right-bottom") return &f.chkAdboardsRightBottom;
    if (subFolder == "adboards-bottom") return &f.chkAdboardsBottom;
    if (subFolder == "adboards-bottom-2") return &f.chkAdboardsBottom2;
    return nullptr;
}

// <gCurDir>\engine\sprite-sheet\<folder>\<file>\<file>-<selected><ext>
std::string current_sheet_file(const char *ext)
{
    const SpriteSheetSetup &s = gCurrentSpriteSheetSetup;
    return gCurDir + "\\engine\\sprite-sheet\\" + s.folderName + "\\" + s.fileName + "\\" +
           s.fileName + "-" + s.selectedFile + ext;
}

// 'engine\component\<folder>\<sub>\<sub>'
std::string layer_header(int pitch, int layer)
{
    const PitchLayerSetup &pls = gPitchLayerSetup[pitch][layer];
    return "engine\\component\\" + pls.folder + "\\" + pls.subFolder + "\\" + pls.subFolder;
}

void clear_selected_adboard()
{
    gSelectedAdboard.srcBmpFilename.clear();
    gSelectedAdboard.srcX = -1;
    gSelectedAdboard.srcY = -1;
}

Bitmap white_bitmap(int width, int height)  // the canvas of an empty TImage
{
    Bitmap bmp(width, height, 24);
    bmp.fill_rect(0, 0, width, height, RGB(255, 255, 255));
    return bmp;
}

} // namespace

// --- Operations --------------------------------------------------------------

void randomizeAdboards_Old()
{
    if (gMainControls.lvwPitchLayerSetup < 0) return;
    const int pitchNo = gMainControls.cmbPitchNo;

    for (int i = 0; i < gPitchLayerSetupCnt; ++i) {
        const PitchLayerSetup pls = gPitchLayerSetup[pitchNo][i];
        if (is_adboard_layer(pls)) randomize_layer(pls);
    }
}

void randomizeAdboards()
{
    if (gMainControls.lvwPitchLayerSetup < 0) return;
    const int pitchNo = gMainControls.cmbPitchNo;

    for (int i = 0; i < gPitchLayerSetupCnt; ++i) {
        const PitchLayerSetup pls = gPitchLayerSetup[pitchNo][i];
        if (!is_adboard_layer(pls)) continue;
        if (gMainControls.chkEnableRevolvingAdboards && pls.subFolder == "adboards-normal")
            continue;
        randomize_layer(pls);
    }
}

void randomizeCurrentAdboards()
{
    const int plsIdx = gMainControls.lvwPitchLayerSetup;
    if (plsIdx < 0) return;
    const int pitchNo = gMainControls.cmbPitchNo;

    if (plsIdx < gPitchLayerSetupCnt) {
        const PitchLayerSetup pls = gPitchLayerSetup[pitchNo][plsIdx];
        if (is_adboard_layer(pls)) randomize_layer(pls);
    }
}

void btnRandomizeAdboardsClick()
{
    if (host().confirm("Are you sure to randomize all adboards?")) randomizeAdboards();
}

void btnResetAdboardsClick()
{
    if (host().confirm("Are you sure to reset adboards?")) {
        resetAdboards();
        host().pitch_layer_click();
    }
}

void btnAddAllAdboardsClick()
{
    if (host().confirm("Are you sure to add all adboards?")) {
        addAllAdboards();
        host().pitch_layer_click();
    }
}

void addAllAdboards()
{
    if (gMainControls.lvwPitchLayerSetup < 0) return;
    const int pitchNo = gMainControls.cmbPitchNo;

    for (int i = 0; i < gPitchLayerSetupCnt; ++i) {
        PitchLayerSetup pls = gPitchLayerSetup[pitchNo][i];
        if (!is_adboard_layer(pls)) continue;

        // make selectFile
        pls.selectedFile =
            gProject.projectName + "-pitch" + int_to_str(pitchNo + 1) + "-auto";

        // update listview
        gPitchLayerSetup[pitchNo][i].selectedFile = pls.selectedFile;
        host().update_pitch_layer_item(i);

        // copy file
        // NOTE(port): the extra 'field\' makes the source path wrong, so this
        // never copies anything (draw() writes the target). Kept as it was.
        const std::string base = gCurDir + "\\engine\\component\\field\\" + pls.folder + "\\" +
                                 pls.subFolder + "\\" + pls.subFolder + "-";
        copy_file(base + "default.bmp", base + pls.selectedFile + ".bmp", false);

        randomize_layer(pls);
    }
}

void resetAdboards()
{
    if (gMainControls.lvwPitchLayerSetup < 0) return;
    const int pitchNo = gMainControls.cmbPitchNo;

    for (int i = 0; i < gPitchLayerSetupCnt; ++i) {
        PitchLayerSetup pls = gPitchLayerSetup[pitchNo][i];
        if (!is_adboard_layer(pls)) continue;
        if (pos("adboards-normal", pls.subFolder) > 0) continue;

        // set selectFile to blank
        pls.selectedFile = "blank";

        // update listview
        gPitchLayerSetup[pitchNo][i].selectedFile = pls.selectedFile;
        host().update_pitch_layer_item(i);

        gAdboardEncoder.setup(pls);
        gAdboardEncoder.load();
        gAdboardEncoder.draw();
        gAdboardEncoder.save();
    }
}

void backupAdboards()
{
    gAdboardsSelectorOnPitch.setup(0, gMainControls.cmbPitchNo);
}

void restoreAdboards(int idx)
{
    if (idx < 6 || idx > 13) throw Error("Not an adboard layer: " + int_to_str(idx));
    const PitchLayerSetup pls = gPitchLayerSetup[gMainControls.cmbPitchNo][idx];
    gAdboardEncoder.setup(pls);
    gAdboardEncoder.load();
    for (int i = 0; i < 3; ++i)
        gAdboardEncoder.adboardSetups[i] =
            gAdboardsSelectorOnPitch.adboardsPosInfo[idx - 6].adboardSetups[i];
}

// --- Project files -----------------------------------------------------------

void deleteAdboardLayerFiles(const std::string &pjtName)
{
    sProject.setProjectName(pjtName);
    sProject.load();

    const int layers = std::min(sProject.pitchLayerFilesCnt, MAX_PITCH_LAYER);
    for (int j = 0; j < MAX_PITCH; ++j) {
        for (int i = 0; i < layers; ++i) {
            const std::string selected = sProject.pitchLayerFiles[j][i];
            if (pos("-auto", selected) > 0) {
                const std::string base = gCurDir + "\\" + layer_header(j, i) + "-" + selected;
                delete_file(base + ".bmp");
                delete_file(base + ".ads");
            }
        }
    }
}

void syncAdboardLayerFiles(const std::string &pjtName)
{
    sProject.setProjectName(pjtName);
    sProject.load();

    const int layers = std::min(sProject.pitchLayerFilesCnt, MAX_PITCH_LAYER);
    for (int j = 0; j < MAX_PITCH; ++j) {
        for (int i = 0; i < layers; ++i) {
            const std::string selected = sProject.pitchLayerFiles[j][i];

            const int p = pos("-auto", selected);
            if (p > 0) {
                const int len = static_cast<int>(selected.size());
                const std::string pName = copy_str(selected, 1, len - (7 + 5));
                const std::string selectedTail = copy_str(selected, p - 6, len - (p - 6) + 1);
                if (pjtName != pName) {
                    const std::string fnHeader = gCurDir + "\\" + layer_header(j, i) + "-";
                    for (const char *ext : {".bmp", ".ads"})
                        copy_file(fnHeader + selected + ext,
                                  fnHeader + pjtName + "-" + selectedTail + ext, false);

                    sProject.pitchLayerFiles[j][i] = pjtName + "-" + selectedTail;
                }
            }
        }
    }

    // added part
    const int sheets = std::min({sProject.spriteSheetFilesCnt,
                                 static_cast<int>(sProject.spriteSheetFiles.size()),
                                 static_cast<int>(gSpriteSheetSetup.size())});
    for (int i = 0; i < sheets; ++i) {
        const std::string selected = sProject.spriteSheetFiles[static_cast<size_t>(i)];
        const int p = pos("-auto", selected);

        if (p > 0) {
            const std::string pName = copy_str(selected, 1, p - 1);
            if (pjtName != pName) {
                const SpriteSheetSetup &s = gSpriteSheetSetup[static_cast<size_t>(i)];
                const std::string fnHeader = gCurDir + "\\engine\\sprite-sheet\\" + s.folderName +
                                             "\\" + s.fileName + "\\" + s.fileName;

                copy_file(fnHeader + "-" + selected + ".bmp",
                          fnHeader + "-" + pjtName + "-auto.bmp", false);

                sProject.spriteSheetFiles[static_cast<size_t>(i)] = pjtName + "-auto";
            }
        }
    }

    sProject.save();
}

// --- Adboard layout ----------------------------------------------------------

void updateAdboardsLayoutPanel()
{
    const int plsIdx = gMainControls.lvwPitchLayerSetup;
    if (plsIdx < 0 || plsIdx >= MAX_PITCH_LAYER) return;
    if (!is_adboard_layer(gPitchLayerSetup[gMainControls.cmbPitchNo][plsIdx])) return;

    gEnableAdboardCheckBoxClicked = false;
    setLayoutCheckboxes();
    gEnableAdboardCheckBoxClicked = true;
    showAdboardsLayout();
}

void setLayoutCheckboxes()
{
    if (gMainControls.lvwPitchLayerSetup < 0) return;
    const int pitchNo = gMainControls.cmbPitchNo;

    for (int i = 0; i < gPitchLayerSetupCnt; ++i) {
        const PitchLayerSetup &pls = gPitchLayerSetup[pitchNo][i];
        if (!is_adboard_layer(pls)) continue;
        if (bool *chk = layout_checkbox(pls.subFolder)) setCheckbox(pls, *chk);
    }
}

void setCheckbox(const PitchLayerSetup &pls, bool &chk) { chk = pls.selectedFile != "blank"; }

void showAdboardsLayout()
{
    if (!gEnableShowAdboardsLayout) return;

    Bitmap baseBmp;
    baseBmp.load(gCurDir + "\\engine\\adboards\\layout\\base.bmp");

    const AdboardsLayoutForm &f = gAdboardsLayoutForm;
    showAdboardsLayoutSub(f.chkAdboardsNormal, baseBmp, "normal");
    showAdboardsLayoutSub(f.chkAdboardsTop, baseBmp, "top");
    showAdboardsLayoutSub(f.chkAdboardsLeftTop, baseBmp, "left-top");
    showAdboardsLayoutSub(f.chkAdboardsRightTop, baseBmp, "right-top");
    showAdboardsLayoutSub(f.chkAdboardsLeftBottom, baseBmp, "left-bottom");
    showAdboardsLayoutSub(f.chkAdboardsRightBottom, baseBmp, "right-bottom");
    showAdboardsLayoutSub(f.chkAdboardsBottom, baseBmp, "bottom");
    showAdboardsLayoutSub(f.chkAdboardsBottom2, baseBmp, "bottom-2");

    gAdboardsLayoutForm.imgLayout = std::move(baseBmp);
}

void showAdboardsLayoutSub(bool checked, Bitmap &tarBmp, const std::string &fnHeader)
{
    if (!checked) return;
    Bitmap srcBmp;
    srcBmp.load(gCurDir + "\\engine\\adboards\\layout\\" + fnHeader + ".bmp");
    tarBmp.transparent_blt(0, 0, 672, 880, srcBmp, 0, 0, 672, 880, RGB(112, 144, 0));
}

void randomizeAdboardsLayout()
{
    if (gMainControls.lvwPitchLayerSetup < 0) return;
    const int pitchNo = gMainControls.cmbPitchNo;

    for (int i = 0; i < gPitchLayerSetupCnt; ++i) {
        const PitchLayerSetup pls = gPitchLayerSetup[pitchNo][i];
        if (!is_adboard_layer(pls)) continue;
        if (const bool *chk = layout_checkbox(pls.subFolder))
            gAdboardEncoder.randomizeAdboardsSub(pls, i, *chk);
    }
}

void btnSetLayoutClick()
{
    randomizeAdboardsLayout();
    host().pitch_layer_click();
}

void setAdboardsLayoutPreset(AdboardsLayoutPreset preset)
{
    host().set_busy_cursor(true);

    // Normal, Top, LeftTop, RightTop, LeftBottom, RightBottom, Bottom, Bottom2
    static const bool presets[5][8] = {
        {true, false, false, false, false, false, false, false},  // Default
        {true, false, false, false, false, false, false, true},   // TopBottom1
        {true, true, false, false, false, false, true, true},     // TopBottom2
        {true, false, true, true, true, true, false, true},       // FourWay1
        {true, true, true, true, true, true, true, true},         // FourWay2
    };
    const bool *v = presets[static_cast<int>(preset)];

    gEnableAdboardCheckBoxClicked = false;
    AdboardsLayoutForm &f = gAdboardsLayoutForm;
    f.chkAdboardsNormal = v[0];
    f.chkAdboardsTop = v[1];
    f.chkAdboardsLeftTop = v[2];
    f.chkAdboardsRightTop = v[3];
    f.chkAdboardsLeftBottom = v[4];
    f.chkAdboardsRightBottom = v[5];
    f.chkAdboardsBottom = v[6];
    f.chkAdboardsBottom2 = v[7];
    gEnableAdboardCheckBoxClicked = true;

    showAdboardsLayout();

    btnSetLayoutClick();
    host().set_busy_cursor(false);
}

void clickAdboardsLayoutCheckbox(bool &chk)
{
    if (chk) backupAdboards();  // OnMouseDown, before the state changes
    chk = !chk;

    if (!gEnableAdboardCheckBoxClicked) return;
    host().set_busy_cursor(true);
    showAdboardsLayout();
    btnSetLayoutClick();
    host().set_busy_cursor(false);
}

// --- Revolving adboards ------------------------------------------------------

void activateRevAdboardsAnimation(bool f)
{
    RevAdboardsAnimation &anim = gRevAdboardsAnimation;
    if (!f) {
        anim.timAnimationEnabled = false;
        gPos = 0;
        return;
    }

    // set pixels
    if (gSpriteSheetSetup.size() <= 13) throw Error("List index out of bounds (13)");
    gCurrentSpriteSheetSetup = gSpriteSheetSetup[13];

    Bitmap srcBmp0, srcBmp;
    srcBmp0.load(current_sheet_file(".bmp"));
    srcBmp.load(gCurDir + "\\engine\\palettes\\rev-adboards-template.bmp");

    for (int j = 0; j < 90; ++j)
        for (int i = 0; i < 128; ++i) srcBmp.set_pixel(i, j, srcBmp0.pixel(i, j));

    // copy pixels
    Bitmap *const strips[3] = {&anim.imgAdboard1, &anim.imgAdboard2, &anim.imgAdboard3};
    for (int k = 0; k < 3; ++k) {
        *strips[k] = white_bitmap(128, 18);
        strips[k]->bit_blt(0, 0, 128, 6 * 3, srcBmp, 0, 6 * 5 * k);
    }

    anim.timAnimationEnabled = true;
}

void revolveAdboards(const Bitmap &src_img, int gap, int step)
{
    if (gMainControls.cmbPitchNo == 5) return;

    if (src_img.pixel(0, step) == RGB(112, 144, 0)) return;

    gPitchEncoder.bmpRender.bit_blt(gap, 90, 128, 6, src_img, 0, step);
}

void timAnimationTimer()
{
    ++gPos;
    if (gPos > 12 * 5) gPos = 0;

    const RevAdboardsAnimation &anim = gRevAdboardsAnimation;
    int step = -1;
    if (gPos >= 0 && gPos <= 6) step = gPos;
    if (gPos >= 24 && gPos <= 30) step = gPos - 18;
    if (step < 0) return;

    revolveAdboards(anim.imgAdboard1, 112, step);
    revolveAdboards(anim.imgAdboard2, 272, step);
    revolveAdboards(anim.imgAdboard3, 432, step);
}

void chkEnableRevolvingAdboardsClick()
{
    if (gMainControls.chkEnableRevolvingAdboards) {
        activateRevAdboardsAnimation(true);
    } else {
        activateRevAdboardsAnimation(false);

        if (gProgramStarted) {
            gMainControls.lvwPitchLayerSetup = 6;
            host().main_controls_changed();
            host().pitch_layer_click();
        }
    }
}

bool btnRevAdsSetupBegin()
{
    if (!host().confirm("Are you sure to setup revolving adboards?")) return false;

    gMainControls.lvwPitchLayerSetup = 6;
    host().main_controls_changed();
    host().pitch_layer_click();

    gProject.getFromUI();
    gPitchDatBlkEncoder.enableRevolvingAdboards();

    if (gSpriteSheetSetup.size() <= 13) throw Error("List index out of bounds (13)");
    gCurrentSpriteSheetSetup = gSpriteSheetSetup[13];
    gSetAdboardsForm.FormActivate();
    return true;
}

void btnRevAdsSetupEnd()
{
    if (gDlgRetStatus == "OK") {
        gPitchDatBlkEncoder.createRevolvingAdboardsLayerFile();
        host().pitch_layer_click();
    }
    activateRevAdboardsAnimation(true);
}

void loadSelectedAdboardsInfo()
{
    const std::string fn = current_sheet_file(".rev");

    if (!file_exists(fn)) {
        for (AdboardSetup &a : gSelectedAdboards) {
            a.srcBmpFilename = "swos.bmp";
            a.srcX = 0;
            a.srcY = 0;
        }
        saveSelectedAdboardsInfo();
        return;
    }

    LineReader fp(fn);
    for (AdboardSetup &a : gSelectedAdboards) {
        a.srcBmpFilename = fp.readln();
        a.srcX = fp.read_int();
        a.srcY = fp.read_int();
    }
}

void saveSelectedAdboardsInfo()
{
    std::vector<std::string> out;
    for (const AdboardSetup &a : gSelectedAdboards) {
        out.push_back(a.srcBmpFilename);
        out.push_back(int_to_str(a.srcX));
        out.push_back(int_to_str(a.srcY));
    }
    write_lines(current_sheet_file(".rev"), out);
}

// --- TfrmAdboardSetup --------------------------------------------------------

void adboardSetupFormActivate()
{
    gAdboardSetupForm.movementEnabled = !(gMainControls.chkEnableRevolvingAdboards &&
                                          gCurrentPitchLayerSetup.subFolder == "adboards-normal");

    gAdboardEncoder.setToUI();
}

void adboardSetupOptionChanged()
{
    gAdboardEncoder.getFromUI();
    gAdboardEncoder.draw();
    gAdboardEncoder.save();

    host().pitch_layer_click();
}

void adboardSetupMove(int dirX, int dirY)
{
    const int speed = gAdboardSetupForm.trkMoveSpeed;
    gAdboardEncoder.move(dirX * speed, dirY * speed);
    gAdboardEncoder.draw();
    gAdboardEncoder.save();

    adboardSetupUpdateShapeCursor();

    host().pitch_layer_click();
}

void adboardSetupMoveReset()
{
    gAdboardEncoder.moveReset();
    gAdboardEncoder.draw();
    gAdboardEncoder.save();

    adboardSetupUpdateShapeCursor();

    host().pitch_layer_click();
}

void adboardSetupUpdateShapeCursor()
{
    backupAdboards();  // the same gAdboardsSelectorOnPitch.setup call
    const double sf = gAdboardsSelectorOnPitch.scaleFactor;
    gAdboardsSelectorOnPitch.getAdboard(
        static_cast<int>(std::nearbyint(gAdboardEncoder.outX * sf)),
        static_cast<int>(std::nearbyint(gAdboardEncoder.outY * sf)));
}

void applySelectedAdboard(int n)
{
    if (n < 0 || n > 2 || gSelectedAdboard.srcBmpFilename.empty()) return;

    AdboardSetup &a = gAdboardEncoder.adboardSetups[n];
    a.srcBmpFilename = gSelectedAdboard.srcBmpFilename;
    a.srcX = gSelectedAdboard.srcX;
    a.srcY = gSelectedAdboard.srcY;
    a.upperBorderColor = 2;
    a.lowerBorderColor = 2;

    gAdboardEncoder.draw();
    gAdboardEncoder.save();

    host().pitch_layer_click();
}

// --- TfrmAdboardSelector -----------------------------------------------------

void AdboardSelectorForm::FormActivate()
{
    LoadAdboardBMP();
    clear_selected_adboard();
}

void AdboardSelectorForm::LoadAdboardBMP()
{
    if (cmbAdboard.ItemIndex < 0) return;

    imgAdboard.load(gCurDir + "\\engine\\adboards\\" + cmbAdboard.Text() + ".bmp");
}

void AdboardSelectorForm::imgAdboardMouseMove(int X, int Y)
{
    int gap_x, _x;
    if (X <= 287) {
        gap_x = 256 + 3;
        _x = 0;
    } else {
        gap_x = 256 * 2 + 33;
        _x = (256 + 32) / 2;
    }
    const int _y = static_cast<int>(((Y + 3) / 12) * 12 / 2.0);

    imgCursorLeft = gap_x + 33 - 16;
    imgCursorTop = Y + 56;  // imgAdboard.ClientToParent

    if (imgCurrentAdboard.empty()) imgCurrentAdboard = white_bitmap(256, 12);
    if (!imgAdboard.empty())
        StretchBlt(imgCurrentAdboard.dc(), 0, 0, 256, 12, imgAdboard.dc(), _x, _y, 128, 6,
                   SRCCOPY);

    gSelectedAdboard.srcBmpFilename = cmbAdboard.Text() + ".bmp";
    gSelectedAdboard.srcX = _x;
    gSelectedAdboard.srcY = _y;
}

void AdboardSelectorForm::imgAdboardClick()
{
    gDlgRetStatus = "OK";

    // for display, on the revolving adboards sheet
    Bitmap &sheet = gSetAdboardsForm.imgAboards;
    if (!sheet.empty() && !imgCurrentAdboard.empty()) {
        const auto stamp = [&](int slot) {
            StretchBlt(sheet.dc(), 0, slot * 6, 128, 6, imgCurrentAdboard.dc(), 0, 0, 128 * 2,
                       6 * 2, SRCCOPY);
        };
        stamp(gAdboardSelection);
        if (gAdboardSelection % 5 == 0) stamp(gAdboardSelection + 2);
    }

    FormCloseQuery();
}

void AdboardSelectorForm::btnCancelClick()
{
    clear_selected_adboard();

    gDlgRetStatus = "Cancel";
    FormCloseQuery();
}

// NOTE(port): as in the original, closing always leaves gDlgRetStatus 'Cancel';
// callers look at gSelectedAdboard.srcBmpFilename instead.
void AdboardSelectorForm::FormCloseQuery() { gDlgRetStatus = "Cancel"; }

// --- TfrmSetAdboards ---------------------------------------------------------

void SetAdboardsForm::FormActivate()
{
    imgAboards.load(current_sheet_file(".bmp"));

    loadSelectedAdboardsInfo();
}

void SetAdboardsForm::selectAdboard(int selection) { gAdboardSelection = selection; }

void SetAdboardsForm::adboardSelectorClosed()
{
    int slot;
    switch (gAdboardSelection) {
    case 0: slot = 0; break;   // left
    case 5: slot = 2; break;   // center
    case 10: slot = 1; break;  // right
    default: return;
    }

    AdboardSetup &a = gSelectedAdboards[slot];
    if (!gSelectedAdboard.srcBmpFilename.empty()) {
        a.srcBmpFilename = gSelectedAdboard.srcBmpFilename;
        a.srcX = gSelectedAdboard.srcX;
        a.srcY = gSelectedAdboard.srcY;
    } else {
        a.srcBmpFilename = "swos.bmp";
        a.srcX = 0;
        a.srcY = 0;
    }
}

void SetAdboardsForm::btnOKClick()
{
    gDlgRetStatus = "OK";

    const std::string fn = gCurrentSpriteSheetSetup.fileName + "-" +
                           gCurrentSpriteSheetSetup.selectedFile + ".bmp";
    gSpriteEncoder.createCustomSpriteSheetFile(gCurrentSpriteSheetSetup, imgAboards, fn);

    saveSelectedAdboardsInfo();
}

void SetAdboardsForm::btnCancelClick() { gDlgRetStatus = "Cancel"; }

} // namespace gc
