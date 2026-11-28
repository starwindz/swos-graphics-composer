// sprite_ops.h -- the sprite sheet operations of TfrmMain (analysis_u.pas).
//
// An "item" is what the sprite sheet file list shows. For the PC list that is
// the variant name alone ("default"); for the Amiga list it is the file name.
#pragma once

#include "types.h"

#include <string>
#include <vector>

namespace gc {

// What FormCreate did to gSpriteEncoder: sets its folders from gCurDir, turns
// the preview on and loads sprite-info.csv and sprite.dat. Call once at start.
void initSpriteEncoder();

std::string SSS_Strip(const SpriteSheetSetup &sss, const std::string &itm);    // file -> item
std::string SSS_Restore(const SpriteSheetSetup &sss, const std::string &itm);  // item -> file

// The contents of fileSSList / fileSSListAmiga (setSpriteSheetFileList[Amiga]):
// "-default" first, then "-blank", then the rest.
std::vector<std::string> getSpriteSheetFileList(const SpriteSheetSetup &sss);
std::vector<std::string> getSpriteSheetFileListAmiga(const SpriteSheetSetupAmiga &sss);

void deleteFilesInFolder(const std::string &folder, const std::string &msk);
void syncDuplicatedSpriteFolder(const SpriteSheetSetup &sss1, const SpriteSheetSetup &sss2);

// itm here is the bmp file name inside the sheet's folder.
void convertSpriteSheetFunc(const SpriteSheetSetup &sss, const std::string &itm);
// Also converts the sheets duplicated from this one (other teams, keepers, ...).
void convertSpriteSheet(const SpriteSheetSetup &sss, const std::string &itm);
void convertSpriteSheetAmiga(const SpriteSheetSetupAmiga &sss);

// selectedItem is the selected entry of the file list; "" means no selection.
void convertCurrentSpriteSheet(const std::string &selectedItem);
void convertCurrentSpriteSheetAmiga(const std::string &selectedItem);
void convertAllSpriteSheets();
void convertAllSpriteSheetsAmiga();

// The "default sprites" tab: builds <sheet>-default.bmp from engine\bmp\work for
// entry idx of gSpriteSheetSetupDefault, or for all of them.
void createSpriteSheet(int idx);
void createAllSpriteSheets();

} // namespace gc
