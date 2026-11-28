// pitch_dat_blk.cpp -- TPitchDatBlkEncoder (analysis_u.pas).
#include "pitch_dat_blk.h"

#include "adboard.h"
#include "project.h"
#include "rtl.h"
#include "sprite_ops.h"
#include "sys_paths.h"

#include <cstring>
#include <iterator>

namespace gc {

PitchDatBlkEncoder gPitchDatBlkEncoder;

static_assert(sizeof(Blk) == 256);
static_assert(sizeof(FourBytes) == 4);

namespace {

// Index of the sprite sheet with this file name, or -1.
int find_sprite_sheet(const char *fileName)
{
    for (size_t i = 0; i < gSpriteSheetSetup.size(); ++i)
        if (gSpriteSheetSetup[i].fileName == fileName) return static_cast<int>(i);
    return -1;
}

// "set file": selects another image for a sprite sheet and refreshes the list.
void select_sprite_sheet(int sIdx, const std::string &selectedFile)
{
    gSpriteSheetSetup[sIdx].selectedFile = selectedFile;
    host().sprite_sheet_exit();
}

std::string bench_sheet_prefix(const char *folder, const char *name)
{
    return gCurDir + "\\engine\\sprite-sheet\\" + folder + "\\" + name + "\\" + name + "-";
}

// Unit-level isGoalnetColor.
bool isGoalnetColor(int _r, int _g, int _b)
{
    static constexpr struct { int r, g, b; } col[] = {
            {180, 180, 180},  // gray
            {252, 252, 252},  // white
            {0, 0, 0},        // black
            {152, 152, 152},  // gray 2
            {160, 160, 160},  // gray 3
            {184, 184, 184},  // gray 4
            {192, 192, 192},  // gray 5
            {252, 252, 0},    // yellow
            {0, 0, 252},      // blue
            {0, 0, 88},       // dark blue
            {252, 252, 0},    // deep-yellow
            {184, 184, 0},    // dark deep-yellow
            {252, 252, 0},    // red (sic)
            {100, 100, 32},   // dark red
    };
    for (const auto &c : col)
        if (c.r == _r && c.g == _g && c.b == _b) return true;
    return false;
}

// Copies a rectangle of the rendered pitch into the goal net sprite sheet,
// keeping the net's own colours and making everything else transparent.
void copy_goalnet(const Bitmap &bmp, Bitmap &bmpWork, int srcY, int tarY, int rows)
{
    for (int r = 0; r < rows; ++r) {
        for (int c = 0; c <= 72; ++c) {
            const COLORREF cc = bmp.pixel(300 + c, srcY + r);
            const int _r = GetRValue(cc);
            const int _g = GetGValue(cc);
            const int _b = GetBValue(cc);
            bmpWork.set_pixel(c, tarY + r,
                              isGoalnetColor(_r, _g, _b) ? RGB(_r, _g, _b) : RGB(112, 144, 0));
        }
    }
}

} // namespace

bool PitchDatBlkEncoder::isSameBlk(const Blk &za, const Blk &zb)
{
    return std::memcmp(&za, &zb, sizeof(Blk)) == 0;
}

void PitchDatBlkEncoder::loadPalette()
{
    Bitmap bmp;
    bmp.load(gCurDir + "\\engine\\palettes\\normal.bmp");
    pitchPalette = bmp.palette();
}

void PitchDatBlkEncoder::makePitch(Bitmap &bmp, int pIdx, bool testMode)
{
    // Set filenames
    const std::string dat_fn =
            gCurDir + "\\output\\swos-2020\\" + "PITCH" + int_to_str(pIdx + 1) + ".DAT";
    const std::string blk_fn =
            gCurDir + "\\output\\swos-2020\\" + "PITCH" + int_to_str(pIdx + 1) + ".BLK";

    // Load base palette
    loadPalette();

    // Set pixels_buffer from Loaded .bmp file
    host().repaint_pitch_preview();

    if (testMode) gProgessStatus.init();

    // NOTE(port): one byte per pixel is taken straight from the scan line; a
    // bitmap too narrow for that would be read out of bounds.
    if (bmp.stride() < 672 || bmp.height() < 880)
        throw Error("The pitch bitmap must be at least 672 x 880 pixels");

    for (int j = 0; j <= 879; ++j) {
        if (testMode) {
            gProgessStatus.setPosition("Pitch files are being created...", j, 879);
            host().process_messages();
        }
        std::memcpy(pixels_buffer[j], bmp.scanline(j), 672);
    }

    // Make pitch_dat_blk (bitmap data)
    for (int j = 0; j <= 54; ++j)
        for (int i = 0; i <= 41; ++i)
            for (int aj = 0; aj <= 15; ++aj)
                std::memcpy(pitch_dat_blk.cell_55x42[j][i].cell_16x16[aj],
                            &pixels_buffer[j * 16 + aj][i * 16], 16);

    // Init pitch_dat
    std::memset(pitch_dat, 0, sizeof(pitch_dat));
    std::memset(pitch_dat_integer, 0, sizeof(pitch_dat_integer));
    pitch_blk_num = 0;
    pitch_blk.clear();

    // Make pitch_blk
    for (int j = 0; j <= 54; ++j)
        for (int i = 0; i <= 41; ++i)
            pitch_dat_integer[j][i] = pitchMatrixProcessing(j, i);

    // make pitch_dat
    for (int j = 0; j <= 54; ++j) {
        for (int i = 0; i <= 41; ++i) {
            const int pd = pitch_dat_integer[j][i];
            pitch_dat[j][i].b3 = static_cast<uint8_t>(pd / 256);
            pitch_dat[j][i].b2 = static_cast<uint8_t>(pd % 256);
        }
    }

    // Write pitch.dat
    write_bytes(dat_fn, pitch_dat, sizeof(pitch_dat));

    // Write pitch.blk
    write_bytes(blk_fn, pitch_blk.data(), static_cast<size_t>(pitch_blk_num) * sizeof(Blk));

    // Copy files to Win32 Port folder (Temporary)
    const int st = testMode ? 0 : pIdx;
    const int en = testMode ? 5 : pIdx;

    if (testMode) gProgessStatus.close();

    gMainControls.panMaxTiles = "Max Tiles : " + int_to_str(pitch_blk_num);
    gPitchBlkNum = pitch_blk_num;
    host().main_controls_changed();

    // copy files
    const std::string swos2020Dir = getSWOSDir();
    if (swos2020Dir.empty()) {
        host().show_message("SWOS 2020 not found.");
        return;
    }

    for (int i = st; i <= en; ++i) {
        std::string tar = swos2020Dir + "\\pitch" + int_to_str(i + 1) + ".dat";
        delete_file(tar);
        copy_file(dat_fn, tar, false);

        tar = swos2020Dir + "\\pitch" + int_to_str(i + 1) + ".blk";
        delete_file(tar);
        copy_file(blk_fn, tar, false);
    }
}

void PitchDatBlkEncoder::make(Bitmap &bmp, int pIdx, bool testMode)
{
    makePitch(bmp, pIdx, testMode);
    makeGoalNet(bmp);

    enableRevolvingAdboards();
    disableCornerFlags();

    copySpriteFiles();
}

int PitchDatBlkEncoder::pitchMatrixProcessing(int zj, int zi)
{
    const Blk &a = pitch_dat_blk.cell_55x42[zj][zi];

    for (int i = 0; i < pitch_blk_num; ++i)
        if (isSameBlk(a, pitch_blk[i])) return i;

    // New
    ++pitch_blk_num;
    pitch_blk.push_back(a);
    return pitch_blk_num - 1;
}

void PitchDatBlkEncoder::makeGoalNet(Bitmap &bmp)
{
    // Search 'goal-net' (the sprite sheet).
    // NOTE(port): the original also looked up the goal net pitch layer to set a
    // flag it no longer used. A missing sheet left the index undefined.
    const int sIdx = find_sprite_sheet("goal-net");
    if (sIdx < 0) return;

    const std::string name = "goal-net-" + gProject.projectName + "-auto" + ".bmp";

    // set file
    select_sprite_sheet(sIdx, gProject.projectName + "-auto");

    const std::string prefix = bench_sheet_prefix("bench", "goal-net");
    const std::string tar = prefix + gProject.projectName + "-auto" + ".bmp";
    copy_file(prefix + "blank.bmp", tar, false);

    // make sprite .bmp
    Bitmap bmpWork;
    bmpWork.load(tar);

    copy_goalnet(bmp, bmpWork, 106, 0, 7);
    copy_goalnet(bmp, bmpWork, 751, 30, 28);

    bmpWork.save(tar);

    // sprite convert
    convertSpriteSheet(gSpriteSheetSetup[sIdx], name);
}

void PitchDatBlkEncoder::copySpriteFiles()
{
    static constexpr const char *files[] = {
            "sprite.dat", "bench.dat", "charset.dat", "goal1.dat",
            "score.dat",  "team1.dat", "team2.dat",   "team3.dat",
    };

    const std::string swos2020Dir = getSWOSDir();
    if (swos2020Dir.empty()) {
        host().show_message("SWOS 2020 not found.");
        return;
    }

    for (const char *file : files)
        copy_file(gCurDir + "\\output\\swos-2020\\" + file, swos2020Dir + "\\" + file, false);
}

void PitchDatBlkEncoder::enableRevolvingAdboards()
{
    gProject.getFromUI();

    // Search 'revolving-adboards' (sIdx = 13)
    const int sIdx = find_sprite_sheet("revolving-adboards");
    if (sIdx < 0) return;  // NOTE(port): the original used an undefined index

    // revolving adboards - enabled
    if (gProject.enableRevolvingAdboards == 1) {
        // set file
        select_sprite_sheet(sIdx, gProject.projectName + "-auto");

        const std::string prefix = bench_sheet_prefix("score", "revolving-adboards");
        const std::string tar = prefix + gProject.projectName + "-auto" + ".bmp";
        if (!file_exists(tar)) copy_file(prefix + "blank.bmp", tar, false);

        // sprite convert
        convertSpriteSheet(gSpriteSheetSetup[sIdx],
                           "revolving-adboards-" + gProject.projectName + "-auto" + ".bmp");
    }
    // revolving adboards - disabled
    else {
        // set file
        select_sprite_sheet(sIdx, "blank");

        // sprite convert
        convertSpriteSheet(gSpriteSheetSetup[sIdx], "revolving-adboards-blank.bmp");
    }
}

void PitchDatBlkEncoder::disableCornerFlags()
{
    gProject.getFromUI();
    if (gProject.enableCornerFlags == 1) return;

    // Search 'corner-flag'
    const int sIdx = find_sprite_sheet("corner-flags");
    if (sIdx < 0) return;  // NOTE(port): the original used an undefined index

    // set file
    select_sprite_sheet(sIdx, gProject.projectName + "-auto");

    const std::string prefix = bench_sheet_prefix("bench", "corner-flags");
    copy_file(prefix + "blank.bmp", prefix + gProject.projectName + "-auto" + ".bmp", false);

    // sprite convert
    convertSpriteSheet(gSpriteSheetSetup[sIdx],
                       "corner-flags-" + gProject.projectName + "-auto" + ".bmp");
}

void PitchDatBlkEncoder::createRevolvingAdboardsLayerFile()
{
    // load gSelectedAdboards[i] from .rev
    for (int j = 0; j <= 4; ++j) gAdboardEncoder.randomizeRevolvingAdboardsSub(j, 6, true);

    for (int j = 0; j <= 4; ++j) {
        const PitchLayerSetup pls = gPitchLayerSetup[j][6];

        gAdboardEncoder.setup(pls);
        gAdboardEncoder.load();

        gAdboardEncoder.draw();
        gAdboardEncoder.save();
    }
}

} // namespace gc
