// globals.cpp -- see globals.h and host.h.
#include "globals.h"

namespace gc {

namespace {
Host g_null_host;
Host *g_host = &g_null_host;
} // namespace

Host &host() { return *g_host; }
void set_host(Host *h) { g_host = h ? h : &g_null_host; }

MainControls gMainControls;
std::string gCurDir;
std::vector<SpriteSheetSetup> gSpriteSheetSetupDefault;
std::vector<SpriteSheetSetup> gSpriteSheetSetup;
SpriteSheetSetup gCurrentSpriteSheetSetup;
std::vector<SpriteSheetSetupAmiga> gSpriteSheetSetupAmiga;
SpriteSheetSetupAmiga gCurrentSpriteSheetSetupAmiga;
PitchLayerSetup gPitchLayerSetup[MAX_PITCH][MAX_PITCH_LAYER];
int gPitchLayerSetupCnt = 0;
PitchLayerSetup gCurrentPitchLayerSetup;
std::string gDlgRetStatus;
std::string gDlgRetValue;
int gAdboardSelection = 0;
AdboardSetup gSelectedAdboard;
AdboardSetup gSelectedAdboards[3];
bool gProgramStarted = false;
int gPitchBlkNum = 0;
int gEditMode = 0;
bool gDrawGrid = false;
std::vector<std::string> gLayerFiles[24];
bool gBmpCreation = false;
bool gAdjustObjectShadowColor = false;
RGBTRIPLE gOuterColor{};
int gAdjustedAdboardsShadowColor = 0;
bool gPitchNoSelection[6]{};
int gPos = 0;
bool gEnableShowAdboardsLayout = true;
bool gEnableAdboardCheckBoxClicked = true;
bool DEFAULT_PROJECT_PROTECTED = true;
ProgressStatus gProgessStatus;

} // namespace gc
