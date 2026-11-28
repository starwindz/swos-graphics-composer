// gc-verify -- runs the generators of the C++ version without user input.
//
// The C++ twin of sprite-analysis/verify_u.pas: the same operations in the same
// order, so that src/scripts/verify.ps1 can compare the files byte for byte.
// Keep the two in step.
//
//   gc-verify <throw-away program folder>
#include "adboard.h"
#include "adboard_ops.h"
#include "amiga_palette.h"
#include "crowd.h"
#include "pitch_dat_blk.h"
#include "pitch_encoder.h"
#include "pitch_ops.h"
#include "project.h"
#include "rtl.h"
#include "setup_loader.h"
#include "shadow.h"
#include "sprite_encoder_amiga.h"
#include "sprite_ops.h"

#include <cstdio>
#include <functional>

using namespace gc;

namespace {

std::vector<std::string> g_log;

void note(const std::string &s)
{
    g_log.push_back(s);
    std::printf("%s\n", s.c_str());
    std::fflush(stdout);
    write_lines(gCurDir + "\\verify.log", g_log);
}

// lvwPitchLayerSetupClick, as the application's host does it.
void layer_click()
{
    updateAdboardsLayoutPanel();
    pitchLayerClick();
    backupAdboards();
}

struct VerifyHost : Host {
    void show_message(const std::string &s) override { note("MESSAGE " + s); }
    bool confirm(const std::string &) override { return true; }
    void pitch_layer_click() override { layer_click(); }
    void enable_revolving_adboards_clicked() override { chkEnableRevolvingAdboardsClick(); }
};

void click_layer(int p, int j)
{
    gMainControls.cmbPitchNo = p;
    gMainControls.lvwPitchLayerSetup = j;
    layer_click();
}

void copy_files(const std::string &src, const std::string &mask, const std::string &tar)
{
    create_dir(tar);
    for (const auto &f : list_files(src, mask)) copy_file(src + "\\" + f, tar + "\\" + f, false);
}

// TfrmMain.loadProject without the widgets.
void open_project(const std::string &name)
{
    write_lines(gCurDir + "\\project\\latest.ini", {name});
    gProject.loadLatestProjectName();
    gProject.load();
    cProject.projectName = gProject.projectName;
    cProject.load();
    gProject.putToUI();
    gPaletteChanger.load();

    gMainControls.lvwSpriteSheetSetup = 0;
    gMainControls.lvwSpriteSheetSetupAmiga = 0;
    click_layer(gMainControls.cmbPitchNo, 0);
    gMainControls.lvwPitchLayerSetupVirtual = 0;
    activateRevAdboardsAnimation(gProject.enableRevolvingAdboards == 1);
}

void run_generator()
{
    AdboardGenerator generator;
    generator.loadAdboardText("adboards-text.txt");
    generator.loadAdboardCharSetup("adboards-chars-nx5-font");
    generator.generate("adboards-chars-nx5");
}

void run_adboards()
{
    const std::string base = gCurDir + "\\engine\\component\\field\\";
    for (const auto &dir : list_dirs(base)) {
        if (!same_text(dir.substr(0, 8), "adboards")) continue;
        const auto files = list_files(base + dir, "*.ads");
        for (const auto &file : files) {
            const std::string stem = change_file_ext(file, "");
            if (pos(lower_case(dir) + "-", lower_case(stem)) != 1) continue;
            PitchLayerSetup pls;
            pls.folder = "field";
            pls.subFolder = dir;
            pls.selectedFile = stem.substr(dir.size() + 1);
            try {
                gAdboardEncoder.setup(pls);
                gAdboardEncoder.load();
                gAdboardEncoder.draw();
                gAdboardEncoder.save();
            } catch (const std::exception &e) {
                note("ERROR adboard " + dir + "\\" + file + ": " + e.what());
            }
        }
        note("adboards " + dir + ": " + int_to_str(static_cast<int>(files.size())));
    }
}

void run_crowd()
{
    int layer = -1;
    for (int j = 0; j < gPitchLayerSetupCnt; ++j)
        if (gPitchLayerSetup[0][j].subFolder == "crowd") layer = j;
    if (layer < 0) return;

    click_layer(0, layer);
    CrowdCreatorForm &form = gCrowdCreatorForm;
    form.FormActivate();

    const int sides = static_cast<int>(form.cmbCrowdSideStandType.Items.size());
    const int fences = static_cast<int>(form.cmbCommonFense.Items.size());
    auto make = [&](int side, int fence, const std::string &tag) {
        form.cmbCommonStageNum.setItemIndex(0);
        form.cmbCommonCrowdSprite.setItemIndex(
                side % static_cast<int>(form.cmbCommonCrowdSprite.Items.size()));
        form.cmbCommonFense.setItemIndex(fence);
        form.cmbCrowdTopStairNum.setItemIndex(side % 3);
        form.cmbCrowdTopVIPStage.setItemIndex(side % 3);
        form.cmbCrowdTopLowerPanel.setItemIndex(0);
        form.cmbCrowdTopAdboardsEnabled.setItemIndex(side % 2);
        form.cmbCrowdBottomStairNum.setItemIndex((side + 1) % 3);
        form.cmbCrowdSideStandType.setItemIndex(side);
        form.btnCreateClick();
        const PitchLayerSetup &pls = gCurrentPitchLayerSetup;
        const std::string fn = gCurDir + "\\engine\\component\\" + pls.folder + "\\" +
                               pls.subFolder + "\\" + pls.subFolder + "-" + pls.selectedFile +
                               ".bmp";
        create_dir(gCurDir + "\\verify_out\\crowd");
        copy_file(fn, gCurDir + "\\verify_out\\crowd\\" + tag + ".bmp", false);
    };
    for (int s = 0; s < sides; ++s) make(s, s % fences, "side-" + int_to_str(s));
    for (int s = 0; s < fences; ++s) make(1 % sides, s, "fence-" + int_to_str(s));
    note("crowd: " + int_to_str(sides + fences));
}

void run_publish(const std::string &name)
{
    open_project(name);
    gGlobalOptions.editMode = 0;

    convertAllSpriteSheets();

    for (int i = 0; i <= 5; ++i) {
        gMainControls.cmbPitchNo = i;
        gDrawGrid = false;
        pitchLayerClick();  // as createAllAndPublish does
        gPitchDatBlkEncoder.makePitch(gPitchEncoder.bmpRender, i, false);
        gPitchDatBlkEncoder.makeGoalNet(gPitchEncoder.bmpRender);
        gPitchDatBlkEncoder.enableRevolvingAdboards();
        gPitchDatBlkEncoder.disableCornerFlags();
    }

    gMainControls.cmbPitchNo = 0;
    layer_click();
    makePitchBmpFilesMute(false, -1);

    const std::string tar = gCurDir + "\\verify_out\\publish\\" + name;
    copy_files(gCurDir + "\\output\\swos-2020", "*.dat", tar);
    copy_files(gCurDir + "\\output\\swos-2020", "*.blk", tar);
    copy_files(gCurDir + "\\output", "pitch*.bmp", tar);
    note("publish " + name);
}

void run_publish_amiga(const std::string &name)
{
    open_project(name);
    gGlobalOptions.editMode = 1;

    convertAllSpriteSheetsAmiga();

    for (int i = 0; i <= 5; ++i) {
        gMainControls.cmbPitchNo = i;
        gDrawGrid = false;
        pitchLayerClick();
        gSpriteEncoderAmiga.makeMap(gPitchEncoder.bmpRender, i, false);
    }

    copy_files(gCurDir + "\\output\\amiga-swos\\grafs", "*.*",
               gCurDir + "\\verify_out\\amiga\\" + name);
    note("amiga " + name);
    gGlobalOptions.editMode = 0;
}

void run_shadow()
{
    int n = 0;
    for (int p = 0; p <= 5; ++p) {
        for (int j = 0; j < gPitchLayerSetupCnt; ++j) {
            if (!gShadowMaker.layerCheckForAdjustColor(gPitchLayerSetup[p][j])) continue;
            click_layer(p, j);
            // btnAdjustColorClick
            gAdjustObjectShadowColor = true;
            pitchLayerClick();
            gAdjustObjectShadowColor = false;
            layer_click();
            ++n;
        }
    }
    note("shadow: " + int_to_str(n));
}

void stage(const std::string &name, const std::function<void()> &run)
{
    try {
        run();
    } catch (const std::exception &e) {
        note("ERROR " + name + ": " + e.what());
    }
}

} // namespace

