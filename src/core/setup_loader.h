// setup_loader.h -- the engine\*.csv setup tables (TfrmMain.loadSpriteSheetSetup,
// loadSpriteSheetSetupAmiga, loadPitchLayerSetup). Each fills the globals of the
// same name and leaves any selectedFile already there untouched.
#pragma once

namespace gc {

void loadSpriteSheetSetup();       // gSpriteSheetSetupDefault, gSpriteSheetSetup
void loadSpriteSheetSetupAmiga();  // gSpriteSheetSetupAmiga
void loadPitchLayerSetup();        // gPitchLayerSetup, gPitchLayerSetupCnt

} // namespace gc
