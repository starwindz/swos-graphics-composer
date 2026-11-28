// sprite_ops.cpp -- see sprite_ops.h.
#include "sprite_ops.h"

#include "globals.h"
#include "rtl.h"
#include "sprite_encoder.h"
#include "sprite_encoder_amiga.h"

namespace gc {

namespace {

// StringReplace(s, from, to, [rfReplaceAll, rfIgnoreCase])
std::string replace_all_text(const std::string &s, const std::string &from, const std::string &to)
{
    if (from.empty()) return s;
    const std::string haystack = lower_case(s);
    const std::string needle = lower_case(from);
    std::string out;
    size_t done = 0;
    for (size_t p = haystack.find(needle); p != std::string::npos; p = haystack.find(needle, done)) {
        out.append(s, done, p - done);
        out += to;
        done = p + needle.size();
    }
    out.append(s, done, std::string::npos);
    return out;
}

// getSpriteSheetSetup(lvwSpriteSheetSetupDefault, idx)
SpriteSheetSetup getSpriteSheetSetupDefault(int idx)
{
    if (idx < 0 || idx >= static_cast<int>(gSpriteSheetSetupDefault.size()))
        throw Error("List index out of bounds (sprite sheet setup " + int_to_str(idx) + ")");
    return gSpriteSheetSetupDefault[idx];
}

// "-default" first, then "-blank", then everything else.
std::vector<std::string> order_sheet_files(const std::vector<std::string> &files)
{
    std::vector<std::string> out;
    for (const auto &f : files)
        if (pos("-default.bmp", f) > 0) { out.push_back(f); break; }
    for (const auto &f : files)
        if (pos("-blank.bmp", f) > 0) { out.push_back(f); break; }
    for (const auto &f : files)
        if (pos("-default.bmp", f) == 0 && pos("-blank.bmp", f) == 0) out.push_back(f);
    return out;
}

} // namespace

void initSpriteEncoder()
{
    gSpriteEncoder.curDir = gCurDir;
    gSpriteEncoder.setDebugConsole(false);
    gSpriteEncoder.setPreviewImage(true);

    gSpriteEncoder.setWorkDir(gCurDir + "\\output\\swos-2020");
    gSpriteEncoder.loadSpriteInfo();
    gSpriteEncoder.loadSpriteIndex();
}

std::string SSS_Restore(const SpriteSheetSetup &sss, const std::string &itm)
{
    return sss.fileName + "-" + itm + ".bmp";
}

std::string SSS_Strip(const SpriteSheetSetup &sss, const std::string &itm)
{
    const int ln = static_cast<int>(sss.fileName.size());
    return copy_str(itm, ln + 2, static_cast<int>(itm.size()) - (ln + 2 + 3));
}

std::vector<std::string> getSpriteSheetFileList(const SpriteSheetSetup &sss)
{
    std::vector<std::string> out = order_sheet_files(list_files(
            gCurDir + "\\engine\\sprite-sheet\\" + sss.folderName + "\\" + sss.fileName, "*.bmp"));
    for (auto &f : out) f = SSS_Strip(sss, f);
    return out;
}

std::vector<std::string> getSpriteSheetFileListAmiga(const SpriteSheetSetupAmiga &sss)
{
    return order_sheet_files(list_files(
            gCurDir + "\\engine\\sprite-sheet-amiga\\" + sss.folder + "\\" + sss.subFolder,
            "*.bmp"));
}

void deleteFilesInFolder(const std::string &folder, const std::string &msk)
{
    for (const auto &name : list_files(folder, msk)) delete_file(folder + "\\" + name);
}

void syncDuplicatedSpriteFolder(const SpriteSheetSetup &sss1, const SpriteSheetSetup &sss2)
{
    // set src and tar folder
    const std::string srcFolder =
            gCurDir + "\\engine\\sprite-sheet\\" + sss1.folderName + "\\" + sss1.fileName;
    const std::string tarFolder =
            gCurDir + "\\engine\\sprite-sheet\\" + sss2.folderName + "\\" + sss2.fileName;

    // delete files in the sync foler
    deleteFilesInFolder(tarFolder, "*.bmp");

    // copy file
    for (const auto &name : list_files(srcFolder, "*.bmp")) {
        const std::string src = srcFolder + "\\" + name;
        const std::string tar =
                tarFolder + "\\" + replace_all_text(name, sss1.fileName, sss2.fileName);
        copy_file(src, tar, false);
    }
}

void convertSpriteSheetFunc(const SpriteSheetSetup &sss, const std::string &itm)
{
    const std::string fn = gCurDir + "\\engine\\sprite-sheet\\" + sss.folderName + "\\" +
            sss.fileName + "\\" + itm;
    gSpriteEncoder.setSpriteSheet(fn, sss.width, sss.height, sss.cols, sss.rows);
    gSpriteEncoder.open(sss);

    for (int i = sss.startIdx; i <= sss.endIdx; ++i) {
        gSpriteEncoder.init(i - sss.startIdx, i);
        gSpriteEncoder.encode();
        gSpriteEncoder.save();
    }
    gSpriteEncoder.close(sss);
}

void convertSpriteSheet(const SpriteSheetSetup &sss, const std::string &itm)
{
    // primary
    convertSpriteSheetFunc(sss, itm);

    // duplication process
    auto duplicate = [&](int idx) {
        const SpriteSheetSetup sss2 = getSpriteSheetSetupDefault(idx);
        syncDuplicatedSpriteFolder(sss, sss2);
        const std::string itm2 = replace_all_text(itm, sss.fileName, sss2.fileName);
        convertSpriteSheetFunc(sss2, itm2);
    };

    if (sss.fileName == "team1-set1") {
        duplicate(25);  // team1-set2
        duplicate(26);  // team1-set3
    }

    if (sss.fileName == "team2-set1") {
        duplicate(28);  // team2-set2
        duplicate(29);  // team2-set3
    }

    if (sss.fileName == "team3-set1") {
        duplicate(31);  // team3-set2
        duplicate(32);  // team3-set3
    }

    if (sss.fileName == "team1-main-goalkeeper") {
        duplicate(34);  // team1-reserved-goalkeeper
        duplicate(35);  // team2-main-goalkeeper
        duplicate(36);  // team2-reserved-goalkeeper
    }

    if (sss.fileName == "head-types") {
        duplicate(49);  // head-types-2
    }
}

void convertSpriteSheetAmiga(const SpriteSheetSetupAmiga &sss)
{
    gSpriteEncoderAmiga.makeRaw(sss);
}

void convertCurrentSpriteSheet(const std::string &selectedItem)
{
    if (selectedItem.empty()) return;

    convertSpriteSheet(gCurrentSpriteSheetSetup,
                       SSS_Restore(gCurrentSpriteSheetSetup, selectedItem));
}

void convertCurrentSpriteSheetAmiga(const std::string &selectedItem)
{
    if (selectedItem.empty()) return;

    // The file converted is the one gCurrentSpriteSheetSetupAmiga names.
    convertSpriteSheetAmiga(gCurrentSpriteSheetSetupAmiga);
}

void convertAllSpriteSheets()
{
    const int cnt = static_cast<int>(gSpriteSheetSetup.size());
    gProgessStatus.init();
    for (int i = 0; i < cnt; ++i) {
        gProgessStatus.setPosition("Sprite files are being created...", i, cnt - 1);
        convertSpriteSheet(gSpriteSheetSetup[i], gSpriteSheetSetup[i].fileName + "-" +
                                                         gSpriteSheetSetup[i].selectedFile +
                                                         ".bmp");
        host().process_messages();
    }
    gProgessStatus.close();
}

void convertAllSpriteSheetsAmiga()
{
    const int cnt = static_cast<int>(gSpriteSheetSetupAmiga.size());
    gProgessStatus.init();
    for (int i = 0; i < cnt; ++i) {
        gProgessStatus.setPosition("Sprite files are being created...", i, cnt - 1);
        convertSpriteSheetAmiga(gSpriteSheetSetupAmiga[i]);
        host().process_messages();
    }
    gProgessStatus.close();
}

void createSpriteSheet(int idx)
{
    if (idx < 0) return;

    gSpriteEncoder.createSpriteSheetFile(getSpriteSheetSetupDefault(idx));
}

void createAllSpriteSheets()
{
    host().set_busy_cursor(true);

    const int n = static_cast<int>(gSpriteSheetSetupDefault.size());
    for (int i = 0; i < n; ++i) createSpriteSheet(i);

    host().set_busy_cursor(false);
}

} // namespace gc
