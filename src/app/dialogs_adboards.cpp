// dialogs_adboards.cpp -- set_adboard_revolving, adboard_selector and
// adboard_setup. The logic is in core/adboard_ops.cpp.
#include "dialogs_internal.h"

#include "adboard_ops.h"
#include "controller.h"

namespace gc::ui {

namespace dlg {
namespace {

Modal s_revAds;
Modal s_selector;
Modal s_adSetup;

// --- frmSetAdboards ----------------------------------------------------------

void pushSheet() { global<DlgRevAds>().set_sheet(to_image(gSetAdboardsForm.imgAboards)); }

void slotClick(int selection)
{
    if (s_selector.open()) return;
    gSetAdboardsForm.selectAdboard(selection);
    showAdboardSelector();
    gSetAdboardsForm.adboardSelectorClosed();
    pushSheet();
}

void revAdsOk()
{
    gSetAdboardsForm.btnOKClick();
    s_revAds.close();
}

// NOTE(port): the Cancel button of the original lies outside its client area, so
// it could only be left with OK or Alt+F4. The frame's close button does what
// btnCancel would have done: nothing is written.
void revAdsCancel()
{
    gSetAdboardsForm.btnCancelClick();
    s_revAds.close();
}

// --- frmAdboardSelector ------------------------------------------------------

// Mouse moves arrive faster than they are handled; only the latest counts.
int s_mouseX = 0, s_mouseY = 0;
bool s_movePending = false;

void pushSelectorCursor()
{
    const auto &g = global<DlgSelector>();
    g.set_current(to_image(gAdboardSelectorForm.imgCurrentAdboard));
    g.set_cursor_left(gAdboardSelectorForm.imgCursorLeft);
    g.set_cursor_top(gAdboardSelectorForm.imgCursorTop);
}

void selectorCancel()
{
    gAdboardSelectorForm.btnCancelClick();
    s_selector.close();
}

// --- frmAdboardSetup ---------------------------------------------------------

void pushAdSetup()
{
    const auto &g = global<DlgAdSetup>();
    const AdboardSetupForm &f = gAdboardSetupForm;
    g.set_text_color(f.cmbAdboardSetupTextColor.ItemIndex);
    g.set_background_color(f.cmbAdboardSetupBackgroundColor.ItemIndex);
    g.set_upper_color(f.cmbAdboardSetupUpperBorderColor.ItemIndex);
    g.set_lower_color(f.cmbAdboardSetupLowerBorderColor.ItemIndex);
    g.set_shadow_color(f.cmbAdboardSetupShadowColor.ItemIndex);
    g.set_text_enabled(f.cmbAdboardSetupTextColor.Enabled);
    g.set_background_enabled(f.cmbAdboardSetupBackgroundColor.Enabled);
    g.set_movement_enabled(f.movementEnabled);
    g.set_move_speed(f.trkMoveSpeed);
}

void adSetupOptionChanged()
{
    const auto &g = global<DlgAdSetup>();
    AdboardSetupForm &f = gAdboardSetupForm;
    f.cmbAdboardSetupTextColor.setItemIndex(g.get_text_color());
    f.cmbAdboardSetupBackgroundColor.setItemIndex(g.get_background_color());
    f.cmbAdboardSetupUpperBorderColor.setItemIndex(g.get_upper_color());
    f.cmbAdboardSetupLowerBorderColor.setItemIndex(g.get_lower_color());
    f.cmbAdboardSetupShadowColor.setItemIndex(g.get_shadow_color());
    adboardSetupOptionChanged();
    refreshPreviews();
}

} // namespace

void initAdboardDialogs()
{
    const auto &rev = global<DlgRevAds>();
    rev.on_slot([](int n) { s_revAds.post([n] { slotClick(n); }); });
    rev.on_ok([] { s_revAds.post(revAdsOk); });
    rev.on_close([] { s_revAds.post(revAdsCancel); });

    const auto &sel = global<DlgSelector>();
    sel.on_file_picked([] {
        s_selector.post([] {
            gAdboardSelectorForm.cmbAdboard.setItemIndex(global<DlgSelector>().get_file_index());
            gAdboardSelectorForm.cmbAdboardClick();
            global<DlgSelector>().set_sheet(to_image(gAdboardSelectorForm.imgAdboard));
        });
    });
    sel.on_mouse_moved([](int x, int y) {
        s_mouseX = x;
        s_mouseY = y;
        if (s_movePending) return;
        s_movePending = true;
        app().post([] {
            s_movePending = false;
            if (!s_selector.active()) return;
            gAdboardSelectorForm.imgAdboardMouseMove(s_mouseX, s_mouseY);
            pushSelectorCursor();
        });
    });
    sel.on_picture_clicked([](int x, int y) {
        s_selector.post([x, y] {
            gAdboardSelectorForm.imgAdboardMouseMove(x, y);
            gAdboardSelectorForm.imgAdboardClick();
            pushSelectorCursor();
            s_selector.close();
        });
    });
    sel.on_cancel([] { s_selector.post(selectorCancel); });
    // NOTE(port): the original form had no close button; the frame's one cancels
    // (Alt+F4 there applied the adboard last under the mouse).
    sel.on_close([] { s_selector.post(selectorCancel); });

    const auto &setup = global<DlgAdSetup>();
    setup.on_option_changed([] { s_adSetup.post(adSetupOptionChanged); });
    setup.on_speed_changed([](int v) {
        // applied at once, so that dragging follows the mouse
        gAdboardSetupForm.trkMoveSpeed = v;
        global<DlgAdSetup>().set_move_speed(v);
    });
    setup.on_move([](int dx, int dy) {
        s_adSetup.post([dx, dy] {
            adboardSetupMove(dx, dy);
            refreshPreviews();
        });
    });
    setup.on_move_reset([] {
        s_adSetup.post([] {
            adboardSetupMoveReset();
            refreshPreviews();
        });
    });
    setup.on_close([] { s_adSetup.post([] { s_adSetup.close(); }); });
}

} // namespace dlg

// The caller has run gSetAdboardsForm.FormActivate() (btnRevAdsSetupBegin).
void showSetAdboards()
{
    using namespace dlg;
    if (s_revAds.open()) return;
    pushSheet();
    s_revAds.run(global<DlgRevAds>());
}

void showAdboardSelector()
{
    using namespace dlg;
    if (s_selector.open()) return;
    activate([] { gAdboardSelectorForm.FormActivate(); });
    const auto &g = global<DlgSelector>();
    g.set_files(string_model(gAdboardSelectorForm.cmbAdboard.Items));
    g.set_file_index(gAdboardSelectorForm.cmbAdboard.ItemIndex);
    g.set_sheet(to_image(gAdboardSelectorForm.imgAdboard));
    pushSelectorCursor();
    s_selector.run(g);
}

void showAdboardSetup()
{
    using namespace dlg;
    if (s_adSetup.open()) return;
    activate([] { adboardSetupFormActivate(); });
    const auto &g = global<DlgAdSetup>();
    const AdboardSetupForm &f = gAdboardSetupForm;
    g.set_text_colors(string_model(f.cmbAdboardSetupTextColor.Items));
    g.set_background_colors(string_model(f.cmbAdboardSetupBackgroundColor.Items));
    g.set_upper_colors(string_model(f.cmbAdboardSetupUpperBorderColor.Items));
    g.set_lower_colors(string_model(f.cmbAdboardSetupLowerBorderColor.Items));
    g.set_shadow_colors(string_model(f.cmbAdboardSetupShadowColor.Items));
    pushAdSetup();
    s_adSetup.run(g);
}

} // namespace gc::ui
