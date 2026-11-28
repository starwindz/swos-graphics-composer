// dialogs_pitches.cpp -- random_pitch_generator (with its generation logic),
// preview_random_pitches and browse_pitches.
#include "dialogs_internal.h"

#include "adboard.h"
#include "bitmap.h"
#include "controller.h"
#include "globals.h"
#include "pitch_ops.h"
#include "project.h"
#include "rtl.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <iterator>
#include <memory>
#include <random>
#include <string>
#include <utility>
#include <vector>

namespace gc::ui {

namespace dlg {
namespace {

Modal s_random;
Modal s_preview;
Modal s_browse;

bool gRPGFlag = false;  // the preview's "Return to settings"
int gSrcPitchNo = -1;   // browse_pitches: the pitch copied last

// Delphi RandomRange(from, to): from .. to-1.
int randomRange(int from, int to)
{
    static std::mt19937 engine{std::random_device{}()};
    if (to - from <= 1) return from;
    return std::uniform_int_distribution<int>(from, to - 1)(engine);
}

// --- TfrmRandomPitchGenerator ------------------------------------------------

enum CheckListId {
    ckbPattern, ckbOuter, ckbOuter2, ckbAdboards, ckbBenches, ckbCoachingLines,
    ckbBenchStaffs, ckbGoalNet, ckbCrowd, ckbStaffsTop, ckbStaffsBottom, ckbShadow,
    ckbCount
};

// One TCheckListBox: the model holds its items and check marks.
struct CheckList {
    std::shared_ptr<slint::VectorModel<DlgCheckItem>> model;

