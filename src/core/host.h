// host.h -- what the core asks of the user interface.
//
// The Delphi code reached into its forms directly. The core calls these instead;
// the application implements them. The defaults do nothing (and confirm
// nothing), which is what the command-line tests use.
#pragma once

#include <string>

namespace gc {

struct Host {
    virtual ~Host() = default;

    virtual void show_message(const std::string &) { }       // ShowMessage
    virtual bool confirm(const std::string &) { return false; } // MessageDlg OK/Cancel
    virtual void process_messages() { }                      // Application.ProcessMessages
    virtual void set_busy_cursor(bool) { }                   // Screen.Cursor := crHourGlass

    // The wait window (TfrmWait).
    virtual void progress_init() { }
    virtual void progress_set(const std::string & /*label*/, int /*current*/, int /*total*/) { }
    virtual void progress_close() { }

    // TfrmMain members the encoders call back into.
    virtual void update_pitch_layer_item(int /*idx*/) { }    // updatePitchLayerSetupItem
    virtual void restore_adboards(int /*idx*/) { }           // restoreAdboards
    virtual void pitch_layer_click() { }                     // lvwPitchLayerSetupClick(nil)
    virtual void pitch_layer_exit() { }                      // lvwPitchLayerSetupExit
    virtual void pitch_layer_virtual_exit() { }              // lvwPitchLayerSetupVirtualExit
    virtual void sprite_sheet_exit() { }                     // lvwSpriteSheetSetupExit
    virtual void repaint_pitch_preview() { }                 // imgPitchPreview.Repaint
    // gMainControls changed from the core side (TProject.putToUI, TGlobalOptions.putToUI, ...).
    virtual void main_controls_changed() { }
    // chkEnableRevolvingAdboardsClick(nil)
    virtual void enable_revolving_adboards_clicked() { }
};

Host &host();
void set_host(Host *h);  // nullptr restores the do-nothing host

// TProgressStatus: forwards to the host's wait window.
struct ProgressStatus {
    void init() { host().progress_init(); }
    void setPosition(const std::string &lbl, int c, int tot) { host().progress_set(lbl, c, tot); }
    void close() { host().progress_close(); }
};

} // namespace gc
