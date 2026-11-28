// dialogs.cpp -- see dialogs.h. crowd_setup, set_shadow_color, credits and
// adboard_credits; the other forms are in dialogs_*.cpp. (wait_u is the
// framework's wait window.)
#include "dialogs_internal.h"

#include "controller.h"
#include "crowd.h"
#include "rtl.h"

#include <exception>

namespace gc::ui {

namespace dlg {

void activate(const std::function<void()> &fn)
{
    try {
        fn();
    } catch (const std::exception &e) {
        app().progress_close();
        app().set_busy_cursor(false);
        app().show_message(e.what());
    }
}

namespace {

Modal s_crowd;
Modal s_shadow;
Modal s_credits;

// --- frmCrowdCreator ---------------------------------------------------------

void pushCrowdLists()
{
    const auto &g = global<DlgCrowd>();
    const CrowdCreatorForm &f = gCrowdCreatorForm;
    g.set_stage_nums(string_model(f.cmbCommonStageNum.Items));
    g.set_sprites(string_model(f.cmbCommonCrowdSprite.Items));
    g.set_fences(string_model(f.cmbCommonFense.Items));
    g.set_top_stair_nums(string_model(f.cmbCrowdTopStairNum.Items));
    g.set_vip_stages(string_model(f.cmbCrowdTopVIPStage.Items));
    g.set_lower_panels(string_model(f.cmbCrowdTopLowerPanel.Items));
    g.set_bottom_stair_nums(string_model(f.cmbCrowdBottomStairNum.Items));
    g.set_stand_types(string_model(f.cmbCrowdSideStandType.Items));
}

void pushCrowdSelection()
{
    const auto &g = global<DlgCrowd>();
    const CrowdCreatorForm &f = gCrowdCreatorForm;
    g.set_stage_num(f.cmbCommonStageNum.ItemIndex);
    g.set_sprite(f.cmbCommonCrowdSprite.ItemIndex);
    g.set_fence(f.cmbCommonFense.ItemIndex);
    g.set_top_stair_num(f.cmbCrowdTopStairNum.ItemIndex);
    g.set_vip_stage(f.cmbCrowdTopVIPStage.ItemIndex);
    g.set_lower_panel(f.cmbCrowdTopLowerPanel.ItemIndex);
    g.set_bottom_stair_num(f.cmbCrowdBottomStairNum.ItemIndex);
    g.set_stand_type(f.cmbCrowdSideStandType.ItemIndex);
}

void pullCrowdSelection()
{
    const auto &g = global<DlgCrowd>();
    CrowdCreatorForm &f = gCrowdCreatorForm;
    f.cmbCommonStageNum.setItemIndex(g.get_stage_num());
    f.cmbCommonCrowdSprite.setItemIndex(g.get_sprite());
    f.cmbCommonFense.setItemIndex(g.get_fence());
    f.cmbCrowdTopStairNum.setItemIndex(g.get_top_stair_num());
    f.cmbCrowdTopVIPStage.setItemIndex(g.get_vip_stage());
    f.cmbCrowdTopLowerPanel.setItemIndex(g.get_lower_panel());
    f.cmbCrowdBottomStairNum.setItemIndex(g.get_bottom_stair_num());
    f.cmbCrowdSideStandType.setItemIndex(g.get_stand_type());
}

// --- frmCredits / frmAdboardCredits ------------------------------------------

void showCreditsForm(const char *title)
{
    if (s_credits.open()) return;
    const auto &g = global<DlgCredits>();
    g.set_title(title);
    g.set_text({});
    activate([&g] {
        std::string text;
        for (const std::string &line :
             read_lines(gCurDir + "\\info\\credits-for-adboard-creators.txt")) {
            text += line;
            text += '\n';
        }
        g.set_text(str(text));
    });
    s_credits.run(g);
}

} // namespace

void initMiscDialogs()
{
    const auto &crowd = global<DlgCrowd>();
    crowd.on_changed([] {
        s_crowd.post([] {
            pullCrowdSelection();
            gCrowdCreatorForm.btnCreateClick();
            pushCrowdSelection();  // creating may select the 'blank' fence
        });
    });
    crowd.on_randomize([] {
        s_crowd.post([] {
            pullCrowdSelection();
            gCrowdCreatorForm.btnRandomizeClick();
            pushCrowdSelection();
        });
    });
    crowd.on_confirm([] { s_crowd.post([] { s_crowd.close(); }); });

    const auto &shadow = global<DlgShadow>();
    shadow.on_changed([] {
        s_shadow.post([] {
            gMainControls.cmbShadowColor = global<DlgShadow>().get_color();
            host().main_controls_changed();
            cmbShadowColorClick();
        });
    });
    shadow.on_close([] { s_shadow.post([] { s_shadow.close(); }); });

    global<DlgCredits>().on_close([] { s_credits.post([] { s_credits.close(); }); });
}

} // namespace dlg

void initDialogs()
{
    dlg::initNameDialogs();
    dlg::initProjectDialogs();
    dlg::initAdboardDialogs();
    dlg::initMiscDialogs();
    dlg::initPitchDialogs();
}

void showCrowdCreator()
{
    using namespace dlg;
    if (s_crowd.open()) return;
    activate([] { gCrowdCreatorForm.FormActivate(); });
    pushCrowdLists();
    pushCrowdSelection();
    s_crowd.run(global<DlgCrowd>());
}

void showSetShadowColor()
{
    using namespace dlg;
    if (s_shadow.open()) return;
    global<DlgShadow>().set_color(gMainControls.cmbShadowColor);
    s_shadow.run(global<DlgShadow>());
}

void showCredits() { dlg::showCreditsForm("Credits"); }

void showAdboardCredits() { dlg::showCreditsForm("Credits for adboard creators"); }

} // namespace gc::ui
