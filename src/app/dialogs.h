// dialogs.h -- the other forms, each shown modally. Implemented by dialogs*.cpp.
// Every show* function returns when its dialog has been closed; results are
// passed as in Delphi (gDlgRetStatus, gDlgRetValue, globals).
#pragma once

namespace gc::ui {

void initDialogs();  // once, after App exists: binds callbacks and timers

void showSelectYourProject();
void showProjectFileManagement();

void showNewSpriteSheet();
void showRenameSpriteSheet();
void showSaveAsSpriteSheet();
void showNewSpriteSheetAmiga();
void showRenameSpriteSheetAmiga();
void showSaveAsSpriteSheetAmiga();
void showNewPitchLayer();
void showRenamePitchLayer();
void showSaveAsPitchLayer();

void showSetAdboards();          // frmSetAdboards
void showAdboardSelector();      // frmAdboardSelector
void showAdboardSetup();         // frmAdboardSetup
void showCrowdCreator();
void showSetShadowColor();
void showRandomPitchGenerator();
void showBrowsePitches();
void showCredits();              // frmCredits
void showAdboardCredits();       // frmAdboardCredits
void showImportProject();

// F9 is also a main menu shortcut, and the menu takes the key before an open
// dialog sees it. The main form calls this for it while a dialog is open; it
// presses Generate in the random pitch generator or its preview (else nothing).
void dialogShortcutF9();

} // namespace gc::ui
