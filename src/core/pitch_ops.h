// pitch_ops.h -- the TfrmMain methods of analysis_u.pas that do the work around
// the pitch encoders: the layer file list, rendering the previews, creating and
// publishing a project, opening the output folders.
//
// The pitch and layer in question are gMainControls.cmbPitchNo and
// gMainControls.lvwPitchLayerSetup (an index into gPitchLayerSetup[pitch], not
// the row of the virtual list). getSWOSDir is in sys_paths.h.
#pragma once

#include "bitmap.h"
#include "globals.h"

#include <string>
#include <vector>

namespace gc {

// Main-form controls only these operations use. The application keeps them up to
// date, and reads them back in Host::main_controls_changed (publishing resets
// the preview pitch type).
struct PitchOpsControls {
    int cmbPreviewPitchType = 0;  // ...ItemIndex: 0 normal ... 6 muddy
};
extern PitchOpsControls gPitchOpsControls;

// The images the original assigned to its image views.
struct PitchViews {
    Bitmap imgLayerPreview;       // imgLayerPreview.Bitmap
    Bitmap imgPitchPreview;       // imgPitchPreview.Bitmap
    Bitmap imgPitchPreviewAmiga;  // imgPitchPreviewAmiga.Bitmap (Amiga mode only)
};
extern PitchViews gPitchViews;

std::string PLS_Strip(const PitchLayerSetup &pls, const std::string &itm);    // file -> item
std::string PLS_Restore(const PitchLayerSetup &pls, const std::string &itm);  // item -> file

// The contents of filePLList (setPitchLayerFileList). The caption of the panel
// above it is "Adboards Layout" for adboard layers, otherwise
// "Pitch Component Files (<count>)".
std::vector<std::string> getPitchLayerFileList(const PitchLayerSetup &pls);
// searchItemIndexInListBox: the index of itm, or 0 when it is not listed.
int searchItemIndexInList(const std::vector<std::string> &list, const std::string &itm);

// filePLListClick without the widgets: makes selectedItem the file of the
// current layer, handles adboard and shadow layers, and renders gPitchViews and
// gPitchEncoder.bmpRender. "" means nothing is selected. Returns false when it
// did nothing. Afterwards the application refreshes its own controls
// (setPitchLayerOptions, the adboard selector on the pitch, scale factors).
bool filePLListClick(const std::string &selectedItem);

// The same part of lvwPitchLayerSetupClick: sets gCurrentPitchLayerSetup, finds
// the layer's file in its list and calls filePLListClick. This is the core of
// what Host::pitch_layer_click has to do.
bool pitchLayerClick();

// Prints the grid and tile numbers over the preview when gDrawGrid is set; used
// after "check tiles", which runs the encoder for the current edit mode first.
void drawGrid();

// output\pitch1..5.bmp, rendered as shown on screen (preview pitch type
// included).
void makePitchBmpFiles();
// output\pitch1..6.bmp. testPitch >= 0 renders that pitch into all six files.
void makePitchBmpFilesMute(bool adjustObjectShadowColorFlag, int testPitch);

bool projectModified();  // gProject differs from cProject

// Both ask for confirmation through Host::confirm and return false when
// refused (or, for "game-launcher", when there is no SWOS directory). mode is
// "project" or "game-launcher". The current directory must be gCurDir.
bool createAllAndPublish(const std::string &mode);
bool createAllAndPublishAmiga();

void openOutputFolder();
void openOutputFolderAmiga();

// The two "create and publish" menu items, minus switching tabs.
void mnuCreateAndPublishClick();
void mnuCreateAndPublishToGamelauncherClick();

} // namespace gc
