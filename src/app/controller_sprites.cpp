// controller_sprites.cpp -- the main form's sprite sheet pages (Default Sprites,
// Sprites for PC and Amiga) and the developer's Debug page.
#include "controller_internal.h"

#include "adboard.h"
#include "adboard_ops.h"
#include "dialogs.h"
#include "pitch_encoder.h"
#include "pitch_ops.h"
#include "project.h"
#include "rtl.h"
#include "shadow.h"
#include "sprite_encoder.h"
#include "sprite_encoder_amiga.h"
#include "sprite_ops.h"
#include "sys_paths.h"
#include "ui_util.h"

#include <algorithm>

namespace gc::ui {

namespace {

Bitmap s_preview;       // imgSpriteSheetPreviewCopy.Bitmap
Bitmap s_amigaPreview;  // imgSpriteSheetPreviewAmiga.Bitmap

template <typename T>
bool in_range(int idx, const std::vector<T> &v)
{
    return idx >= 0 && idx < static_cast<int>(v.size());
}

std::string current_sheet_folder()
{
    return gCurDir + "\\engine\\sprite-sheet\\" + gCurrentSpriteSheetSetup.folderName + "\\" +
           gCurrentSpriteSheetSetup.fileName;
}

std::string current_amiga_folder()
{
    return gCurDir + "\\engine\\sprite-sheet-amiga\\" + gCurrentSpriteSheetSetupAmiga.folder +
           "\\" + gCurrentSpriteSheetSetupAmiga.subFolder;
}

bool is_default_or_blank(const std::string &fileName)
{
    return pos("-default.bmp", fileName) > 0 || pos("-blank.bmp", fileName) > 0;
}

// ComboBox Items[ItemIndex] of the two sheet scale selectors.
void apply_scale(bool amiga)
{
    const auto &s = app().ui().global<MainSprites>();
    if (amiga)
        s.set_amiga_zoom(getScaleFactor(s.get_amiga_scale_index()));
    else
        s.set_zoom(getScaleFactor(s.get_scale_index()));
}

// --- The pixel editors ----------------------------------------------------------

// The part btnEditClick, btnEditAmigaClick (and btnEditPLClick) share: finds the
// chosen editor and prepares it. "" when it is not installed.
std::string pixel_editor(const char *mode, const SpriteSheetSetup &sss)
{
    std::string exe;
    if (gGlobalOptions.programName == "usenti") {
        exe = gCurDir + "\\" + "\\tools\\pixel-editor\\" + "usenti\\usenti.exe";
        gGlobalOptions.setUsentiOptions(mode, sss);
    } else if (gGlobalOptions.programName == "gimp") {
        exe = getGIMPDir() + "\\" + getGIMPExe();
        // NOTE(port): without GIMP there is no preference file to adjust.
        if (file_exists(exe)) gGlobalOptions.setGIMPOptions(mode, sss);
    } else if (gGlobalOptions.programName == "photoshop") {
        exe = getPhotoshopDir() + "\\" + "Photoshop.exe";
    }

    if (!file_exists(exe)) {
        app().show_message(Uppercase0(gGlobalOptions.programName) +
                           " not found. Please check the installation of the pixel editor");
        return {};
    }
    return exe;
}

} // namespace

bool openPixelEditor(const char *mode, const SpriteSheetSetup &sss, const std::string &source,
                     bool defaultFile, bool quoted)
{
    const std::string exe = pixel_editor(mode, sss);
    if (exe.empty()) return false;

    std::string param = source;
    if (defaultFile) {
        // a default file is only shown, from a copy
        param = gCurDir + "\\temp\\temp-view.bmp";
        copy_file(source, param, false);
    }
    if (quoted) param = "\"" + param + "\"";

    if (gGlobalOptions.programName == "gimp") set_current_dir(getGIMPDir());
    shell_open(exe, param);
    set_current_dir(gCurDir);
    return true;
}

// --- Sprites (PC) -------------------------------------------------------------------

void setSpriteSheetFileList(const SpriteSheetSetup &sss)
{
    gMain.fileSSList.items = getSpriteSheetFileList(sss);
    gMain.fileSSList.itemIndex = -1;
    gMain.panSpriteSheetFiles =
            "Sprite Sheet Files (" +
            int_to_str(static_cast<long long>(gMain.fileSSList.items.size())) + ")";
    pushState();
}

void lvwSpriteSheetSetupClick()
{
    const int idx = gMainControls.lvwSpriteSheetSetup;
    if (!in_range(idx, gSpriteSheetSetup)) return;

    const SpriteSheetSetup sss = gSpriteSheetSetup[idx];
    setSpriteSheetFileList(sss);

    if (gProgramStarted) focusList(1);

    gCurrentSpriteSheetSetup = sss;
    gMain.fileSSList.itemIndex =
            gMain.fileSSList.items.empty()
                    ? -1
                    : searchItemIndexInList(gMain.fileSSList.items, sss.selectedFile);
    fileSSListClick();
}

void fileSSListClick()
{
    const std::string itm = gMain.fileSSList.selected();
    const int idx0 = gMainControls.lvwSpriteSheetSetup;
    if (gMain.fileSSList.itemIndex < 0 || !in_range(idx0, gSpriteSheetSetup)) {
        pushState();
        return;
    }

    gSpriteSheetSetup[idx0].selectedFile = itm;
    pushState();

    // show preview image
    // NOTE(port): as in the original this uses gCurrentSpriteSheetSetup, which
    // the revolving adboards change to their own sheet.
    s_preview.load(current_sheet_folder() + "\\" + gCurrentSpriteSheetSetup.fileName + "-" + itm +
                   ".bmp");
    apply_scale(false);
    app().ui().global<MainSprites>().set_preview(to_image(s_preview));
}

namespace {

void btnNewClick()
{
    if (gMain.fileSSList.itemIndex < 0) return;
    showNewSpriteSheet();
}

void btnRenameClick()
{
    if (gMain.fileSSList.itemIndex < 0) return;
    if (is_default_or_blank(gCurrentSpriteSheetSetup.fileName + "-" +
                            gMain.fileSSList.selected() + ".bmp")) {
        app().show_message("Warning! Default sprite sheet cannot be modified.");
        return;
    }
    showRenameSpriteSheet();
}

void btnSaveAsClick()
{
    if (gMain.fileSSList.itemIndex < 0) return;
    showSaveAsSpriteSheet();
}

void btnDeleteClick()
{
    if (gMain.fileSSList.itemIndex < 0) return;
    const std::string itm =
            gCurrentSpriteSheetSetup.fileName + "-" + gMain.fileSSList.selected() + ".bmp";

    if (is_default_or_blank(itm)) {
        app().show_message("Warning! Default sprite sheet cannot be deleted.");
        return;
    }

    if (app().confirm("Are you sure to delete " + itm + "?")) {
        delete_file(current_sheet_folder() + "\\" + itm);

        // update file list
        setSpriteSheetFileList(gCurrentSpriteSheetSetup);
        searchAndSelectFileList(gMain.fileSSList, "default");
        fileSSListClick();
    }
}

void btnEditClick()
{
    // NOTE(port): the original raised an index error without a selection.
    if (gMain.fileSSList.itemIndex < 0) return;

    // open revolving adboard selector
    const SpriteSheetSetup sss = gCurrentSpriteSheetSetup;
    const std::string itm = sss.fileName + "-" + gMain.fileSSList.selected() + ".bmp";
    const bool defaultFile = is_default_or_blank(itm);
    if (sss.fileName == "revolving-adboards") {
        if (defaultFile) {
            app().show_message("Warning! Default sprite sheet cannot be modified.");
            return;
        }
        gSetAdboardsForm.FormActivate();
        showSetAdboards();
        fileSSListClick();
        return;
    }

    if (!app().confirm("Are you sure to run the pixel editor?")) return;

    // error check
    if (defaultFile) app().show_message("Warning! Default sprite sheet cannot be modified.");

    if (gMain.fileSSList.itemIndex < 0) return;
    openPixelEditor("sprite", sss, current_sheet_folder() + "\\" + itm, defaultFile, false);
}

void btnOpenFolderClick()
{
    if (gMain.fileSSList.itemIndex < 0) return;
    shell_open(current_sheet_folder());
}

// --- Sprites (Amiga) ---------------------------------------------------------

void btnNewAmigaClick()
{
    if (gMain.fileSSListAmiga.itemIndex < 0) return;
    showNewSpriteSheetAmiga();
}

void btnRenameAmigaClick()
{
    if (gMain.fileSSListAmiga.itemIndex < 0) return;
    if (is_default_or_blank(gMain.fileSSListAmiga.selected())) {
        app().show_message("Warning! Default sprite sheet cannot be modified.");
        return;
    }
    showRenameSpriteSheetAmiga();
}

void btnSaveAsAmigaClick()
{
    if (gMain.fileSSListAmiga.itemIndex < 0) return;
    showSaveAsSpriteSheetAmiga();
}

void btnDeleteAmigaClick()
{
    if (gMain.fileSSListAmiga.itemIndex < 0) return;
    const std::string itm = gMain.fileSSListAmiga.selected();

    if (is_default_or_blank(itm)) {
        app().show_message("Warning! Default sprite sheet cannot be deleted.");
        return;
    }

    if (app().confirm("Are you sure to delete " + itm + "?")) {
        delete_file(current_amiga_folder() + "\\" + itm);

        // update file list
        setSpriteSheetFileListAmiga(gCurrentSpriteSheetSetupAmiga);
        searchAndSelectFileList(gMain.fileSSListAmiga,
                                gCurrentSpriteSheetSetupAmiga.subFolder + "-" + "default" +
                                        ".bmp");
        fileSSListAmigaClick();
    }
}

void btnEditAmigaClick()
{
    // NOTE(port): the original raised an index error without a selection.
    if (gMain.fileSSListAmiga.itemIndex < 0) return;

    SpriteSheetSetup sss = gCurrentSpriteSheetSetup;
    sss.width = 16;
    sss.height = 16;

    const std::string itm = gMain.fileSSListAmiga.selected();
    const bool defaultFile = is_default_or_blank(itm);
    if (defaultFile) app().show_message("Warning! Default sprite sheet cannot be modified.");

    if (!app().confirm("Are you sure to run the pixel editor?")) return;

    openPixelEditor("sprite", sss, current_amiga_folder() + "\\" + itm, defaultFile, false);
}

void btnOpenFolderAmigaClick()
{
    if (gMain.fileSSListAmiga.itemIndex < 0) return;
    shell_open(current_amiga_folder());
}

// --- Default sprites -----------------------------------------------------------

void btnCreateSpriteSheetClick()
{
    const auto &s = app().ui().global<MainSprites>();
    const int idx = s.get_default_current();
    if (!in_range(idx, gSpriteSheetSetupDefault)) return;

    createSpriteSheet(idx);
    s.set_default_preview(to_image(gSpriteEncoder.previewImage));
}

void btnCreateAllSpriteSheetClick()
{
    HourGlass cursor;
    const int n = static_cast<int>(gSpriteSheetSetupDefault.size());
    for (int i = 0; i < n; ++i) {
        app().ui().global<MainSprites>().set_default_current(i);
        btnCreateSpriteSheetClick();
    }
}

// --- Debug ---------------------------------------------------------------------

void speedButton2Click()  // "Rotate Bitmap Test"
{
    Bitmap bmp, bmp2;
    bmp.load(gCurDir + "\\engine\\adboards\\games.bmp");
    bmp2.load(gCurDir + "\\engine\\component\\blank.bmp");
    gAdboardEncoder.transparentBltRotate(bmp2, 0, 0, 128, 6, bmp, 0, 0, 112, 144, 0, 270);
    gPaletteChanger.setPalette(bmp2, 6);
    bmp2.save(gCurDir + "\\engine\\adboards\\_rotate_test_270.bmp");
}

bool debugCommand(const std::string &id)
{
    const auto &debug = app().ui().global<MainDebug>();
    if (id == "debug-test0") {
        std::string memo;
        for (int i = 0; i < MAX_SPRITES; ++i)
            memo += int_to_str(gSpriteEncoder.spriteIndex[i]) + "\n";
        debug.set_picture({});
        debug.set_memo(str(memo));
    } else if (id == "debug-test1") {
        debug.set_memo({});
        convertCurrentSpriteSheet(gMain.fileSSList.selected());
    } else if (id == "debug-load-bitmap" || id == "debug-unused") {
        // (empty in the original)
    } else if (id == "debug-text-adboards") {
        AdboardGenerator generator;
        generator.loadAdboardText("adboards-text.txt");
        generator.loadAdboardCharSetup("adboards-chars-nx5-font");
        generator.generate("adboards-chars-nx5");
    } else if (id == "debug-rotate") {
        speedButton2Click();
    } else if (id == "debug-gimp-dir") {
        app().show_message(getGIMPDir());
    } else if (id == "debug-replace-color") {
        Bitmap bmp;
        bmp.load(gCurDir + "\\engine\\component\\field\\benches\\benches-default.bmp");
        gShadowMaker.replaceShadowColorInBitmap(bmp, 4);
        debug.set_picture(to_image(bmp));
    } else if (id == "debug-get-pixels") {
        gSpriteEncoderAmiga.getPixelsFromBmp(gCurDir + "\\engine\\sprite-sheet-amiga\\test2.bmp");
    } else {
        return false;
    }
    return true;
}

} // namespace

void setSpriteSheetFileListAmiga(const SpriteSheetSetupAmiga &sss)
{
    gMain.fileSSListAmiga.items = getSpriteSheetFileListAmiga(sss);
    gMain.fileSSListAmiga.itemIndex = -1;
    gMain.panSpriteSheetFilesAmiga =
            "Sprite Sheet Files (" +
            int_to_str(static_cast<long long>(gMain.fileSSListAmiga.items.size())) + ")";
    pushState();
}

void lvwSpriteSheetSetupAmigaClick()
{
    const int idx = gMainControls.lvwSpriteSheetSetupAmiga;
    if (!in_range(idx, gSpriteSheetSetupAmiga)) return;

    const SpriteSheetSetupAmiga sss = gSpriteSheetSetupAmiga[idx];
    setSpriteSheetFileListAmiga(sss);

    if (gProgramStarted) focusList(2);

    gCurrentSpriteSheetSetupAmiga = sss;
    gMain.fileSSListAmiga.itemIndex =
            gMain.fileSSListAmiga.items.empty()
                    ? -1
                    : searchItemIndexInList(gMain.fileSSListAmiga.items,
                                            sss.subFolder + "-" + sss.selectedFile + ".bmp");
    fileSSListAmigaClick();
}

void fileSSListAmigaClick()
{
    const int idx = gMain.fileSSListAmiga.itemIndex;
    const int idx0 = gMainControls.lvwSpriteSheetSetupAmiga;
    if (idx < 0 || !in_range(idx0, gSpriteSheetSetupAmiga)) {
        pushState();
        return;
    }

    const std::string file = gMain.fileSSListAmiga.selected();
    const int len = static_cast<int>(gCurrentSpriteSheetSetupAmiga.subFolder.size());
    const std::string itm =
            copy_str(file, len + 2, static_cast<int>(file.size()) - (len + 2) + 1 - 4);

    gSpriteSheetSetupAmiga[idx0].selectedFile = itm;
    gCurrentSpriteSheetSetupAmiga = gSpriteSheetSetupAmiga[idx0];
    pushState();

    s_amigaPreview.load(current_amiga_folder() + "\\" + file);
    apply_scale(true);
    app().ui().global<MainSprites>().set_amiga_preview(to_image(s_amigaPreview));
}

// cmbSpriteSheetPreviewScaleFactor(Amiga)Click
void spriteScaleClick(bool amiga)
{
    if (amiga) {
        lvwSpriteSheetSetupAmigaClick();
        apply_scale(true);
        fileSSListAmigaClick();
    } else {
        lvwSpriteSheetSetupClick();
        apply_scale(false);
        fileSSListClick();
    }
}

// The wheel over the (PC) sheet preview changes its scale.
void spriteWheel(float delta)
{
    if (gMain.pageMain != tabSprites) return;
    const auto &s = app().ui().global<MainSprites>();
    s.set_scale_index(std::clamp(s.get_scale_index() + (delta > 0 ? 1 : -1), 0, 22));
    apply_scale(false);
}

void pushSpriteImages()
{
    const auto &s = app().ui().global<MainSprites>();
    s.set_preview(to_image(s_preview));
    s.set_amiga_preview(to_image(s_amigaPreview));
    s.set_default_preview(to_image(gSpriteEncoder.previewImage));
}

void spriteListClicked(int list, int row)
{
    if (list == 3) {
        gMainControls.lvwSpriteSheetSetup = row;
        lvwSpriteSheetSetupClick();
    } else if (list == 4) {
        gMain.fileSSList.itemIndex = row;
        fileSSListClick();
    } else if (list == 1) {
        gMainControls.lvwSpriteSheetSetupAmiga = row;
        lvwSpriteSheetSetupAmigaClick();
    } else if (list == 2) {
        gMain.fileSSListAmiga.itemIndex = row;
        fileSSListAmigaClick();
    }
}

// The selection moved without a click. (A file list keeps its selection on a
// right click: pushState puts it back.)
void spriteListMoved(int list, int row)
{
    if (list == 0)
        app().ui().global<MainSprites>().set_default_current(row);
    else if (list == 1)
        gMainControls.lvwSpriteSheetSetupAmiga = row;
    else if (list == 3)
        gMainControls.lvwSpriteSheetSetup = row;
}

bool spriteCommand(const std::string &id)
{
    if (id == "ss-new") btnNewClick();
    else if (id == "ss-rename") btnRenameClick();
    else if (id == "ss-save-as") btnSaveAsClick();
    else if (id == "ss-delete") btnDeleteClick();
    else if (id == "ss-edit") btnEditClick();
    else if (id == "ss-refresh") lvwSpriteSheetSetupClick();
    else if (id == "ss-open-folder") btnOpenFolderClick();
    else if (id == "ss-convert") convertCurrentSpriteSheet(gMain.fileSSList.selected());
    else if (id == "ss-new-amiga") btnNewAmigaClick();
    else if (id == "ss-rename-amiga") btnRenameAmigaClick();
    else if (id == "ss-save-as-amiga") btnSaveAsAmigaClick();
    else if (id == "ss-delete-amiga") btnDeleteAmigaClick();
    else if (id == "ss-edit-amiga") btnEditAmigaClick();
    else if (id == "ss-refresh-amiga") lvwSpriteSheetSetupAmigaClick();
    else if (id == "ss-open-folder-amiga") btnOpenFolderAmigaClick();
    else if (id == "ss-convert-amiga")
        convertCurrentSpriteSheetAmiga(gMain.fileSSListAmiga.selected());
    else if (id == "create-all-dat") {
        HourGlass cursor;
        convertAllSpriteSheets();
    } else if (id == "create-all-raw") {
        HourGlass cursor;
        convertAllSpriteSheetsAmiga();
    } else if (id == "create-sheet") {
        btnCreateSpriteSheetClick();
    } else if (id == "create-all-sheets") {
        btnCreateAllSpriteSheetClick();
    } else {
        return debugCommand(id);
    }
    return true;
}

} // namespace gc::ui
