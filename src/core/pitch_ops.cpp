// pitch_ops.cpp -- see pitch_ops.h.
#include "pitch_ops.h"

#include "adboard.h"
#include "amiga_palette.h"
#include "pitch_dat_blk.h"
#include "pitch_encoder.h"
#include "project.h"
#include "rtl.h"
#include "shadow.h"
#include "sprite_encoder_amiga.h"
#include "sprite_ops.h"
#include "sys_paths.h"

#include <algorithm>

namespace gc {

PitchOpsControls gPitchOpsControls;
PitchViews gPitchViews;

namespace {

// Screen.Cursor := crHourGlass ... crDefault
struct BusyCursor {
    BusyCursor() { host().set_busy_cursor(true); }
    ~BusyCursor() { host().set_busy_cursor(false); }
};

std::string layer_file(const PitchLayerSetup &pls, const std::string &selectedFile)
{
    return gCurDir + "\\engine\\component\\" + pls.folder + "\\" + pls.subFolder + "\\" +
           pls.subFolder + "-" + selectedFile + ".bmp";
}

bool current_layer_valid()
{
    const int pitchNo = gMainControls.cmbPitchNo;
    const int idx = gMainControls.lvwPitchLayerSetup;
    return pitchNo >= 0 && pitchNo < MAX_PITCH && idx >= 0 && idx < MAX_PITCH_LAYER;
}

// (0, 0) pixel colour of the outer-1 layer, the target of the shadow colour
// adjustment.
void load_outer_color(int pitchNo)
{
    const PitchLayerSetup &outer = gPitchLayerSetup[pitchNo][4];
    Bitmap bmp;
    bmp.load(layer_file(outer, outer.selectedFile));
    const COLORREF c = bmp.pixel(0, 0);
    gOuterColor.rgbtRed = GetRValue(c);
    gOuterColor.rgbtGreen = GetGValue(c);
    gOuterColor.rgbtBlue = GetBValue(c);
}

void render_layer_preview(int pitchNo, int idx0, const std::string &itm)
{
    PitchLayerSetup pls = gPitchLayerSetup[pitchNo][idx0];
    if (pos("adboards-", pls.subFolder) == 0) {
        Bitmap bmp;
        bmp.load(layer_file(gCurrentPitchLayerSetup, itm));
        if (bmp.width() == 672) {
            gPitchViews.imgLayerPreview = bmp;
        } else {
            gPitchEncoder.clear();
            gPitchEncoder.render(idx0, pls);
            gPitchViews.imgLayerPreview = gPitchEncoder.bmpRender;
        }
    } else {
        // all adboard layers on top of each other
        Bitmap bmp, bmp2;
        for (int i = 6; i <= 13; ++i) {
            pls = gPitchLayerSetup[pitchNo][i];
            const std::string fn = layer_file(pls, pls.selectedFile);
            if (i == 6) {
                bmp.load(fn);
            } else {
                bmp2.load(fn);
                bmp.transparent_blt(0, 0, 672, 880, bmp2, 0, 0, 672, 880, RGB(112, 144, 0));
            }
        }
        gPitchViews.imgLayerPreview = std::move(bmp);
    }
}

void render_pitch_preview(int pitchNo)
{
    gPitchEncoder.reset();
    gPitchEncoder.clear();
    for (int i = 0; i < std::min(gPitchLayerSetupCnt, MAX_PITCH_LAYER); ++i) {
        const PitchLayerSetup pls = gPitchLayerSetup[pitchNo][i];

        if (pls.subFolder == "shadow")
            gShadowEncoder.drawQuick(gPitchEncoder.bmpRender, pls);
        else
            gPitchEncoder.render(i, pls);

        // (the corner flags are no longer drawn after layer 3)
    }
}

std::string expand_parent_dir()
{
    const std::wstring path = widen(gCurDir + "\\..");
    wchar_t buf[MAX_PATH * 4];
    const DWORD n = GetFullPathNameW(path.c_str(), static_cast<DWORD>(std::size(buf)), buf,
                                     nullptr);
    return narrow(std::wstring_view(buf, n < std::size(buf) ? n : 0));
}

std::string pitch_progress_label(int i)
{
    if (i != 5) return "Pitch " + int_to_str(i + 1) + " files are being created...";
    return "Training pitch files are being created...";
}

void select_pitch(int pitchNo)
{
    gMainControls.cmbPitchNo = pitchNo;
    host().main_controls_changed();
}

void open_output_dir(const std::string &dir)
{
    if (!directory_exists(dir)) {
        host().show_message("Output folder not created yet: " + dir);
        return;
    }
    shell_open(dir);
}

} // namespace

// --- Layer file list -------------------------------------------------------

std::string PLS_Restore(const PitchLayerSetup &pls, const std::string &itm)
{
    return pls.subFolder + "-" + itm + ".bmp";
}

std::string PLS_Strip(const PitchLayerSetup &pls, const std::string &itm)
{
    const int ln = static_cast<int>(pls.subFolder.size());
    return copy_str(itm, ln + 2, static_cast<int>(itm.size()) - (ln + 2 + 3));
}

std::vector<std::string> getPitchLayerFileList(const PitchLayerSetup &pls)
{
    const std::string dir =
            gCurDir + "\\engine\\component\\" + pls.folder + "\\" + pls.subFolder;

    const bool selColored = pos("[", pls.selectedFile) > 0 && pos("]", pls.selectedFile) > 0;
    const std::string header = selColored ? getUncoloredName(pls.selectedFile) : pls.selectedFile;

    // added striped: the colour variants are not listed ...
    std::vector<std::string> list;
    for (const std::string &itm : list_files(dir, "*.bmp")) {
        const bool itmColored = pos("[", itm) > 0 && pos("]", itm) > 0;
        if (!itmColored) list.push_back(PLS_Strip(pls, itm));
    }

    // ... except the selected one, which replaces its plain version
    if (selColored)
        for (std::string &itm : list)
            if (header == itm) itm = pls.selectedFile;

    // sort for default and blank
    auto move_to = [&list](const char *name, size_t target) {
        for (size_t i = 0; i < list.size(); ++i) {
            if (i != target && list[i] == name) {
                list.erase(list.begin() + i);
                // NOTE(port): clipped for a folder holding nothing but "blank"
                list.insert(list.begin() + std::min(target, list.size()), name);
                break;
            }
        }
    };
    move_to("default", 0);
    move_to("blank", 1);

    return list;
}

int searchItemIndexInList(const std::vector<std::string> &list, const std::string &itm)
{
    for (size_t i = 0; i < list.size(); ++i)
        if (list[i] == itm) return static_cast<int>(i);
    return 0;
}

// --- Selecting and rendering -------------------------------------------------

bool filePLListClick(const std::string &selectedItem)
{
    gDrawGrid = false;

    if (selectedItem.empty() || !current_layer_valid()) return false;
    const std::string itm = selectedItem;  // may alias a global changed below
    const int pitchNo = gMainControls.cmbPitchNo;

    // Adjust object shadow color: load the (0, 0) pixel colour of outer-1
    if (gAdjustObjectShadowColor) {
        load_outer_color(pitchNo);
        gShadowMaker.adjustColor();
        gAdjustedAdboardsShadowColor = gShadowMaker.shadowColor;
    }

    // update lvwSpriteSheetSetup
    const int idx0 = gMainControls.lvwPitchLayerSetup;

    if (gCurrentPitchLayerSetup.subFolder == "goal-net") {
        for (int i = 0; i < MAX_PITCH; ++i) gPitchLayerSetup[i][idx0].selectedFile = itm;
    } else {
        gPitchLayerSetup[pitchNo][idx0].selectedFile = itm;
    }
    gCurrentPitchLayerSetup = gPitchLayerSetup[pitchNo][idx0];

    host().update_pitch_layer_item(idx0);
    host().pitch_layer_exit();
    host().pitch_layer_virtual_exit();

    // adboard setup
    if (pos("adboards-", gCurrentPitchLayerSetup.subFolder) > 0) {
        gAdboardEncoder.setup(gCurrentPitchLayerSetup);
        gAdboardEncoder.load();
        gAdboardEncoder.setToUI();
        gAdboardEncoder.draw();
    }

    // shadow color: benches and others setup
    if (gShadowMaker.layerCheck(gCurrentPitchLayerSetup)) {
        gShadowMaker.setup(gCurrentPitchLayerSetup);
        gShadowMaker.load();
        gShadowMaker.setToUI();
    }

    // preview layer
    render_layer_preview(pitchNo, idx0, itm);

    // preview pitch
    render_pitch_preview(pitchNo);

    gPaletteChanger.setPalette(gPitchEncoder.bmpRender, gPitchOpsControls.cmbPreviewPitchType);
    gPitchViews.imgPitchPreview = gPitchEncoder.bmpRender;

    // for Amiga mode
    if (gGlobalOptions.editMode == 1)
        gAmigaPaletteConverter.convertOld2(gPitchViews.imgPitchPreviewAmiga);

    if (gBmpCreation) {
        gPitchEncoder.bmpRender.save(gCurDir + "\\output\\pitch" +
                                     int_to_str(gMainControls.cmbPitchNo + 1) + ".bmp");
    }

    // Draw Grid and Pattern Numbers
    drawGrid();

    host().repaint_pitch_preview();
    return true;
}

bool pitchLayerClick()
{
    if (!current_layer_valid()) return false;

    const PitchLayerSetup pls =
            gPitchLayerSetup[gMainControls.cmbPitchNo][gMainControls.lvwPitchLayerSetup];
    gCurrentPitchLayerSetup = pls;

    const std::vector<std::string> list = getPitchLayerFileList(pls);
    if (list.empty()) return filePLListClick({});
    return filePLListClick(list[searchItemIndexInList(list, pls.selectedFile)]);
}

void drawGrid()
{
    if (!gDrawGrid) return;
    Bitmap &bmp = gPitchEncoder.bmpRender;
    if (bmp.empty()) return;

    const HDC dc = bmp.dc();
    const int saved = SaveDC(dc);

    HPEN pen = CreatePen(PS_SOLID, 1, RGB(0, 0, 0));  // clBlack
    SelectObject(dc, pen);
    for (int i = 0; i <= 42; ++i) {
        MoveToEx(dc, i * 16, 0, nullptr);
        LineTo(dc, i * 16, 55 * 16);
    }
    for (int i = 0; i <= 55; ++i) {
        MoveToEx(dc, 0, i * 16, nullptr);
        LineTo(dc, 42 * 16, i * 16);
    }

    const bool pc = gGlobalOptions.editMode == 0;
    auto tile = [pc](int j, int i) {
        return pc ? gPitchDatBlkEncoder.tileNumber(j, i)
                  : gSpriteEncoderAmiga.pitch_matrix_byte[j][i];
    };

    // NOTE(port): the original also visited a 56th row, which is below the
    // bitmap and outside the table; the memory it read there made the sum
    // non-zero whenever the pitch had been encoded.
    bool encoded = (pc ? gPitchDatBlkEncoder.tileCount()
                       : gSpriteEncoderAmiga.pitch_sprite_cnt) > 0;
    for (int j = 0; j < 55 && !encoded; ++j)
        for (int i = 0; i < 42; ++i)
            if (tile(j, i) != 0) encoded = true;

    if (encoded) {
        auto make_font = [](int height) {
            return CreateFontW(height, 0, 0, 0, FW_NORMAL, FALSE, FALSE, FALSE, DEFAULT_CHARSET,
                               OUT_DEFAULT_PRECIS, CLIP_DEFAULT_PRECIS, DEFAULT_QUALITY,
                               DEFAULT_PITCH | FF_DONTCARE, L"Segoe UI");
        };
        HFONT large = make_font(12);
        HFONT small_font = make_font(10);
        SetBkMode(dc, TRANSPARENT);  // Brush.Style := bsClear
        SetTextColor(dc, RGB(200, 200, 200));
        for (int j = 0; j < 55; ++j) {
            for (int i = 0; i < 42; ++i) {
                const int pi = tile(j, i);
                SelectObject(dc, pi < 100 ? large : small_font);
                const std::wstring text = widen(int_to_str(pi));
                TextOutW(dc, i * 16 + 2, j * 16, text.c_str(), static_cast<int>(text.size()));
            }
        }
        RestoreDC(dc, saved);
        DeleteObject(large);
        DeleteObject(small_font);
    } else {
        RestoreDC(dc, saved);
    }
    DeleteObject(pen);

    (pc ? gPitchViews.imgPitchPreview : gPitchViews.imgPitchPreviewAmiga) = bmp;
    host().repaint_pitch_preview();
}

// --- Preview files -----------------------------------------------------------

void makePitchBmpFiles()
{
    if (!gProgramStarted) return;

    BusyCursor busy;
    gBmpCreation = true;

    gProgessStatus.init();
    for (int i = 0; i <= 4; ++i) {
        gProgessStatus.setPosition("Creating preview images of each pitches...", i + 1, 5);
        select_pitch(i);
        pitchLayerClick();
    }
    gBmpCreation = false;
    gProgessStatus.close();

    select_pitch(0);
    host().pitch_layer_click();
}

void makePitchBmpFilesMute(bool adjustObjectShadowColorFlag, int testPitch)
{
    if (!gProgramStarted) return;

    BusyCursor busy;
    gProject.getFromUI();
    gAdjustObjectShadowColor = adjustObjectShadowColorFlag;
    gProgessStatus.init();

    for (int i = 0; i <= 5; ++i) {
        const int idx = testPitch == -1 ? i : testPitch;
        if (idx < 0 || idx >= MAX_PITCH) continue;

        gProgessStatus.setPosition("Creating preview images of each pitches...", i + 1, 5);

        // get adjust color
        if (gAdjustObjectShadowColor) {
            load_outer_color(idx);
            // gShadowMaker.adjustColor is not called here (commented out)
            gAdjustedAdboardsShadowColor = gShadowMaker.shadowColor;
        }

        // create preview pitch .bmp
        gPitchEncoder.reset();
        gPitchEncoder.clear();
        for (int j = 0; j < std::min(gPitchLayerSetupCnt, MAX_PITCH_LAYER); ++j) {
            const PitchLayerSetup pls = gPitchLayerSetup[idx][j];

            if (pls.subFolder == "shadow")
                gShadowEncoder.drawQuick(gPitchEncoder.bmpRender, pls);
            else
                gPitchEncoder.renderMute(idx, j, pls);
        }

        gPitchEncoder.bmpRender.save(gCurDir + "\\output\\pitch" + int_to_str(i + 1) + ".bmp");
    }

    gAdjustObjectShadowColor = false;
    gProgessStatus.close();
}

// --- Project -----------------------------------------------------------------

bool projectModified()
{
    if (gProject.enableRevolvingAdboards != cProject.enableRevolvingAdboards ||
        gProject.enableCornerFlags != cProject.enableCornerFlags ||
        gProject.improvedPitchPalette != cProject.improvedPitchPalette ||
        gProject.recreateSpriteFiles != cProject.recreateSpriteFiles ||
        gProject.runSWOS != cProject.runSWOS)
        return true;

    // NOTE(port): a name only one of the two has counts as a difference.
    auto differ = [](const std::vector<std::string> &a, const std::vector<std::string> &b,
                     int cnt) {
        for (int i = 0; i < cnt && i < static_cast<int>(a.size()); ++i)
            if (i >= static_cast<int>(b.size()) || a[i] != b[i]) return true;
        return false;
    };
    if (differ(gProject.spriteSheetFiles, cProject.spriteSheetFiles,
               gProject.spriteSheetFilesCnt) ||
        differ(gProject.spriteSheetFilesAmiga, cProject.spriteSheetFilesAmiga,
               gProject.spriteSheetFilesCntAmiga))
        return true;

    for (int j = 0; j < MAX_PITCH; ++j)
        for (int i = 0; i < gProject.pitchLayerFilesCnt; ++i)
            if (gProject.pitchLayerFiles[j][i] != cProject.pitchLayerFiles[j][i]) return true;

    return false;
}

// --- Create and publish --------------------------------------------------------

bool createAllAndPublishAmiga()
{
    if (!host().confirm("Are you sure to create all and publish them?")) return false;

    BusyCursor busy;

    // Create sprite .dat files
    convertAllSpriteSheetsAmiga();

    // Create pitch .dat & .blk files
    gProgessStatus.init();
    for (int i = 0; i <= 5; ++i) {
        select_pitch(i);
        gProgessStatus.setPosition(pitch_progress_label(i), i, 5);

        gDrawGrid = false;
        pitchLayerClick();
        gSpriteEncoderAmiga.makeMap(gPitchEncoder.bmpRender, gMainControls.cmbPitchNo, false);
    }
    gProgessStatus.close();

    // reset ui
    select_pitch(0);
    host().pitch_layer_click();

    // Create output dir
    const std::string project = gCurDir + "\\project\\" + gProject.projectName;
    create_dir(project);
    create_dir(project + "\\amiga-swos");
    create_dir(project + "\\amiga-swos\\grafs");
    set_current_dir(gCurDir);

    // publish files
    static constexpr const char *files[] = {
            "CHARSET.RAW",  "CJCBENCH.RAW", "CJCBITS.RAW",  "CJCGRAFS.RAW", "CJCTEAM1.RAW",
            "CJCTEAM2.RAW", "CJCTEAM3.RAW", "CJCTEAMG.RAW", "DISK22.RAW",   "LOADER00.RAW",
            "LOADER01.RAW", "LOADER1.RAW",  "LOADER10.RAW", "LOADER2.RAW",  "LOADER3.RAW",
            "LOADER4.RAW",  "LOADER5.RAW",  "LOADER6.RAW",  "LOADER7.RAW",  "LOADER8A.RAW",
            "LOADER8B.RAW", "LOADER9.RAW",  "MENUBG.RAW",   "MENUBG2.RAW",  "MENUS.RAW",
            "MENUS2.RAW",   "OLDDISK1.RAW", "SOCCER_S.RAW", "SWCPICH1.MAP", "SWCPICH2.MAP",
            "SWCPICH3.MAP", "SWCPICH4.MAP", "SWCPICH5.MAP", "SWCPICH6.MAP",
    };
    for (const char *file : files)
        copy_file(gCurDir + "\\output\\amiga-swos\\grafs\\" + file,
                  project + "\\amiga-swos\\grafs\\" + file, false);
    return true;
}

bool createAllAndPublish(const std::string &mode)
{
    // The original showed a Yes/No box here.
    if (!host().confirm("Are you sure to create and transfer to DLC?")) return false;

    if (mode == "game-launcher" && getSWOSDir().empty()) {
        host().show_message("SWOS 2020 not found.");
        return false;
    }

    BusyCursor busy;

    // Create sprite .dat files
    convertAllSpriteSheets();

    if (gPitchOpsControls.cmbPreviewPitchType != 0) {
        gPitchOpsControls.cmbPreviewPitchType = 0;
        host().main_controls_changed();
        host().pitch_layer_click();
        host().repaint_pitch_preview();
    }

    // Create pitch .dat & .blk files
    gProgessStatus.init();
    for (int i = 0; i <= 5; ++i) {
        select_pitch(i);
        gProgessStatus.setPosition(pitch_progress_label(i), i, 5);

        gDrawGrid = false;
        pitchLayerClick();
        gPitchDatBlkEncoder.make(gPitchEncoder.bmpRender, i, false);

        host().process_messages();
    }
    gProgessStatus.close();

    // reset ui
    select_pitch(0);
    host().pitch_layer_click();

    // Create output dir
    const std::string project = gCurDir + "\\project\\" + gProject.projectName;
    create_dir(project);
    create_dir(project + "\\swos-2020");
    set_current_dir(gCurDir);

    // publish files
    static constexpr const char *files[] = {
            "sprite.dat", "bench.dat",  "charset.dat", "goal1.dat",  "score.dat",
            "team1.dat",  "team2.dat",  "team3.dat",   "pitch1.dat", "pitch1.blk",
            "pitch2.dat", "pitch2.blk", "pitch3.dat",  "pitch3.blk", "pitch4.dat",
            "pitch4.blk", "pitch5.dat", "pitch5.blk",  "pitch6.dat", "pitch6.blk",
    };

    // copy output files to DLC folder
    const std::string parent = expand_parent_dir();
    for (const char *file : files) {
        const std::string src = gCurDir + "\\output\\swos-2020\\" + file;
        copy_file(src, project + "\\swos-2020\\" + file, false);
        copy_file(src, parent + "\\" + file, false);
    }

    // copy output .bmp to DLC\preview folder
    const std::string preview = parent + "\\preview";
    create_dir(preview);
    makePitchBmpFilesMute(false, -1);
    for (int i = 0; i <= 5; ++i) {
        const std::string name = "pitch" + int_to_str(i + 1) + ".bmp";
        copy_file(gCurDir + "\\output\\" + name, preview + "\\" + name, false);
    }
    return true;
}

void openOutputFolder()
{
    open_output_dir(gCurDir + "\\project\\" + gProject.projectName + "\\swos-2020");
}

void openOutputFolderAmiga()
{
    open_output_dir(gCurDir + "\\project\\" + gProject.projectName + "\\amiga-swos\\grafs");
}

void mnuCreateAndPublishClick()
{
    gGlobalOptions.getFromUI();

    if (gGlobalOptions.editMode == 0) {
        createAllAndPublish("project");
        if (gGlobalOptions.openFolderAfter == 1) openOutputFolder();
    } else {
        createAllAndPublishAmiga();
        if (gGlobalOptions.openFolderAfter == 1) openOutputFolderAmiga();
    }
}

void mnuCreateAndPublishToGamelauncherClick()
{
    gGlobalOptions.getFromUI();

    if (gGlobalOptions.editMode != 0) return;
    createAllAndPublish("game-launcher");

    if (host().confirm("Are you sure to run SWOS 2020 Game Launcher?\r\n"
                       "Please set to Custom Pitches in Advanced tab of launcher.")) {
        const std::string swos2020dir = getSWOSDir();
        set_current_dir(swos2020dir);
        shell_open("\"" + swos2020dir + "\\gameLauncher.exe" + "\"");
        set_current_dir(gCurDir);
    }
}

} // namespace gc
