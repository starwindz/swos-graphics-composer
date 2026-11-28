// adboard_ops.h -- the adboard operations of TfrmMain, and the logic of
// TfrmAdboardSetup, TfrmAdboardSelector and TfrmSetAdboards.
//
// "frmMain.lvwPitchLayerSetupClick(nil)" is host().pitch_layer_click().
#pragma once

#include "adboard.h"
#include "bitmap.h"
#include "globals.h"

#include <string>

namespace gc {

// --- Operations on the adboard layers of pitch gMainControls.cmbPitchNo ------
// Those that Delphi guarded with lvwPitchLayerSetup.ItemIndex < 0 still are.
void randomizeAdboards_Old();
void randomizeAdboards();
void randomizeCurrentAdboards();  // layer gMainControls.lvwPitchLayerSetup only
void resetAdboards();             // all but adboards-normal become 'blank'
void addAllAdboards();

// Remembers the current adboards (gAdboardsSelectorOnPitch.setup) ...
void backupAdboards();
// ... and puts those of layer idx (6..13) back into gAdboardEncoder, without
// drawing or saving.
void restoreAdboards(int idx);

// Button handlers: confirmation through host(), then the operation.
void btnRandomizeAdboardsClick();
void btnResetAdboardsClick();    // also refreshes the preview
void btnAddAllAdboardsClick();   // also refreshes the preview

// --- Project files -----------------------------------------------------------
// Copies the '-auto' layer and sprite sheet files of project pjtName that are
// named after another project, and repoints the project file at the copies.
void syncAdboardLayerFiles(const std::string &pjtName);
// Deletes the '-auto' adboard layer files that project pjtName refers to.
void deleteAdboardLayerFiles(const std::string &pjtName);

// --- Adboard layout (check boxes and picture on the main form) ---------------
struct AdboardsLayoutForm {
    bool chkAdboardsNormal = true;
    bool chkAdboardsTop = false;
    bool chkAdboardsLeftTop = false;
    bool chkAdboardsRightTop = false;
    bool chkAdboardsLeftBottom = false;
    bool chkAdboardsRightBottom = false;
    bool chkAdboardsBottom = false;
    bool chkAdboardsBottom2 = false;
    Bitmap imgLayout;  // 672x880, drawn by showAdboardsLayout
};
extern AdboardsLayoutForm gAdboardsLayoutForm;

// The adboard part of lvwPitchLayerSetupClick: if the current layer
// (gMainControls) is an adboard layer, sets the boxes from the layers and draws
// imgLayout. Call it before pitchLayerClick().
void updateAdboardsLayoutPanel();
// Checks the boxes of the layers that are not 'blank'.
void setLayoutCheckboxes();
void setCheckbox(const PitchLayerSetup &pls, bool &chk);
void showAdboardsLayout();  // does nothing unless gEnableShowAdboardsLayout
void showAdboardsLayoutSub(bool checked, Bitmap &tarBmp, const std::string &fnHeader);
void randomizeAdboardsLayout();  // applies the check boxes to the layers
void btnSetLayoutClick();        // randomizeAdboardsLayout + refresh

enum class AdboardsLayoutPreset { Default, TopBottom1, TopBottom2, FourWay1, FourWay2 };
// btnSetDefault / btnSetTopBottom1 / btnSetTopBottom2 / btnSet4Way1 / btnSet4Way2
void setAdboardsLayoutPreset(AdboardsLayoutPreset preset);
// A user click on one of the boxes (OnMouseDown + OnClick): pass the member of
// gAdboardsLayoutForm still holding the old state; it is toggled here.
void clickAdboardsLayoutCheckbox(bool &chk);

// --- Revolving adboards ------------------------------------------------------
struct RevAdboardsAnimation {
    bool timAnimationEnabled = false;  // while true, call timAnimationTimer()
    int timAnimationInterval = 150;
    Bitmap imgAdboard1, imgAdboard2, imgAdboard3;  // 128x18 strips
};
extern RevAdboardsAnimation gRevAdboardsAnimation;

// Loads the strips from sprite sheet 13 (gSpriteSheetSetup, which becomes
// gCurrentSpriteSheetSetup).
void activateRevAdboardsAnimation(bool f);
// Draws one step into gPitchEncoder.bmpRender.
void revolveAdboards(const Bitmap &src_img, int gap, int step);
// One animation frame; the UI then shows gPitchEncoder.bmpRender.
void timAnimationTimer();
// The core part of chkEnableRevolvingAdboardsClick (the UI also enables
// btnRevAdsSetup according to gMainControls.chkEnableRevolvingAdboards).
void chkEnableRevolvingAdboardsClick();

// btnRevAdsSetupClick around the modal TfrmSetAdboards. Begin returns false when
// not confirmed; otherwise gSetAdboardsForm is ready: select virtual component
// 6 (selectComponent), show the dialog, and call End once it is closed.
bool btnRevAdsSetupBegin();
void btnRevAdsSetupEnd();

// gSelectedAdboards <-> the .rev file of gCurrentSpriteSheetSetup
void loadSelectedAdboardsInfo();
void saveSelectedAdboardsInfo();

// --- TfrmAdboardSetup (options of gAdboardEncoder.currentAdboard) ------------
void adboardSetupFormActivate();
void adboardSetupOptionChanged();            // any of the five combo boxes
void adboardSetupMove(int dirX, int dirY);   // -1/0/1, times trkMoveSpeed
void adboardSetupMoveReset();
void adboardSetupUpdateShapeCursor();
// btnAdboardSetupSet0/1/2Click after the selector dialog has closed: applies
// gSelectedAdboard (if any) to adboard n of gAdboardEncoder.
void applySelectedAdboard(int n);

// --- TfrmAdboardSelector -----------------------------------------------------
// The picture is shown stretched to 576x576; mouse coordinates are relative to
// it. imgAdboard sits at (16, 56) in the dialog.
struct AdboardSelectorForm {
    ComboBoxState cmbAdboard{
        {"SWOS", "games", "games-and-movies-and-etc", "games-and-movies-and-etc_II",
         "games-and-movies-and-etc_III", "games-and-movies-and-etc_IV",
         "games-and-movies-and-etc_V", "games-and-movies-and-etc_VI",
         "games-and-movies-and-etc_VII", "games-and-movies-and-etc_VIII",
         "games-and-movies-and-etc_VIIII", "games-and-movies-and-etc_X",
         "generic-season-pitches-1996-1997", "companies", "commercial", "Non-Commercial",
         "adboards-chars-nx5-0", "adboards-chars-nx5-1", "adboards-chars-nx5-2",
         "adboards-chars-nx5-3", "adboards-chars-nx5-4", "Blank"},
        0};
    Bitmap imgAdboard;         // the picture of the chosen file
    Bitmap imgCurrentAdboard;  // 256x12 preview of the adboard under the mouse
    int imgCursorLeft = 136, imgCursorTop = 120;  // imgCursor, dialog coordinates

    void FormActivate();  // when the dialog opens; clears gSelectedAdboard
    void LoadAdboardBMP();
    void cmbAdboardClick() { LoadAdboardBMP(); }
    void imgAdboardMouseMove(int X, int Y);  // sets gSelectedAdboard
    void imgAdboardClick();                  // then close the dialog
    void btnCancelClick();                   // clears gSelectedAdboard, then close
    void FormCloseQuery();                   // on any other way of closing
};
extern AdboardSelectorForm gAdboardSelectorForm;

// --- TfrmSetAdboards ----------------------------------------------------------
struct SetAdboardsForm {
    Bitmap imgAboards;  // the revolving adboards sheet (128x90, shown 256x180)

    void FormActivate();
    // A slot button (btnAdboardLeft_0 = 0, _1 = 1, _2 = 2, Center = 5, 6, 7,
    // Right = 10, 11, 12): call this, run the selector dialog, then
    // adboardSelectorClosed().
    void selectAdboard(int selection);
    void adboardSelectorClosed();
    void btnOKClick();      // writes the sheet and the .rev file; then close
    void btnCancelClick();  // then close
};
extern SetAdboardsForm gSetAdboardsForm;

} // namespace gc
