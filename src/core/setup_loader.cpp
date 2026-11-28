// setup_loader.cpp -- see setup_loader.h.
#include "setup_loader.h"

#include "globals.h"
#include "rtl.h"

#include <cstdint>

namespace gc {

namespace {

// One CSV row; throws, as indexing the TStringList did, when it is too short.
std::vector<std::string> read_row(LineReader &fp, size_t columns, const std::string &fn)
{
    std::vector<std::string> ts = comma_text(fp.readln());
    if (ts.size() < columns) throw Error("List index out of bounds: " + fn);
    return ts;
}

void assign(SpriteSheetSetup &s, const std::vector<std::string> &ts)
{
    s.startIdx = str_to_int(ts[0]);
    s.endIdx = str_to_int(ts[1]);
    s.count = static_cast<int16_t>(str_to_int(ts[2]));
    s.width = static_cast<int16_t>(str_to_int(ts[3]));
    s.height = static_cast<int16_t>(str_to_int(ts[4]));
    s.cols = static_cast<int16_t>(str_to_int(ts[5]));
    s.rows = static_cast<int16_t>(str_to_int(ts[6]));
    s.folderName = ts[7];
    s.fileName = ts[8];
}

} // namespace

void loadSpriteSheetSetup()
{
    const std::string fn = gCurDir + "\\engine\\sprite-sheet-setup.csv";
    LineReader fp(fn);

    fp.readln();
    size_t cntDefault = 0;
    size_t cnt = 0;
    while (!fp.eof()) {
        const std::vector<std::string> ts = read_row(fp, 10, fn);

        // default
        ++cntDefault;
        if (gSpriteSheetSetupDefault.size() < cntDefault)
            gSpriteSheetSetupDefault.resize(cntDefault);
        assign(gSpriteSheetSetupDefault[cntDefault - 1], ts);

        if (ts[9] != "hidden") {
            ++cnt;
            if (gSpriteSheetSetup.size() < cnt) gSpriteSheetSetup.resize(cnt);
            assign(gSpriteSheetSetup[cnt - 1], ts);
        }
    }

    gSpriteSheetSetupDefault.resize(cntDefault);
    gSpriteSheetSetup.resize(cnt);
}

void loadSpriteSheetSetupAmiga()
{
    const std::string fn = gCurDir + "\\engine\\sprite-sheet-setup-amiga.csv";
    LineReader fp(fn);

    fp.readln();
    size_t cnt = 0;
    while (!fp.eof()) {
        const std::vector<std::string> ts = read_row(fp, 2, fn);

        ++cnt;
        if (gSpriteSheetSetupAmiga.size() < cnt) gSpriteSheetSetupAmiga.resize(cnt);
        gSpriteSheetSetupAmiga[cnt - 1].folder = ts[0];
        gSpriteSheetSetupAmiga[cnt - 1].subFolder = ts[1];
    }

    gSpriteSheetSetupAmiga.resize(cnt);
}

void loadPitchLayerSetup()
{
    const std::string fn = gCurDir + "\\engine\\component-setup.csv";
    LineReader fp(fn);

    fp.readln();
    int cnt = 0;
    while (!fp.eof()) {
        const std::vector<std::string> ts = read_row(fp, 1, fn);

        if (ts[0] == "layers") {
            if (ts.size() < 4) throw Error("List index out of bounds: " + fn);
            ++cnt;
            if (cnt > MAX_PITCH_LAYER) throw Error("Too many pitch layers: " + fn);
            for (int i = 0; i < MAX_PITCH; ++i) {
                PitchLayerSetup &p = gPitchLayerSetup[i][cnt - 1];
                p.folder = ts[1];
                p.subFolder = ts[2];
                p.randomOption = ts[3];
            }
        }
    }

    gPitchLayerSetupCnt = cnt;
}

} // namespace gc
