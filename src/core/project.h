// project.h -- TProject and TGlobalOptions.
#pragma once

#include "globals.h"

namespace gc {

class Project {
public:
    int enableRevolvingAdboards = 0, enableCornerFlags = 0, improvedPitchPalette = 0,
        recreateSpriteFiles = 0, runSWOS = 0;
    std::string projectName;

    std::vector<std::string> spriteSheetFiles;
    int spriteSheetFilesCnt = 0;
    std::vector<std::string> spriteSheetFilesAmiga;
    int spriteSheetFilesCntAmiga = 0;

    std::string pitchLayerFiles[MAX_PITCH][MAX_PITCH_LAYER];
    int pitchLayerFilesCnt = 0;

    std::string compressName;

    void setProjectName(const std::string &pName);
    void alloc();
    void init();
    void close();
    void load();
    void save();
    void putToUI();
    void getFromUI();
    void loadLatestProjectName();
    void saveLatestProjectName();
    void setCaption();
    void exportProject();
};

class GlobalOptions {
public:
    std::string appName;
    std::string appVer;
    std::string programName;
    int gridSpacing = 0;
    int gridSnap = 0;
    int editMode = 0;
    int openFolderAfter = 0;
    int monitorID = 0;
    int maximizeWindow = 0;

    // The menu check marks are derived from these fields by the UI, so these two
    // only keep the original call sites meaningful.
    void getFromUI();
    void putToUI();
    void load();
    void save();
    void setUsentiOptions(const std::string &mode, const SpriteSheetSetup &sss);
    void setGIMPOptions(const std::string &mode, const SpriteSheetSetup &sss);
};

extern Project gProject;
extern Project sProject;
extern Project cProject;
extern GlobalOptions gGlobalOptions;

} // namespace gc
