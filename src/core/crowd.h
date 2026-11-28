// crowd.h -- TCrowdMaker (renders the crowd layer .bmp; .crs holds the setup)
// and the data side of TfrmCrowdCreator (crowd_setup_u).
#pragma once

#include "adboard.h"  // ComboBoxState
#include "bitmap.h"
#include "globals.h"

namespace gc {

struct CrowdCommonSetup {
    int stageNum = 0, crowdSprite = 0;
    int fense = 0;
};

struct CrowdTopSetup {
    int stairNum = 0, vipStage = 0, lowerPanel = 0;
    int adboardsEnabled = 0;
    AdboardSetup adboardSetups[3];
};

struct CrowdBottomSetup {
    int stairNum = 0;
};

struct CrowdSideSetup {
    int standType = 0;
};

class CrowdMaker {
public:
    PitchLayerSetup pitchLayerSetup;

    CrowdCommonSetup commonSetup;
    CrowdTopSetup topSetup;
    CrowdBottomSetup bottomSetup;
    CrowdSideSetup sideSetup;

    void initData();

    void save();
    void load();
    // Reads gCrowdCreatorForm (fense / side stand names; may select the 'blank'
    // fence) and writes the layer .bmp of pitchLayerSetup.
    void make();

    void getFromUI();  // reads gCrowdCreatorForm
    void blt(Bitmap &bmpTar, const Bitmap &bmpSrc, int row, int col, int arrIdx);
};

// The controls of TfrmCrowdCreator, with the initial values of the .dfm. The
// fence and side stand lists are filled by fillFilelist().
struct CrowdCreatorForm {
    ComboBoxState cmbCommonStageNum{{"3"}, 0};
    ComboBoxState cmbCommonCrowdSprite{
        {"Brown", "Brown-Gray", "Gray", "Yellow", "Custom 1", "Custom 2", "Custom 3"}, 0};
    ComboBoxState cmbCommonFense{{"None", "Custom 1", "Custom 2", "Custom 3"}, 1};

    ComboBoxState cmbCrowdTopStairNum{{"2", "3", "4"}, 1};
    ComboBoxState cmbCrowdTopVIPStage{{"None", "Upper", "Lower"}, 1};
    ComboBoxState cmbCrowdTopLowerPanel{{"Original"}, 0};
    ComboBoxState cmbCrowdTopAdboardsEnabled{{"Disabled", "Enabled"}, 0};

    ComboBoxState cmbCrowdBottomStairNum{{"2", "3", "4"}, 1};

    ComboBoxState cmbCrowdSideStandType{{"None", "Custom 1", "Custom 2", "Custom 3", "Custom 4",
                                         "Custom 5", "Custom 6", "Custom 7", "Custom 8",
                                         "Custom 9"},
                                        1};

    ComboBoxState cmbAdboardSetupUpperBorderColorLeft{
        {"None", "White", "Black", "White 2", "Gray", "Blue", "Red"}, 1};
    ComboBoxState cmbAdboardSetupLowerBorderColorLeft{
        {"None", "White", "Black", "White 2", "Gray", "Blue", "Red"}, 2};
    ComboBoxState cmbAdboardSetupUpperBorderColorCenter{
        {"None", "White", "Black", "White 2", "Gray", "Blue", "Red"}, 1};
    ComboBoxState cmbAdboardSetupLowerBorderColorCenter{
        {"None", "White", "Black", "White 2", "Gray", "Blue", "Red"}, 2};
    ComboBoxState cmbAdboardSetupUpperBorderColorRight{
        {"None", "White", "Black", "White 2", "Gray", "Blue", "Red"}, 1};
    ComboBoxState cmbAdboardSetupLowerBorderColorRight{
        {"None", "White", "Black", "White 2", "Gray", "Blue", "Red"}, 2};

    // Call when the dialog opens: refills the lists, picks a random fence and
    // side stand and creates the crowd.
    void FormActivate();
    // Call after any combo box change.
    void btnCreateClick();
    void btnRandomizeClick();
    void randomizeCombobox(ComboBoxState &cmb);
    void fillFilelist();
};

extern CrowdMaker gCrowdMaker;
extern CrowdCreatorForm gCrowdCreatorForm;

} // namespace gc
