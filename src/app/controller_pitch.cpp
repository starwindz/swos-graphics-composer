// controller_pitch.cpp -- the main form's "Pitches" page: component lists,
// previews, adboards, creating, checking and publishing pitches.
#include "controller_internal.h"

#include "adboard.h"
#include "adboard_ops.h"
#include "adboards_selector.h"
#include "dialogs.h"
#include "pitch_dat_blk.h"
#include "pitch_encoder.h"
#include "pitch_ops.h"
#include "project.h"
#include "rtl.h"
#include "shadow.h"
#include "sprite_encoder_amiga.h"
#include "sprite_ops.h"
#include "sys_paths.h"
#include "ui_util.h"

#include <algorithm>
#include <cmath>

namespace gc::ui {

namespace {

constexpr int kAdboardLayer0 = 6;  // adboards-normal

// What the popup menus act on: the component under the mouse when they opened.
struct PopupTarget {
    int layer = -1;    // adboard layer 0..7
    int adboard = -1;  // 0..2
} s_popup;

bool layer_in_range(int idx)
{
    return idx >= 0 && idx < std::min(gPitchLayerSetupCnt, MAX_PITCH_LAYER);
}

std::string current_layer_folder()
{
    return gCurDir + "\\engine\\component\\" + gCurrentPitchLayerSetup.folder + "\\" +
           gCurrentPitchLayerSetup.subFolder;
}

bool is_default_or_blank(const std::string &fileName)
{
    return pos("-default.bmp", fileName) > 0 || pos("-blank.bmp", fileName) > 0;
}

void applyPitchScales()
{
    const auto &p = app().ui().global<MainPitch>();
    p.set_layer_zoom(getScaleFactor(p.get_layer_scale_index()));
    p.set_pitch_zoom(getScaleFactor(p.get_pitch_scale_index()));
}

void hideCursor()
{
    gAdboardsSelectorOnPitch.shapeCursor.Visible = false;
    pushCursor();
}

// setPitchLayerOptions. (The option pages it switched are never visible.)
void setPitchLayerOptions()
{
    if (gMain.filePLList.itemIndex < 0) return;
    const PitchLayerSetup &pls = gCurrentPitchLayerSetup;
    const bool adboards = pos("adboards-", pls.subFolder) > 0;

    if (!adboards) gMain.mnuAdjustColorEnabled = gShadowMaker.layerCheck(pls);
    gMain.plButtonsEnabled = !adboards;
    gMain.layoutEnabled = true;  // the default project is not protected any more
}

// --- Component files ------------------------------------------------------------

void btnNewPLClick()
{
    if (gMain.filePLList.itemIndex < 0) return;

    showNewPitchLayer();

    if (gCurrentPitchLayerSetup.subFolder == "crowd") {
        if (gDlgRetStatus == "OK") showCrowdCreator();
    }

    if (pos("adboards-", gCurrentPitchLayerSetup.subFolder) > 0 ||
        pos("crowd", gCurrentPitchLayerSetup.subFolder) > 0)
        lvwPitchLayerSetupClick();
}

void btnRenamePLClick()
{
    if (gMain.filePLList.itemIndex < 0) return;
    if (is_default_or_blank(gCurrentPitchLayerSetup.subFolder + "-" +
                            gMain.filePLList.selected() + ".bmp")) {
        app().show_message("Warning! Default pitch component cannot be renamed.");
        return;
    }
    showRenamePitchLayer();
    lvwPitchLayerSetupClick();
}

void btnSaveAsPLClick()
{
    if (gMain.filePLList.itemIndex < 0) return;
    showSaveAsPitchLayer();
    lvwPitchLayerSetupClick();
}

void btnDeletePLClick()
{
    if (gMain.filePLList.itemIndex < 0) return;
    const std::string itm =
            gCurrentPitchLayerSetup.subFolder + "-" + gMain.filePLList.selected() + ".bmp";

    if (is_default_or_blank(itm)) {
        app().show_message("Warning! Default pitch component cannot be deleted.");
        return;
    }

    if (app().confirm("Are you sure to delete " + itm + "?")) {
        delete_file(current_layer_folder() + "\\" + itm);

        // update file list
        setPitchLayerFileList(gCurrentPitchLayerSetup);
        searchAndSelectFileList(gMain.filePLList, "default");
        filePLListClick();
    }

    lvwPitchLayerSetupClick();
}

void btnEditPLClick()
{
    // NOTE(port): the original raised an index error without a selection.
    if (gMain.filePLList.itemIndex < 0) return;

    const std::string itm = gCurrentPitchLayerSetup.subFolder + "-" +
                            getUncoloredName(gMain.filePLList.selected()) + ".bmp";
    // error check
    const bool defaultFile = is_default_or_blank(itm);
    if (defaultFile)
        app().show_message("Warning! Default pitch component cannot be modified.");

    if (!app().confirm("Are you sure to run the pixel editor?")) return;
    if (gMain.filePLList.itemIndex < 0) return;

    openPixelEditor("pitch", SpriteSheetSetup{}, current_layer_folder() + "\\" + itm,
                    defaultFile, true);
}

void btnOpenFolderPLClick()
{
    if (gMain.filePLList.itemIndex < 0) return;
    shell_open(current_layer_folder());
}

// --- Adboards ----------------------------------------------------------------

void btnRevAdsSetupClick()
{
    if (!btnRevAdsSetupBegin()) return;
    selectComponent(6);
    showSetAdboards();
    btnRevAdsSetupEnd();
}

// btnAdboardSetupSet0/2/1Click (adboard 0, 2 and 1)
void btnAdboardSetupSet(int adboard)
{
    showAdboardSelector();
    applySelectedAdboard(adboard);
}

// btnAdboardSetupOption0/2/1Click
void btnAdboardSetupOption(int adboard)
{
    gAdboardEncoder.currentAdboard = adboard;
    showAdboardSetup();
}

void btnRandomizeCurrentAdboardClick()
{
    if (!app().confirm("Are you sure to randomize current adboards?")) return;
    randomizeCurrentAdboards();

    selectComponent(6);
}

void mnuSelectAnAdboardClick()
{
    if (s_popup.layer == 0 && gMainControls.chkEnableRevolvingAdboards) {
        btnRevAdsSetupClick();
    } else if (s_popup.adboard >= 0 && s_popup.adboard <= 2) {
        btnAdboardSetupSet(s_popup.adboard);
    }
    backupAdboards();
}

void showPopup(int kind, float x, float y)
{
    const auto &popup = app().ui().global<MainPopup>();
    popup.set_kind(kind);
    popup.set_x(x);
    popup.set_y(y);
    pushState();
    popup.set_tick(popup.get_tick() + 1);
}

// shpPitchPreviewMouseDown (right button): the menu of the detected component.
void shpPitchPreviewRightClick(float x, float y)
{
    if (!gMain.layoutEnabled) {
        app().show_message("default project protected.");
        return;
    }

    // adboards popup menu
    const int layer = gAdboardsSelectorOnPitch.selectedLayerIndex;
    const int adboard = gAdboardsSelectorOnPitch.selectedAdboardIndex;
    const int other = gAdboardsSelectorOnPitch.selectedOtherLayerIndex;
    const std::string subFolder = gAdboardsSelectorOnPitch.selectedOtherLayerSubFolder;

    if (layer != -1) {
        s_popup = {layer, adboard};
        const bool revolving = layer == 0 && gMainControls.chkEnableRevolvingAdboards;
        const auto &popup = app().ui().global<MainPopup>();
        popup.set_select_caption(revolving ? "Select revolving adboards" : "Select an adboard");
        popup.set_randomize_enabled(!revolving);

        gMainControls.lvwPitchLayerSetup = layer + kAdboardLayer0;
        lvwPitchLayerSetupClick();

        gMainControls.lvwPitchLayerSetupVirtual = 6;
        showPopup(0, x, y);
    } else if (other != -1) {
        // other component popup menu
        int idx = 0;
        if (other <= 5)
            idx = other;
        else if (other >= 14)
            idx = other - 7;
        gMainControls.lvwPitchLayerSetup = other;
        lvwPitchLayerSetupClick();

        gMainControls.lvwPitchLayerSetupVirtual = idx;
        pushState();

        if (subFolder == "benches" || subFolder == "coaching-lines" ||
            subFolder == "bench-staffs" || subFolder == "goal-net" || subFolder == "crowd" ||
            subFolder == "staffs-top" || subFolder == "staffs-bottom") {
            app().ui().global<MainPopup>().set_crowd_visible(subFolder == "crowd");
            showPopup(1, x, y);
        }
    }
}

// --- Create, check, publish -----------------------------------------------------

void cmbPreviewPitchTypeClick() { lvwPitchLayerSetupClick(); }

void resetPitchType()
{
    if (gPitchOpsControls.cmbPreviewPitchType != 0) {
        gPitchOpsControls.cmbPreviewPitchType = 0;
        pushState();
        cmbPreviewPitchTypeClick();
    }
}

// Scales a preview pitch down to the 268x352 pictures of SWOS, as Graphics32's
// TLinearResampler did: a triangle filter as wide as one target pixel.
// NOTE(port): not bit-exact with Graphics32's fixed point arithmetic.
Bitmap resizeLinear(const Bitmap &src, int width, int height)
{
    const int sw = src.width(), sh = src.height();
    const std::vector<uint8_t> rgb = src.to_rgb();

    struct Tap {
        int first = 0;
        std::vector<double> weights;
    };
    auto taps = [](int from, int to) {
        std::vector<Tap> out(to);
        const double scale = static_cast<double>(from) / to;
        const double radius = std::max(1.0, scale);
        for (int i = 0; i < to; ++i) {
            const double centre = (i + 0.5) * scale - 0.5;
            const int lo = static_cast<int>(std::ceil(centre - radius));
            const int hi = static_cast<int>(std::floor(centre + radius));
            Tap &t = out[i];
            t.first = std::clamp(lo, 0, from - 1);
            t.weights.assign(std::clamp(hi, 0, from - 1) - t.first + 1, 0.0);
            double sum = 0;
            for (int s = lo; s <= hi; ++s) {
                const double w = std::max(0.0, 1.0 - std::abs(s - centre) / radius);
                t.weights[std::clamp(s, 0, from - 1) - t.first] += w;
                sum += w;
            }
            if (sum > 0)
                for (double &w : t.weights) w /= sum;
        }
        return out;
    };
    const std::vector<Tap> tx = taps(sw, width), ty = taps(sh, height);

    std::vector<double> tmp(static_cast<size_t>(width) * sh * 3);
    for (int y = 0; y < sh; ++y)
        for (int x = 0; x < width; ++x)
            for (int c = 0; c < 3; ++c) {
                double v = 0;
                for (size_t k = 0; k < tx[x].weights.size(); ++k)
                    v += tx[x].weights[k] * rgb[(static_cast<size_t>(y) * sw + tx[x].first + k) * 3 + c];
                tmp[(static_cast<size_t>(y) * width + x) * 3 + c] = v;
            }

    Bitmap out(width, height, 32);
    for (int y = 0; y < height; ++y) {
        uint8_t *row = out.scanline(y);
        for (int x = 0; x < width; ++x) {
            for (int c = 0; c < 3; ++c) {
                double v = 0;
                for (size_t k = 0; k < ty[y].weights.size(); ++k)
                    v += ty[y].weights[k] *
                         tmp[((ty[y].first + k) * width + x) * 3 + c];
                row[x * 4 + 2 - c] = static_cast<uint8_t>(std::clamp(v + 0.5, 0.0, 255.0));
            }
            row[x * 4 + 3] = 0xFF;
        }
    }
    return out;
}

void showAmigaTileCount()
{
    const int count = gSpriteEncoderAmiga.pitch_sprite_cnt;
    if (count > 284) {
        app().show_message("Pitch creation fail!\r"
                           "Number of the maximum unique tiles exceeds 284: " +
                           int_to_str(count));
    } else {
        app().show_message("Pitch creation successful!\r"
                           "Number of the maximum unique tiles is less than 284: " +
                           int_to_str(count));
    }
}

void runSWOS()
{
    std::string param =
            " --no-intro --no-image-reels --new-scoreboard=1 --game-style=1 --screen-mode=2 "
            "--career-crash-fix=1111111 --new-show-result=1 --window-mode=1 --window-width=960 "
            "--window-height=540 --flashing-menu-cursor=2 --mouse-cursor=1";
    param += " --improved-pitch-palette=" + int_to_str(gProject.improvedPitchPalette);
    param += " --monitor-id=" + int_to_str(gGlobalOptions.monitorID);

    const std::string swos2020Dir = getSWOSDir();
    if (swos2020Dir.empty()) {
        app().show_message("SWOS 2020 not found.");
        return;
    }
    makePitchBmpFilesMute(false, gMainControls.cmbPitchNo);

    create_dir(swos2020Dir + "\\preview");
    for (int i = 0; i <= 5; ++i) {
        const std::string name = "\\pitch" + int_to_str(i + 1) + ".bmp";
        Bitmap src;
        src.load(gCurDir + "\\output" + name);
        resizeLinear(src, 268, 352).save(swos2020Dir + "\\preview" + name);
    }

    set_current_dir(swos2020Dir + "\\");
    shell_open("\"" + swos2020Dir + "\\swos-port-Release.exe" + "\"", param);
    set_current_dir(gCurDir);
}

void btnCreateAndTestClick()
{
    gDrawGrid = false;
    filePLListClick();

    resetPitchType();

    if (gGlobalOptions.editMode == 0) {
        {
            HourGlass cursor;
            if (gMainControls.chkRecreateSpriteFiles) convertAllSpriteSheets();
            gPitchDatBlkEncoder.make(gPitchEncoder.bmpRender, gMainControls.cmbPitchNo, true);
        }
        pushState();
        if (gMainControls.chkRunSWOS) runSWOS();
    } else {
        {
            HourGlass cursor;
            if (gMainControls.chkRecreateSpriteFiles) convertAllSpriteSheetsAmiga();
            gSpriteEncoderAmiga.makeMap(gPitchEncoder.bmpRender, gMainControls.cmbPitchNo, true);
        }
        pushState();
        showAmigaTileCount();

        if (gMainControls.chkRunSWOS) {
            {
                HourGlass cursor;
                addFilesToHDF();
            }
            set_current_dir(gCurDir + "\\test\\amiga-swos\\");
            shell_open("LControlRControl.exe");
            shell_open("swosUAE.exe");
            set_current_dir(gCurDir);
        }
    }
}

void btnCheckTilesClick()
{
    gDrawGrid = false;
    filePLListClick();

    gDrawGrid = app().ui().global<MainPitch>().get_tile_info();

    HourGlass cursor;
    // (changing the pitch type redraws the preview and switches the grid off)
    resetPitchType();

    convertAllSpriteSheets();
    gPitchDatBlkEncoder.make(gPitchEncoder.bmpRender, gMainControls.cmbPitchNo, true);
    drawGrid();
    pushPitchImages();
}

void btnCheckTilesAmigaClick()
{
    gDrawGrid = false;
    filePLListClick();

    gDrawGrid = app().ui().global<MainPitch>().get_amiga_tile_info();

    {
        HourGlass cursor;
        gSpriteEncoderAmiga.makeMap(gPitchEncoder.bmpRender, gMainControls.cmbPitchNo, true);
    }
    drawGrid();
    pushPitchImages();
    pushState();

    showAmigaTileCount();
}

} // namespace

// --- Selection ---------------------------------------------------------------------

void setPitchLayerFileList(const PitchLayerSetup &pls)
{
    gMain.filePLList.items = getPitchLayerFileList(pls);
    gMain.filePLList.itemIndex = -1;
    gMain.panPitchLayerFiles =
            pos("adboards-", pls.subFolder) > 0
                    ? std::string("Adboards Layout")
                    : "Pitch Component Files (" +
                              int_to_str(static_cast<long long>(gMain.filePLList.items.size())) +
                              ")";
    pushState();
}

void filePLListClick()
{
    // (also switches the grid off when nothing is selected)
    if (!gc::filePLListClick(gMain.filePLList.selected())) return;

    setPitchLayerOptions();
    applyPitchScales();
    syncSelectorInputs();
    backupAdboards();  // the component detection on the preview
    pushPitchImages();
    pushState();
}

void lvwPitchLayerSetupClick()
{
    const int plsIdx = gMainControls.lvwPitchLayerSetup;
    if (!layer_in_range(plsIdx)) return;

    const PitchLayerSetup pls = gPitchLayerSetup[gMainControls.cmbPitchNo][plsIdx];
    gCurrentPitchLayerSetup = pls;

    gMain.panHideFilePLList = pos("adboards-", pls.subFolder) > 0;
    if (gMain.panHideFilePLList) {
        updateAdboardsLayoutPanel();
        app().ui().global<MainPitch>().set_layout_image(to_image(gAdboardsLayoutForm.imgLayout));
    }

    setPitchLayerFileList(pls);

    if (gProgramStarted) focusList(3);

    gMain.filePLList.itemIndex =
            gMain.filePLList.items.empty()
                    ? -1
                    : searchItemIndexInList(gMain.filePLList.items, pls.selectedFile);
    filePLListClick();

    tutorialShow(gMainControls.lvwPitchLayerSetupVirtual + 4);

    setPitchLayerOptions();
    pushState();
}

// lvwPitchLayerSetupExit / ...VirtualExit drew a red frame round the selected
// row; the list does that by itself.
void lvwPitchLayerSetupExit() { pushState(); }

namespace {

void lvwPitchLayerSetupVirtualClick()
{
    const int idx = gMainControls.lvwPitchLayerSetupVirtual;
    if (idx < 0) return;

    if (idx <= 6)
        gMainControls.lvwPitchLayerSetup = idx;
    else if (idx <= 16)
        gMainControls.lvwPitchLayerSetup = idx + 7;
    lvwPitchLayerSetupClick();

    // NOTE(port): as in the original, a note edited before the component was
    // changed from a menu (not by clicking the list) is not saved.
    noteSetCurrent(std::max(gMainControls.lvwPitchLayerSetupVirtual, 0));
    noteLoad();
}

} // namespace

void selectComponent(int idx)
{
    gMainControls.lvwPitchLayerSetupVirtual = idx;
    lvwPitchLayerSetupVirtualClick();
    lvwPitchLayerSetupExit();
}

void selectPitchTab(int pitch)
{
    if (pitch < 0 || pitch >= MAX_PITCH) return;
    if (gProgramStarted) noteSave();

    gMainControls.cmbPitchNo = pitch;
    if (gProgramStarted) {
        syncSelectorInputs();
        backupAdboards();
    }
    lvwPitchLayerSetupClick();
    lvwPitchLayerSetupExit();
}

void cmbPitchNoClick()
{
    selectPitchTab(gMainControls.cmbPitchNo);
    syncSelectorInputs();
    backupAdboards();
    lvwPitchLayerSetupClick();
}

void cmbShadowColorClick()
{
    if (!layer_in_range(gMainControls.lvwPitchLayerSetup)) return;
    gShadowMaker.setup(gCurrentPitchLayerSetup);
    gShadowMaker.getFromUI();
    gShadowMaker.save(gMainControls.lvwPitchLayerSetup, true);

    lvwPitchLayerSetupClick();
}

void btnAdjustColorClick()
{
    gAdjustObjectShadowColor = true;
    filePLListClick();
    gAdjustObjectShadowColor = false;

    lvwPitchLayerSetupClick();
}

void drawShadowEffect()
{
    lvwPitchLayerSetupClick();

    if (!layer_in_range(gMainControls.lvwPitchLayerSetup)) return;
    const int pitchNo = gMainControls.cmbPitchNo;

    PitchLayerSetup pls;
    for (int i = 0; i < std::min(gPitchLayerSetupCnt, MAX_PITCH_LAYER); ++i) {
        pls = gPitchLayerSetup[pitchNo][i];
        if (pls.subFolder == "shadow") break;
    }

    gShadowEncoder.drawQuick(gPitchEncoder.bmpRender, pls);
    gPitchViews.imgPitchPreview = gPitchEncoder.bmpRender;
    pushPitchImages();
}

void syncSelectorInputs()
{
    // cmbPreviewPitchScaleFactor.Text
    const int tenths = static_cast<int>(std::lround(getPitchPreviewScale() * 10));
    gAdboardsSelectorOnPitch.cmbPreviewPitchScaleFactor =
            int_to_str(tenths / 10) + "." + int_to_str(tenths % 10) + "X";
}

float getPitchPreviewScale()
{
    return getScaleFactor(app().ui().global<MainPitch>().get_pitch_scale_index());
}

void mnuCreateAndPublish()
{
    setPageMain(tabPitches);
    gMain.pagePitchesPreview = gGlobalOptions.editMode == 0 ? tabPitchPreview
                                                            : tabPitchPreviewAmiga;
    pushState();
    mnuCreateAndPublishClick();
    // timAutoPitch1Button
    selectPitchTab(0);
}

// --- Events ------------------------------------------------------------------------

void pitchListClicked(int list, int row)
{
    if (list == 5) {
        // lvwPitchLayerSetupVirtualMouseDown
        if (gProgramStarted) noteSave();
        gMainControls.lvwPitchLayerSetupVirtual = row;
        lvwPitchLayerSetupVirtualClick();
    } else {
        gMain.filePLList.itemIndex = row;
        filePLListClick();
    }
}

void pitchListMoved(int list, int row)
{
    if (list == 5) gMainControls.lvwPitchLayerSetupVirtual = row;
}

void pitchCombo(const std::string &id, int index)
{
    const auto &p = app().ui().global<MainPitch>();
    if (id == "pitch") {
        selectPitchTab(index);
    } else if (id == "layer-scale") {
        p.set_layer_zoom(getScaleFactor(index));
        p.set_layer_center_tick(p.get_layer_center_tick() + 1);
    } else if (id == "pitch-scale") {
        p.set_pitch_zoom(getScaleFactor(index));
        syncSelectorInputs();
        gAdboardsSelectorOnPitch.setup(0, gMainControls.cmbPitchNo);
        p.set_pitch_center_tick(p.get_pitch_center_tick() + 1);
    } else if (id == "amiga-pitch-scale") {
        p.set_amiga_zoom(getScaleFactor(index));
        p.set_amiga_center_tick(p.get_amiga_center_tick() + 1);
    } else if (id == "pitch-type") {
        gPitchOpsControls.cmbPreviewPitchType = index;
        cmbPreviewPitchTypeClick();
    } else if (id == "layout-check") {
        AdboardsLayoutForm &f = gAdboardsLayoutForm;
        bool *const boxes[8] = {&f.chkAdboardsNormal,       &f.chkAdboardsTop,
                                &f.chkAdboardsLeftTop,      &f.chkAdboardsRightTop,
                                &f.chkAdboardsLeftBottom,   &f.chkAdboardsRightBottom,
                                &f.chkAdboardsBottom,       &f.chkAdboardsBottom2};
        if (index >= 0 && index < 8) clickAdboardsLayoutCheckbox(*boxes[index]);
    }
}

// ApplicationEvents1Message: the wheel over a preview changes its scale.
void pitchWheel(int view, float delta)
{
    if (gMain.pageMain != tabPitches) return;
    const auto &p = app().ui().global<MainPitch>();
    const int step = delta > 0 ? 1 : -1;
    if (view == 1 && gMain.pagePitchesPreview == tabLayerPreview) {
        p.set_layer_scale_index(std::clamp(p.get_layer_scale_index() + step, 0, 22));
        p.set_layer_zoom(getScaleFactor(p.get_layer_scale_index()));
    } else if (view == 2 && gMain.pagePitchesPreview == tabPitchPreview) {
        p.set_pitch_scale_index(std::clamp(p.get_pitch_scale_index() + step, 0, 22));
        p.set_pitch_zoom(getScaleFactor(p.get_pitch_scale_index()));
        syncSelectorInputs();
        gAdboardsSelectorOnPitch.setup(0, gMainControls.cmbPitchNo);
        hideCursor();
    }
}

bool pitchCommand(const std::string &id)
{
    if (id == "chk-revolving") {
        gMainControls.chkEnableRevolvingAdboards = !gMainControls.chkEnableRevolvingAdboards;
        gMain.btnRevAdsSetupEnabled = gMainControls.chkEnableRevolvingAdboards;
        chkEnableRevolvingAdboardsClick();
    } else if (id == "chk-corner-flags") {
        gMainControls.chkEnableCornerFlags = !gMainControls.chkEnableCornerFlags;
        filePLListClick();
    } else if (id == "chk-improved-palette") {
        gMainControls.chkImprovedPitchPalette = !gMainControls.chkImprovedPitchPalette;
        gProject.improvedPitchPalette = gMainControls.chkImprovedPitchPalette ? 1 : 0;
        gPaletteChanger.load();
        lvwPitchLayerSetupClick();
    } else if (id == "chk-run-swos") {
        gMainControls.chkRunSWOS = !gMainControls.chkRunSWOS;
    } else if (id == "rev-setup") {
        btnRevAdsSetupClick();
    } else if (id == "create-and-test") {
        btnCreateAndTestClick();
    } else if (id == "check-tiles") {
        btnCheckTilesClick();
    } else if (id == "check-tiles-amiga") {
        btnCheckTilesAmigaClick();
    } else if (id == "browse-pitches") {
        showBrowsePitches();
        lvwPitchLayerSetupClick();
    } else if (id == "pl-new") {
        btnNewPLClick();
    } else if (id == "pl-rename") {
        btnRenamePLClick();
    } else if (id == "pl-save-as") {
        btnSaveAsPLClick();
    } else if (id == "pl-delete") {
        btnDeletePLClick();
    } else if (id == "pl-edit") {
        btnEditPLClick();
    } else if (id == "pl-refresh" || id == "pl-redraw") {
        lvwPitchLayerSetupClick();
    } else if (id == "pl-open-folder") {
        btnOpenFolderPLClick();
    } else if (id == "layout-default") {
        setAdboardsLayoutPreset(AdboardsLayoutPreset::Default);
    } else if (id == "layout-top-bottom-1") {
        setAdboardsLayoutPreset(AdboardsLayoutPreset::TopBottom1);
    } else if (id == "layout-top-bottom-2") {
        setAdboardsLayoutPreset(AdboardsLayoutPreset::TopBottom2);
    } else if (id == "layout-4-way-1") {
        setAdboardsLayoutPreset(AdboardsLayoutPreset::FourWay1);
    } else if (id == "layout-4-way-2") {
        setAdboardsLayoutPreset(AdboardsLayoutPreset::FourWay2);
    } else if (id == "pop-select-adboard") {
        mnuSelectAnAdboardClick();
    } else if (id == "pop-set-options") {
        if (s_popup.adboard >= 0 && s_popup.adboard <= 2) btnAdboardSetupOption(s_popup.adboard);
    } else if (id == "pop-randomize-group") {
        btnRandomizeCurrentAdboardClick();
    } else if (id == "pop-shadow-color") {
        showSetShadowColor();
    } else if (id == "pop-crowd-creator") {
        btnNewPLClick();
    } else {
        return false;
    }
    return true;
}

void initPitchCallbacks()
{
    const auto &actions = app().ui().global<MainActions>();

    // imgPitchPreviewMouseMove: only looks the component up, so it runs at once.
    actions.on_pitch_moved([](float x, float y, float scrollX, float scrollY) {
        if (gMain.busy || app().in_modal() || !gProgramStarted) return;
        AdboardsSelectorOnPitch &selector = gAdboardsSelectorOnPitch;
        selector.hScrollPosition = scrollX;
        selector.vScrollPosition = scrollY;
        selector.getAdboard(static_cast<int>(x) + static_cast<int>(scrollX),
                            static_cast<int>(y) + static_cast<int>(scrollY));
        pushCursor();
    });
    actions.on_pitch_pressed([](int button, bool onCursor, float x, float y) {
        if (button != 2) return;
        mainCommand([onCursor, x, y] {
            if (onCursor) {
                shpPitchPreviewRightClick(x, y);
            } else if (gAdboardsSelectorOnPitch.selectedLayerIndex == -1 &&
                       gAdboardsSelectorOnPitch.selectedOtherLayerIndex == -1) {
                // imgPitchPreviewMouseDown
                gMainControls.lvwPitchLayerSetup = 0;
                lvwPitchLayerSetupClick();

                gMainControls.lvwPitchLayerSetupVirtual = 0;
                lvwPitchLayerSetupExit();
            }
        });
    });
    // lvwPitchLayerSetupVirtualMouseMove / filePLListMouseMove
    actions.on_list_hovered([](int) {
        if (gAdboardsSelectorOnPitch.shapeCursor.Visible) hideCursor();
    });
}

} // namespace gc::ui
