// project.cpp -- TProject and TGlobalOptions (analysis_u.pas).
#include "project.h"

#include "rtl.h"
#include "sys_paths.h"

#include <algorithm>
#include <cstdio>

namespace gc {

Project gProject;
Project sProject;
Project cProject;
GlobalOptions gGlobalOptions;

namespace {

std::string project_file(const std::string &name)
{
    return gCurDir + "\\project\\" + name + ".prj";
}

int size_of(const std::vector<std::string> &v) { return static_cast<int>(v.size()); }

// ReadLn over the bytes of a file, without any code page conversion.
std::vector<std::string> read_raw_lines(const std::string &path)
{
    const std::vector<uint8_t> raw = read_bytes(path);
    std::vector<std::string> lines;
    std::string cur;
    for (size_t i = 0; i < raw.size(); ++i) {
        const char c = static_cast<char>(raw[i]);
        if (c == 0x1A) break;  // Ctrl-Z ends a Delphi text file
        if (c == '\r' || c == '\n') {
            if (c == '\r' && i + 1 < raw.size() && raw[i + 1] == '\n') ++i;
            lines.push_back(cur);
            cur.clear();
        } else {
            cur += c;
        }
    }
    if (!cur.empty()) lines.push_back(cur);
    return lines;
}

} // namespace

// --- TProject --------------------------------------------------------------

void Project::setProjectName(const std::string &pName)
{
    projectName = pName;  // 'default';
    setCaption();
}

// The original only (de)allocated the per-layer notes, which are commented out.
void Project::alloc() { }
void Project::close() { }

void Project::init()
{
    enableRevolvingAdboards = 1;
    enableCornerFlags = 1;
    improvedPitchPalette = 1;
    recreateSpriteFiles = 1;
    runSWOS = 1;

    spriteSheetFilesCnt = static_cast<int>(gSpriteSheetSetup.size());  // 36
    spriteSheetFiles.assign(spriteSheetFilesCnt, "default");

    spriteSheetFilesCntAmiga = static_cast<int>(gSpriteSheetSetupAmiga.size());  // 18
    spriteSheetFilesAmiga.assign(spriteSheetFilesCntAmiga, "default");

    pitchLayerFilesCnt = std::min(gPitchLayerSetupCnt, MAX_PITCH_LAYER);
    for (int j = 0; j < MAX_PITCH; ++j) {
        for (int i = 0; i < pitchLayerFilesCnt; ++i) pitchLayerFiles[j][i] = "default";
        for (int i = 6; i <= 13; ++i) pitchLayerFiles[j][i] = "blank";
        if (j == 5) {
            pitchLayerFiles[j][4] = "blank";
            pitchLayerFiles[j][18] = "no-animation";
            pitchLayerFiles[j][19] = "blank";
            pitchLayerFiles[j][20] = "blank";
        }
    }
}

void Project::load()
{
    const std::string fn = project_file(projectName);
    if (!file_exists(fn)) {
        init();
        save();
        return;
    }

    LineReader fp(fn);

    enableRevolvingAdboards = fp.read_int();
    enableCornerFlags = fp.read_int();
    improvedPitchPalette = fp.read_int();

    recreateSpriteFiles = fp.read_int();
    runSWOS = fp.read_int();

    spriteSheetFilesCnt = std::max(fp.read_int(), 0);
    spriteSheetFiles.resize(spriteSheetFilesCnt);
    for (auto &f : spriteSheetFiles) f = fp.readln();

    spriteSheetFilesCntAmiga = std::max(fp.read_int(), 0);
    spriteSheetFilesAmiga.resize(spriteSheetFilesCntAmiga);
    for (auto &f : spriteSheetFilesAmiga) f = fp.readln();

    const int cnt = std::max(fp.read_int(), 0);
    pitchLayerFilesCnt = std::min(cnt, MAX_PITCH_LAYER);
    for (int j = 0; j < MAX_PITCH; ++j) {
        for (int i = 0; i < cnt; ++i) {
            const std::string dm = fp.readln();
            // NOTE(port): the original wrote past its array for more than 32
            // layers; the extra names are skipped.
            if (i < MAX_PITCH_LAYER) pitchLayerFiles[j][i] = dm;
        }
    }
}

void Project::save()
{
    std::vector<std::string> out;

    out.push_back(int_to_str(enableRevolvingAdboards));
    out.push_back(int_to_str(enableCornerFlags));
    out.push_back(int_to_str(improvedPitchPalette));

    out.push_back(int_to_str(recreateSpriteFiles));
    out.push_back(int_to_str(runSWOS));

    out.push_back(int_to_str(spriteSheetFilesCnt));
    for (int i = 0; i < spriteSheetFilesCnt; ++i) out.push_back(spriteSheetFiles[i]);

    out.push_back(int_to_str(spriteSheetFilesCntAmiga));
    for (int i = 0; i < spriteSheetFilesCntAmiga; ++i) out.push_back(spriteSheetFilesAmiga[i]);

    out.push_back(int_to_str(pitchLayerFilesCnt));
    for (int j = 0; j < MAX_PITCH; ++j)
        for (int i = 0; i < pitchLayerFilesCnt; ++i) out.push_back(pitchLayerFiles[j][i]);

    write_lines(project_file(projectName), out);
}

void Project::putToUI()
{
    gMainControls.chkEnableRevolvingAdboards = enableRevolvingAdboards == 1;
    gMainControls.chkEnableCornerFlags = enableCornerFlags == 1;
    gMainControls.chkImprovedPitchPalette = improvedPitchPalette == 1;
    gMainControls.chkRecreateSpriteFiles = recreateSpriteFiles == 1;
    gMainControls.chkRunSWOS = runSWOS == 1;

    // NOTE(port): a project listing more sheets than the setup tables have is
    // clipped to the tables.
    const int sheets = std::min(spriteSheetFilesCnt, static_cast<int>(gSpriteSheetSetup.size()));
    for (int i = 0; i < sheets; ++i) gSpriteSheetSetup[i].selectedFile = spriteSheetFiles[i];

    const int amiga = std::min(spriteSheetFilesCntAmiga,
                               static_cast<int>(gSpriteSheetSetupAmiga.size()));
    for (int i = 0; i < amiga; ++i)
        gSpriteSheetSetupAmiga[i].selectedFile = spriteSheetFilesAmiga[i];

    for (int j = 0; j < MAX_PITCH; ++j)
        for (int i = 0; i < pitchLayerFilesCnt; ++i)
            gPitchLayerSetup[j][i].selectedFile = pitchLayerFiles[j][i];

    host().main_controls_changed();
    host().enable_revolving_adboards_clicked();
}

void Project::getFromUI()
{
    enableRevolvingAdboards = gMainControls.chkEnableRevolvingAdboards ? 1 : 0;
    enableCornerFlags = gMainControls.chkEnableCornerFlags ? 1 : 0;
    improvedPitchPalette = gMainControls.chkImprovedPitchPalette ? 1 : 0;
    recreateSpriteFiles = gMainControls.chkRecreateSpriteFiles ? 1 : 0;
    runSWOS = gMainControls.chkRunSWOS ? 1 : 0;

    const int sheets = std::min({spriteSheetFilesCnt, size_of(spriteSheetFiles),
                                 static_cast<int>(gSpriteSheetSetup.size())});
    for (int i = 0; i < sheets; ++i) spriteSheetFiles[i] = gSpriteSheetSetup[i].selectedFile;

    const int amiga = std::min({spriteSheetFilesCntAmiga, size_of(spriteSheetFilesAmiga),
                                static_cast<int>(gSpriteSheetSetupAmiga.size())});
    for (int i = 0; i < amiga; ++i)
        spriteSheetFilesAmiga[i] = gSpriteSheetSetupAmiga[i].selectedFile;

    for (int j = 0; j < MAX_PITCH; ++j)
        for (int i = 0; i < pitchLayerFilesCnt; ++i)
            pitchLayerFiles[j][i] = gPitchLayerSetup[j][i].selectedFile;
}

void Project::loadLatestProjectName()
{
    const std::string fn = gCurDir + "\\project\\latest.ini";
    if (!file_exists(fn)) {
        projectName = "default";
        saveLatestProjectName();
        setCaption();
        return;
    }

    LineReader fp(fn);
    projectName = fp.readln();

    setCaption();
}

void Project::saveLatestProjectName()
{
    write_lines(gCurDir + "\\project\\latest.ini", {projectName});
}

void Project::setCaption()
{
    const std::string eMode = gGlobalOptions.editMode == 0 ? "SWOS 2020 Mode" : "Amiga Mode";

    gMainControls.caption = gGlobalOptions.appName + ": " + gGlobalOptions.appVer + " (" + eMode +
                            ") - [" + projectName + ".prj]";
    host().main_controls_changed();
}

// Packs compressName.prj and the images this object refers to into
// share\<compressName>.7z. Paths are relative to the current directory, which
// must be gCurDir, as in the original.
void Project::exportProject()
{
    host().set_busy_cursor(true);

    // tools\7z\7z a -spf test1.7z -ir@list.txt
    std::vector<std::string> list;
    list.push_back("project\\" + gProject.compressName + ".prj");

    const int sheets = std::min(spriteSheetFilesCnt, static_cast<int>(gSpriteSheetSetup.size()));
    for (int i = 0; i < sheets; ++i) {
        const SpriteSheetSetup &sss = gSpriteSheetSetup[i];
        const std::string stem = "engine\\sprite-sheet\\" + sss.folderName + "\\" +
                                 sss.fileName + "\\" + sss.fileName + "-" + spriteSheetFiles[i];
        list.push_back(stem + ".bmp");
        list.push_back(stem + ".rev");
    }

    for (int j = 0; j < MAX_PITCH; ++j) {
        for (int i = 0; i < pitchLayerFilesCnt; ++i) {
            const PitchLayerSetup &pls = gPitchLayerSetup[j][i];
            const std::string dm = "engine\\component\\" + pls.folder + "\\" + pls.subFolder +
                                   "\\" + pls.subFolder + "-" + pitchLayerFiles[j][i] + ".*";
            const int p = pos("[", dm);
            if (p > 0) list.push_back(copy_str(dm, 1, p - 2) + ".bmp");
            list.push_back(dm);
        }
    }

    write_lines(gCurDir + "\\temp\\list.txt", list);

    delete_file("share\\" + gProject.compressName + ".7z");
    runExeAndWait("tools\\7z\\7z.exe",
                  " a -spf share\\" + gProject.compressName + ".7z -ir@temp\\list.txt", SW_HIDE);
    host().set_busy_cursor(false);

    host().show_message("Current pitches have been exported to \"share\\" + compressName +
                        ".7z\".");
}

// --- TGlobalOptions ----------------------------------------------------------

// The check marks only ever held "on or off" (and one of three editors), so
// reading them back narrows whatever the .ini file contained.
void GlobalOptions::getFromUI()
{
    editMode = editMode == 0 ? 0 : 1;
    openFolderAfter = openFolderAfter == 1 ? 1 : 0;
    if (programName != "gimp" && programName != "usenti") programName = "photoshop";
    gridSpacing = gridSpacing == 1 ? 1 : 0;
    gridSnap = gridSnap == 1 ? 1 : 0;
    monitorID = monitorID == 0 ? 0 : 1;
    maximizeWindow = maximizeWindow == 1 ? 1 : 0;
}

void GlobalOptions::putToUI() { host().main_controls_changed(); }

void GlobalOptions::load()
{
    const std::string fn = gCurDir + "\\project\\global-options.ini";
    if (!file_exists(fn)) {
        appName = "SWOS Graphics Composer";
        appVer = "";

        editMode = 0;
        programName = "gimp";
        gridSpacing = 0;
        gridSnap = 0;
        save();
        return;
    }

    LineReader fp(fn);

    appName = fp.readln();
    appVer = fp.readln();

    editMode = fp.read_int();
    openFolderAfter = fp.read_int();
    programName = fp.readln();
    gridSpacing = fp.read_int();
    gridSnap = fp.read_int();

    monitorID = fp.read_int();
    maximizeWindow = fp.read_int();
}

void GlobalOptions::save()
{
    write_lines(gCurDir + "\\project\\global-options.ini",
                {
                        appName,
                        appVer,
                        int_to_str(editMode),
                        int_to_str(openFolderAfter),
                        programName,
                        int_to_str(gridSpacing),
                        int_to_str(gridSnap),
                        int_to_str(monitorID),
                        int_to_str(maximizeWindow),
                });
}

void GlobalOptions::setGIMPOptions(const std::string &mode, const SpriteSheetSetup &sss)
{
    float xspacing = 16, yspacing = 16;
    if (mode == "sprite") {
        xspacing = sss.width;
        yspacing = sss.height;
    }

    const std::string srcFn = getGIMPPrefDirectory() + "\\" + "gimprc";
    const std::string tarFn = getGIMPPrefDirectory() + "\\" + "gimprc.tmp";
    copy_file(srcFn, tarFn, false);

    // The file is copied through byte for byte apart from the replaced lines.
    const std::vector<std::string> lines = read_raw_lines(tarFn);

    // NOTE(port): Format('%.6f') used the locale's decimal separator; GIMP only
    // understands a point.
    auto spacing = [](const char *key, float value) {
        char buf[64];
        std::snprintf(buf, sizeof(buf), "    (%s %.6f)", key, static_cast<double>(value));
        return std::string(buf);
    };

    std::string body;
    for (const std::string &dm : lines) {
        if (pos("show-grid", dm) > 0)
            body += gridSpacing == 1 ? "    (show-grid yes)" : "    (show-grid no)";
        else if (pos("snap-to-grid", dm) > 0)
            body += gridSnap == 1 ? "    (snap-to-grid yes)" : "    (snap-to-grid no)";
        else if (pos("xspacing", dm) > 0)
            body += spacing("xspacing", xspacing);
        else if (pos("yspacing", dm) > 0)
            body += spacing("yspacing", yspacing);
        else
            body += dm;
        body += "\r\n";
    }
    write_bytes(srcFn, body.data(), body.size());
}

void GlobalOptions::setUsentiOptions(const std::string &mode, const SpriteSheetSetup &sss)
{
    const std::string mainview = "\\Software\\Coranac\\usenti\\mainview";
    const bool sprite = mode == "sprite";

    //  set registry for usenti
    saveToReg(HKEY_CURRENT_USER, mainview, "tilewidth", sprite ? sss.width : 16);
    saveToReg(HKEY_CURRENT_USER, mainview, "tileheight", sprite ? sss.height : 16);
    saveToReg(HKEY_CURRENT_USER, mainview, "tile", gridSpacing);
    saveToReg(HKEY_CURRENT_USER, mainview, "viewmode", gridSnap == 1 ? 5 : 1);
    saveToReg(HKEY_CURRENT_USER, "\\Software\\Coranac\\usenti\\main", "PalBPC", 8);
}

} // namespace gc
