// controller_internal.h -- shared by the controller*.cpp files (TfrmMain).
#pragma once

#include "app.h"
#include "controller.h"

#include <functional>
#include <string>
#include <vector>

namespace gc::ui {

// pageMain.ActivePage
enum MainPage {
    tabDefaultSprites = 0,
    tabSpritesAmiga = 1,
    tabSprites = 2,
    tabPitches = 3,
    tabDebug = 4,
    tabTemp = 5,
};
// pagePitchesPreview.ActivePage
enum PreviewPage {
    tabLayerPreview = 0,
    tabPitchPreview = 1,
    tabPitchPreviewAmiga = 2,
    tabTutorial = 3,
    tabNote = 4,
};

// The state of the main form's controls that gMainControls does not hold.
struct MainFormState {
    bool developers = false;
    int pageMain = tabPitches;
    int pagePitchesPreview = tabPitchPreview;
    bool virtualTabsVisible = true;
    FileList fileSSList, fileSSListAmiga, filePLList;
    std::string panSpriteSheetFiles = "Sprite Sheet Files";
    std::string panSpriteSheetFilesAmiga = "Sprite Sheet Files";
    std::string panPitchLayerFiles = "Pitch Component Files";
    bool panHideFilePLList = false;
    bool plButtonsEnabled = true;
    bool layoutEnabled = true;
    bool mnuAdjustColorEnabled = false;
    bool btnRevAdsSetupEnabled = true;
    // A command of the main form is running: further input is ignored.
    bool busy = false;
};
extern MainFormState gMain;

// Marks the main form busy for the lifetime of the object.
struct MainBusy {
    bool previous;
    MainBusy() : previous(gMain.busy) { gMain.busy = true; }
    ~MainBusy() { gMain.busy = previous; }
};

// Screen.Cursor := crHourGlass ... crDefault
struct HourGlass {
    HourGlass() { app().set_busy_cursor(true); }
    ~HourGlass() { app().set_busy_cursor(false); }
};

// Runs a main-form event handler from the main loop, unless the form is busy or
// a dialog is open; the screen is brought up to date afterwards.
void mainCommand(std::function<void()> handler);

void pushState();       // everything but the pictures
void pushPitchImages();
void pushCursor();      // shpPitchPreview

// SetFocus on a file list: 1 sprite sheets, 2 Amiga, 3 pitch components.
void focusList(int target);
void setPageMain(int page);
float getScaleFactor(int comboIndex);

// --- Tutorial and Note ------------------------------------------------------
void tutorialInit();
void tutorialShow(int cur);
void tutorialMove(int direction);  // -1 / +1 pages of the current tutorial
void noteLoad();
void noteSave();
void noteSetCurrent(int idx);

// --- Sprite tabs (controller_sprites.cpp) -----------------------------------
// Runs the chosen pixel editor on a sheet or component picture; a default file
// is opened as a copy. mode is "sprite" or "pitch". False when not installed.
bool openPixelEditor(const char *mode, const SpriteSheetSetup &sss, const std::string &source,
                     bool defaultFile, bool quoted);
bool spriteCommand(const std::string &id);
void spriteListClicked(int list, int row);
void spriteListMoved(int list, int row);
void spriteScaleClick(bool amiga);
void spriteWheel(float delta);
void pushSpriteImages();

// --- Pitch tab (controller_pitch.cpp) ----------------------------------------
void initPitchCallbacks();
bool pitchCommand(const std::string &id);
void pitchListClicked(int list, int row);
void pitchListMoved(int list, int row);
void pitchCombo(const std::string &id, int index);
void pitchWheel(int view, float delta);
void selectPitchTab(int pitch);  // TVirtualTabControl.selectTab
void syncSelectorInputs();
void mnuCreateAndPublish();
void btnAdjustColorClick();

} // namespace gc::ui
