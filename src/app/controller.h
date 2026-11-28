// controller.h -- the main form (TfrmMain). Implemented by controller*.cpp.
// Dialogs may call these; add declarations as needed.
#pragma once

#include "globals.h"

#include <string>
#include <vector>

namespace gc::ui {

// A TListBox: the items and the selected index (-1: none).
struct FileList {
    std::vector<std::string> items;
    int itemIndex = -1;
    std::string selected() const
    {
        return itemIndex >= 0 && itemIndex < static_cast<int>(items.size())
                ? items[static_cast<size_t>(itemIndex)] : std::string();
    }
};

void initController();   // once, after App exists: binds callbacks and timers
void formCreate();
void formActivate();     // loads setups and the project, then asks for a project
bool formCloseQuery();

FileList &fileSSList();
FileList &fileSSListAmiga();
FileList &filePLList();
void refreshFileLists(); // pushes the three lists to the screen

void fileSSListClick();
void fileSSListAmigaClick();
void filePLListClick();
void setSpriteSheetFileList(const SpriteSheetSetup &sss);
void setSpriteSheetFileListAmiga(const SpriteSheetSetupAmiga &sss);
void setPitchLayerFileList(const PitchLayerSetup &pls);
bool checkValidName(const std::string &s);
void searchAndSelectFileList(FileList &list, const std::string &item);
void lvwSpriteSheetSetupClick();
void lvwSpriteSheetSetupAmigaClick();
void lvwPitchLayerSetupClick();
void lvwPitchLayerSetupExit();
void selectComponent(int idx);  // a row of the visible component list
// Redraws the shadow layer over the pitch preview (no control calls this in the
// original either).
void drawShadowEffect();
void cmbPitchNoClick();
void cmbShadowColorClick();
void showPitchesTab();   // pageMain.ActivePage := tabPitches
// Shows the core's preview bitmaps again after something drew into them.
void refreshPreviews();
// The scale selected for the pitch preview (cmbPreviewPitchScaleFactor).
float getPitchPreviewScale();

} // namespace gc::ui
