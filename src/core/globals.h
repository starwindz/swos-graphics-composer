// globals.h -- the program-wide state of analysis_u.pas.
#pragma once

#include "host.h"
#include "types.h"
#include "win.h"

#include <string>
#include <vector>

namespace gc {

// State of main-form controls that the core reads or writes.
struct MainControls {
    int cmbPitchNo = 0;                 // cmbPitchNo.ItemIndex
    int cmbShadowColor = 0;             // cmbShadowColor.ItemIndex
    int lvwSpriteSheetSetup = 0;        // ...ItemIndex
    int lvwSpriteSheetSetupAmiga = 0;
    int lvwPitchLayerSetup = 0;
    int lvwPitchLayerSetupVirtual = 0;
    bool chkEnableRevolvingAdboards = false;
    bool chkEnableCornerFlags = false;
    bool chkImprovedPitchPalette = false;
    bool chkRecreateSpriteFiles = false;
    bool chkRunSWOS = false;
    std::string caption;                // frmMain.Caption
    std::string panMaxTiles;            // panMaxTiles.Caption
    std::string panMaxTilesAmiga;
};
extern MainControls gMainControls;

extern std::string gCurDir;  // no trailing backslash

extern std::vector<SpriteSheetSetup> gSpriteSheetSetupDefault;
extern std::vector<SpriteSheetSetup> gSpriteSheetSetup;      // size() == gSpriteSheetSetupCnt
extern SpriteSheetSetup gCurrentSpriteSheetSetup;

extern std::vector<SpriteSheetSetupAmiga> gSpriteSheetSetupAmiga;  // size() == gSpriteSheetSetupCntAmiga
extern SpriteSheetSetupAmiga gCurrentSpriteSheetSetupAmiga;

extern PitchLayerSetup gPitchLayerSetup[MAX_PITCH][MAX_PITCH_LAYER];
extern int gPitchLayerSetupCnt;
extern PitchLayerSetup gCurrentPitchLayerSetup;

extern std::string gDlgRetStatus;
extern std::string gDlgRetValue;
extern int gAdboardSelection;

extern AdboardSetup gSelectedAdboard;
extern AdboardSetup gSelectedAdboards[3];

extern bool gProgramStarted;
extern int gPitchBlkNum;
extern int gEditMode;
extern bool gDrawGrid;
extern std::vector<std::string> gLayerFiles[24];
extern bool gBmpCreation;
extern bool gAdjustObjectShadowColor;
extern RGBTRIPLE gOuterColor;
extern int gAdjustedAdboardsShadowColor;
extern bool gPitchNoSelection[6];
extern int gPos;
extern bool gEnableShowAdboardsLayout;
extern bool gEnableAdboardCheckBoxClicked;
extern bool DEFAULT_PROJECT_PROTECTED;

extern ProgressStatus gProgessStatus;  // (sic)

} // namespace gc