    int count() const { return static_cast<int>(model->row_count()); }
    std::string item(int i) const { return str(model->row_data(i)->text); }
    bool checked(int i) const { return i >= 0 && i < count() && model->row_data(i)->checked; }
    void setChecked(int i, bool value)
    {
        if (i < 0 || i >= count()) return;
        DlgCheckItem row = *model->row_data(i);
        row.checked = value;
        model->set_row_data(i, row);
    }
};

CheckList s_lists[ckbCount];

void setAllCheckListBox(int ckb)
{
    for (int i = 0; i < s_lists[ckb].count(); ++i) s_lists[ckb].setChecked(i, true);
}

void setDefaultListBox(int ckb)
{
    for (int i = 0; i < s_lists[ckb].count(); ++i) s_lists[ckb].setChecked(i, false);
    s_lists[ckb].setChecked(0, true);
}

void setAtLeastDefaultListBox(int ckb)
{
    for (int i = 0; i < s_lists[ckb].count(); ++i)
        if (s_lists[ckb].checked(i)) return;
    s_lists[ckb].setChecked(0, true);
}

void setAllDefault()
{
    const auto &g = global<DlgRandom>();
    setDefaultListBox(ckbPattern);
    setDefaultListBox(ckbOuter);
    g.set_track_prob(0);
    setDefaultListBox(ckbAdboards);
    setDefaultListBox(ckbBenches);
    setDefaultListBox(ckbCoachingLines);
    setDefaultListBox(ckbBenchStaffs);
    setDefaultListBox(ckbGoalNet);
    g.set_side_prob(0);
    setDefaultListBox(ckbStaffsTop);
    setDefaultListBox(ckbStaffsBottom);
    g.set_shadow_prob(0);
}

void setAllAtLeastDefault()
{
    for (int ckb : {ckbPattern, ckbOuter, ckbAdboards, ckbBenches, ckbCoachingLines,
                    ckbBenchStaffs, ckbGoalNet, ckbStaffsTop, ckbStaffsBottom})
        setAtLeastDefaultListBox(ckb);
}

void setAllRandom()
{
    const auto &g = global<DlgRandom>();
    setAllCheckListBox(ckbPattern);
    setAllCheckListBox(ckbOuter);
    g.set_track_prob(2);
    setAllCheckListBox(ckbAdboards);
    setAllCheckListBox(ckbBenches);
    setAllCheckListBox(ckbCoachingLines);
    setAllCheckListBox(ckbBenchStaffs);
    setAllCheckListBox(ckbGoalNet);
    g.set_side_prob(2);
    setAllCheckListBox(ckbStaffsTop);
    setAllCheckListBox(ckbStaffsBottom);
    g.set_shadow_prob(2);
}

// The part of gLayerFiles that is in use.
int layerCount()
{
    return std::min({gPitchLayerSetupCnt, MAX_PITCH_LAYER,
                     static_cast<int>(std::size(gLayerFiles))});
}

void addLayerFiles(int idx, int ckb)
{
    const PitchLayerSetup &pls = gPitchLayerSetup[0][idx];
    const std::string dir = gCurDir + "\\engine\\component\\" + pls.folder + "\\" + pls.subFolder;
    for (int i = 0; i < s_lists[ckb].count(); ++i) {
        if (!s_lists[ckb].checked(i)) continue;
        for (const std::string &f :
             list_files(dir, pls.subFolder + "-" + s_lists[ckb].item(i) + "*.bmp"))
            gLayerFiles[idx].push_back(f);
    }
}

void getLayerFiles()
{
    static constexpr std::pair<const char *, int> kLists[] = {
        {"pattern-1", ckbPattern},          {"outer-1", ckbOuter},
        {"outer-2", ckbOuter2},             {"benches", ckbBenches},
        {"coaching-lines", ckbCoachingLines}, {"bench-staffs", ckbBenchStaffs},
        {"goal-net", ckbGoalNet},           {"crowd", ckbCrowd},
        {"staffs-top", ckbStaffsTop},       {"staffs-bottom", ckbStaffsBottom},
        {"shadow", ckbShadow}};

    for (int i = 0; i < layerCount(); ++i) {
        if (gPitchLayerSetup[0][i].randomOption != "enabled") continue;
        gLayerFiles[i].clear();
        for (const auto &[subFolder, ckb] : kLists)
            if (gPitchLayerSetup[0][i].subFolder == subFolder) addLayerFiles(i, ckb);
    }
}

// "subFolder-NAME.bmp" -> "NAME"
std::string layerName(int idx, const std::string &file)
{
    const int ln = static_cast<int>(gPitchLayerSetup[0][idx].subFolder.size()) + 1;
    return copy_str(file, ln + 1, static_cast<int>(file.size()) - ln - 4);
}

std::string getRandomLayer(int idx)
{
    if (idx < 0 || idx >= static_cast<int>(std::size(gLayerFiles)) || gLayerFiles[idx].empty())
        throw Error("List index out of bounds (0)");
    const int rnum = randomRange(0, static_cast<int>(gLayerFiles[idx].size()));
    return layerName(idx, gLayerFiles[idx][static_cast<size_t>(rnum)]);
}

// "while true do begin dm := getRandomLayer(i); if <accept> then break; end"
template <class Accept> std::string getRandomLayerWhere(int idx, Accept accept)
{
    // NOTE(port): the original looped forever when no file could be accepted.
    if (!gLayerFiles[idx].empty() &&
        std::none_of(gLayerFiles[idx].begin(), gLayerFiles[idx].end(),
                     [&](const std::string &f) { return accept(layerName(idx, f)); }))
        throw Error("None of the selected \"" + gPitchLayerSetup[0][idx].subFolder +
                    "\" files can be used here. Please select more items.");
    for (;;) {
        std::string dm = getRandomLayer(idx);
        if (accept(dm)) return dm;
    }
}

bool contains(const std::string &s, const char *sub) { return pos(sub, s) > 0; }

void setRandomAdboardsSub(int pIdx, int lIdx, bool randOpt)
{
    PitchLayerSetup pls = gPitchLayerSetup[pIdx][lIdx];

    if (randOpt) {
        pls.selectedFile = gProject.projectName + "-pitch" + int_to_str(pIdx + 1) + "-auto";
        gPitchLayerSetup[pIdx][lIdx].selectedFile = pls.selectedFile;

        // NOTE(port): this path ("field\" twice) does not exist, so the copy
        // always failed in the original too; draw() below writes the file.
        const std::string stem = gCurDir + "\\engine\\component\\field\\" + pls.folder + "\\" +
                                 pls.subFolder + "\\" + pls.subFolder + "-";
        copy_file(stem + "default.bmp", stem + pls.selectedFile + ".bmp", false);

        gAdboardEncoder.setup(pls);
        gAdboardEncoder.load();
        gAdboardEncoder.makeRandom();
        gAdboardEncoder.draw();
        gAdboardEncoder.save();
    } else {
        gPitchLayerSetup[pIdx][lIdx].selectedFile = "blank";
    }
}

void setRandomAdboards(int pIdx)
{
    int r = 0;
    do {
        r = randomRange(0, 5);
    } while (!s_lists[ckbAdboards].checked(r));  // at least "default" is checked

    // layers 6..13: normal, top, left top, right top, left bottom, right
    // bottom, bottom, bottom 2
    static constexpr bool kLayouts[5][8] = {
        {true, false, false, false, false, false, false, false},  // default
        {true, false, false, false, false, false, false, true},   // top-bottom-1
        {true, true, false, false, false, false, true, true},     // top-bottom-2
        {true, false, true, true, true, true, false, true},       // 4-way-1
        {true, true, true, true, true, true, true, true},         // 4-way-2
    };
    for (int i = 0; i < 8; ++i) setRandomAdboardsSub(pIdx, 6 + i, kLayouts[r][i]);
}

void makePitch()
{
    const auto &g = global<DlgRandom>();
    const auto sel = [](int j, int i) -> std::string & {
        return gPitchLayerSetup[j][i].selectedFile;
    };

    // the training pitch
    sel(5, 0) = gPitchNoSelection[5] ? getRandomLayer(0) : std::string("training");
    for (int i = 1; i <= 23; ++i) sel(5, i) = "blank";
    sel(5, 3) = "default";
    sel(5, 14) = "default";
    sel(5, 17) = "default";
    sel(5, 18) = "no-animation";

    const auto plain = [](const std::string &s) { return !contains(s, "["); };

    for (int j = 0; j <= 4; ++j) {
        if (!gPitchNoSelection[j]) continue;

        for (int i = 0; i < layerCount(); ++i) {
            const std::string sub = gPitchLayerSetup[0][i].subFolder;

            if (sub == "pattern-1") {
                sel(j, i) = getRandomLayer(i);
            } else if (sub == "pattern-2" || sub == "pattern-3" || sub == "pitch-lines" ||
                       sub == "roof" || sub == "additional") {
                sel(j, i) = "default";
            } else if (sub == "outer-1" || sub == "bench-staffs") {
                sel(j, i) = getRandomLayerWhere(i, plain);
            } else if (sub == "outer-2") {
                const std::string tmp = sel(j, 4);
                std::string dm = "default";
                if (contains(tmp, "rounded-") || contains(tmp, "blunge-") ||
                    contains(tmp, "oval-")) {
                    const int p = g.get_track_prob() * 10;
                    if (randomRange(0, 100) <= p)
                        dm = getRandomLayerWhere(i, [&](const std::string &s) {
                            return contains(s, "track-") && plain(s);
                        });
                }
                sel(j, i) = dm;
            } else if (sub == "adboards-normal") {
                setRandomAdboards(j);
            } else if (sub == "benches") {
                if (g.get_exclude_long_bench())
                    sel(j, i) = getRandomLayerWhere(i, [&](const std::string &s) {
                        return !contains(s, "long") && plain(s);
                    });
                else
                    sel(j, i) = getRandomLayerWhere(i, plain);
            } else if (sub == "coaching-lines") {
                sel(j, i) = getRandomLayer(i);
            } else if (sub == "goal-net") {
                const std::string gn = getRandomLayerWhere(i, plain);
                for (int k = 0; k <= 5; ++k) sel(k, i) = gn;  // the same on every pitch
            } else if (sub == "crowd") {
                const int p = contains(sel(j, 4), "track") || contains(sel(j, 5), "track")
                                  ? 0
                                  : g.get_side_prob() * 10;
                const bool side = randomRange(0, 100) <= p;
                sel(j, i) = getRandomLayerWhere(i, [&](const std::string &s) {
                    return contains(s, "side") == side && plain(s);
                });
            } else if (sub == "staffs-top" || sub == "staffs-bottom") {
                sel(j, i) = !contains(sel(j, 18), "big") ? getRandomLayerWhere(i, plain)
                                                         : std::string("blank");
            } else if (sub == "shadow") {
                const int p = g.get_shadow_prob() * 10;
                if (randomRange(0, 100) <= p)  // shadow on
                    sel(j, i) = getRandomLayerWhere(i, [](const std::string &s) {
                        return !contains(s, "default");
                    });
                else
                    sel(j, i) = "blank";
            }
        }

        if (contains(sel(j, 18), "side"))  // side crowd: no adboards beside the pitch
            for (int i = 8; i <= 11; ++i) sel(j, i) = "blank";
    }
}

void makeRandomPitch()
{
    setAllAtLeastDefault();
    getLayerFiles();
    makePitch();
}

// --- Pictures of the six pitches ---------------------------------------------

// output\pitch1..6.bmp, reduced to the pixels they cover on screen (as the
// TImage32 controls showed them, with linear resampling).
std::shared_ptr<slint::VectorModel<slint::Image>> loadPitchPictures()
{
    const float scale = std::max(0.5f, app().ui().window().scale_factor());
    const int w = static_cast<int>(std::lround(217 * scale));
    const int h = static_cast<int>(std::lround(284 * scale));

    auto model = std::make_shared<slint::VectorModel<slint::Image>>();
    for (int i = 1; i <= 6; ++i) {
        Bitmap src;
        src.load(gCurDir + "\\output\\pitch" + int_to_str(i) + ".bmp");
        Bitmap dst(w, h, 24);
        SetStretchBltMode(dst.dc(), HALFTONE);
        SetBrushOrgEx(dst.dc(), 0, 0, nullptr);
        dst.stretch_blt(0, 0, w, h, src, 0, 0, src.width(), src.height());
        GdiFlush();
        model->push_back(to_image(dst));
    }
    return model;
}

// A click on a picture: shows that pitch on the main form. (gNote.save of the
// original is part of cmbPitchNoClick.)
void selectPitch(int n)
{
    gMainControls.cmbPitchNo = n;
    host().main_controls_changed();
    cmbPitchNoClick();
}

// --- frmPreviewRandomPitches -------------------------------------------------

void previewShowBmpFiles() { global<DlgPreview>().set_pictures(loadPitchPictures()); }

void setPitchCheckBoxes(bool value)
{
    const auto &g = global<DlgPreview>();
    g.set_pitch1(value);
    g.set_pitch2(value);
    g.set_pitch3(value);
    g.set_pitch4(value);
    g.set_pitch5(value);
    g.set_pitch6(value);
}

void previewGenerate()
{
    const auto &g = global<DlgPreview>();
    const bool selection[6] = {g.get_pitch1(), g.get_pitch2(), g.get_pitch3(),
                               g.get_pitch4(), g.get_pitch5(), g.get_pitch6()};
    std::copy(std::begin(selection), std::end(selection), std::begin(gPitchNoSelection));
    if (std::none_of(std::begin(selection), std::end(selection), [](bool b) { return b; }))
        return;

    app().set_busy_cursor(true);
    showPitchesTab();
    makeRandomPitch();
    makePitchBmpFilesMute(true, -1);
    previewShowBmpFiles();
    app().set_busy_cursor(false);
}

void showPreviewRandomPitches()
{
    if (s_preview.open()) return;
    global<DlgPreview>().set_pictures(
        std::make_shared<slint::VectorModel<slint::Image>>());
    activate(previewShowBmpFiles);
    s_preview.run(global<DlgPreview>());
}

// --- frmRandomPitchGenerator buttons -----------------------------------------

void btnGenerateClick()
{
    app().set_busy_cursor(true);
    showPitchesTab();
    makePitchBmpFilesMute(true, -1);
    app().set_busy_cursor(false);

    showPreviewRandomPitches();

    if (!gRPGFlag) s_random.close();
}

// --- frmBrowsePitches --------------------------------------------------------

void browseShowBmpFiles() { global<DlgBrowse>().set_pictures(loadPitchPictures()); }

void browseRepaint()
{
    makePitchBmpFilesMute(true, -1);
    browseShowBmpFiles();
}

bool validPitch(int n) { return n >= 0 && n < MAX_PITCH; }

void copyPitch(int from, int to)
{
    for (int i = 0; i < MAX_PITCH_LAYER; ++i) gPitchLayerSetup[to][i] = gPitchLayerSetup[from][i];
}

void initCheckLists()
{
    const std::array<std::vector<const char *>, ckbCount> items = {{
        {"default", "hd", "new-grass", "new-style", "solid", "dark", "full-scale", "thin",
         "x-style", "misc"},
        {"default", "modified-border", "blunge", "rounded", "oval", "track", "track+border",
         "narrow-track", "texture"},
        {"default", "track"},
        {"default", "top-bottom-1", "top-bottom-2", "4-ways-1", "4-ways-2"},
        {"default", "96-97", "gray", "stripe", "red", "silver-red", "silver-white", "3d",
         "commercial", "etc"},
        {"default", "dotted", "straight", "curved"},
        {"default", "medic", "new"},
        {"default", "new", "colored"},
        {"default", "side"},
        {"default", "new"},
        {"default", "new"},
        {"default", "standard", "2017", "2020", "new"},
    }};
    for (int i = 0; i < ckbCount; ++i) {
        s_lists[i].model = std::make_shared<slint::VectorModel<DlgCheckItem>>();
        for (const char *name : items[static_cast<size_t>(i)]) {
            DlgCheckItem row;
            row.text = name;
            row.checked = false;
            s_lists[i].model->push_back(row);
        }
    }
    const auto &g = global<DlgRandom>();
    g.set_pattern(s_lists[ckbPattern].model);
    g.set_outer(s_lists[ckbOuter].model);
    g.set_outer2(s_lists[ckbOuter2].model);
    g.set_adboards(s_lists[ckbAdboards].model);
    g.set_benches(s_lists[ckbBenches].model);
    g.set_coaching_lines(s_lists[ckbCoachingLines].model);
    g.set_bench_staffs(s_lists[ckbBenchStaffs].model);
    g.set_goal_net(s_lists[ckbGoalNet].model);
    g.set_crowd(s_lists[ckbCrowd].model);
    g.set_staffs_top(s_lists[ckbStaffsTop].model);
    g.set_staffs_bottom(s_lists[ckbStaffsBottom].model);
    g.set_shadow(s_lists[ckbShadow].model);
}

} // namespace

void initPitchDialogs()
{
    // TfrmRandomPitchGenerator.FormCreate
    initCheckLists();
    setAllRandom();
    setAllCheckListBox(ckbOuter2);
    setAllCheckListBox(ckbCrowd);
    setAllCheckListBox(ckbShadow);

    const auto &rnd = global<DlgRandom>();
    rnd.on_toggled([](int list, int row) {
        s_random.post([list, row] {
            if (list >= 0 && list < ckbCount)
                s_lists[list].setChecked(row, !s_lists[list].checked(row));
        });
    });
    rnd.on_set_all([](int list) {
        s_random.post([list] {
            if (list >= 0 && list < ckbCount) setAllCheckListBox(list);
        });
    });
    rnd.on_set_default([](int list) {
        s_random.post([list] {
            if (list >= 0 && list < ckbCount) setDefaultListBox(list);
        });
    });
    rnd.on_all_random([] { s_random.post(setAllRandom); });
    rnd.on_all_default([] { s_random.post(setAllDefault); });
    rnd.on_generate([] { s_random.post(btnGenerateClick); });
    rnd.on_close([] { s_random.post([] { s_random.close(); }); });

    const auto &pre = global<DlgPreview>();
    pre.on_generate([] { s_preview.post(previewGenerate); });
    pre.on_select_all([] { s_preview.post([] { setPitchCheckBoxes(true); }); });
    pre.on_unselect_all([] { s_preview.post([] { setPitchCheckBoxes(false); }); });
    pre.on_picked([](int n) {
        s_preview.post([n] {
            selectPitch(n);
            gRPGFlag = false;
            s_preview.close();
        });
    });
    pre.on_return_to_settings([] {
        s_preview.post([] {
            gRPGFlag = true;
            s_preview.close();
        });
    });
    pre.on_close_button([] {
        s_preview.post([] {
            gRPGFlag = false;
            s_preview.close();
        });
    });
    pre.on_close([] { s_preview.post([] { s_preview.close(); }); });

    const auto &br = global<DlgBrowse>();
    br.on_picked([](int n) {
        s_browse.post([n] {
            selectPitch(n);
            gRPGFlag = false;
            s_browse.close();
        });
    });
    br.on_copy([](int target) {
        s_browse.post([target] {
            gSrcPitchNo = target;
            global<DlgBrowse>().set_source_pitch(gSrcPitchNo);
        });
    });
    br.on_swap([](int target) {
        s_browse.post([target] {
            if (!validPitch(gSrcPitchNo) || !validPitch(target)) return;
            for (int i = 0; i < MAX_PITCH_LAYER; ++i)
                std::swap(gPitchLayerSetup[gSrcPitchNo][i], gPitchLayerSetup[target][i]);
            browseRepaint();
        });
    });
    br.on_paste([](int target) {
        s_browse.post([target] {
            if (!validPitch(gSrcPitchNo) || !validPitch(target)) return;
            copyPitch(gSrcPitchNo, target);
            browseRepaint();
        });
    });
    br.on_paste_all([] {
        s_browse.post([] {
            if (!validPitch(gSrcPitchNo)) return;
            for (int j = 0; j <= MAX_PITCH - 2; ++j) copyPitch(gSrcPitchNo, j);
            browseRepaint();
        });
    });
    br.on_close_button([] {
        s_browse.post([] {
            gRPGFlag = false;
            s_browse.close();
        });
    });
    br.on_close([] { s_browse.post([] { s_browse.close(); }); });
}

} // namespace dlg

// The Generate item (F9) of the generator's and the preview's menus.
void dialogShortcutF9()
{
    using namespace dlg;
    if (s_preview.open())
        s_preview.post(previewGenerate);
    else
        s_random.post(btnGenerateClick);
}

void showRandomPitchGenerator()
{
    using namespace dlg;
    if (s_random.open()) return;
    s_random.run(global<DlgRandom>());
}

void showBrowsePitches()
{
    using namespace dlg;
    if (s_browse.open()) return;
    const auto &g = global<DlgBrowse>();
    gSrcPitchNo = -1;
    g.set_source_pitch(-1);
    g.set_hot(-1);
    g.set_pictures(std::make_shared<slint::VectorModel<slint::Image>>());
    activate([] {
        makePitchBmpFilesMute(false, -1);
        browseShowBmpFiles();
    });
    s_browse.run(g);
}

} // namespace gc::ui