int wmain(int argc, wchar_t **argv)
{
    if (argc != 2) {
        std::printf("usage: gc-verify <throw-away program folder>\n");
        return 2;
    }
    static VerifyHost verify_host;
    set_host(&verify_host);
    gCurDir = narrow(argv[1]);
    set_current_dir(gCurDir);
    try {
        note("start");
        const auto projects = read_lines(gCurDir + "\\verify-projects.txt");
        if (projects.empty()) throw Error("verify-projects.txt is empty");

        // FormCreate and FormActivate
        initSpriteEncoder();
        gPitchEncoder.init();
        gAdboardEncoder.init();
        gGlobalOptions.load();
        gAmigaPaletteConverter.loadPalette();
        loadSpriteSheetSetup();
        loadSpriteSheetSetupAmiga();
        loadPitchLayerSetup();
        gProject.loadLatestProjectName();
        open_project(gProject.projectName);
        gProgramStarted = true;
        gRandomAdboardPool.init();

        open_project(projects[0]);
        stage("generator", [] { run_generator(); note("generator"); });
        stage("adboards", run_adboards);
        stage("crowd", run_crowd);
        for (const auto &p : projects) stage("publish " + p, [&] { run_publish(p); });
        for (const auto &p : projects) stage("amiga " + p, [&] { run_publish_amiga(p); });
        stage("shadow", [&] { open_project(projects[0]); run_shadow(); });
    } catch (const std::exception &e) {
        note(std::string("ERROR setup: ") + e.what());
    }
    note("DONE");
    return 0;
}
