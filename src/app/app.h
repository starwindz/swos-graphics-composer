// app.h -- the event loop, modal loops, timers and the core's Host.
//
// The Delphi program was written around blocking calls (ShowModal, MessageDlg,
// Application.ProcessMessages). To keep that shape:
//
//   * A Slint callback must not do work itself. It posts it:
//         global.on_click([&app] { app.post([] { btnNewClick(); }); });
//     Posted tasks run from the main loop, outside Slint's event dispatch, so
//     they may block in run_modal(), show_message() or confirm().
//   * A modal dialog sets its `visible` property, calls run_modal() with a
//     predicate that becomes true when a button closed it, then hides itself.
//   * Never use slint::Timer for program logic; use App's timers.
//
// An exception escaping a task is reported in a message box, as Delphi did.
#pragma once

#include "host.h"
#include "main.h"  // generated from ui/main.slint

#include <cstdint>
#include <deque>
#include <functional>
#include <string>
#include <vector>

namespace swos {
class Window;
class GlWindowAdapter;
}

namespace gc::ui {

class App final : public gc::Host {
public:
    App(swos::Window &window, swos::GlWindowAdapter &adapter, const MainWindow &ui);

    const MainWindow &ui() const { return m_ui; }

    // Queue work to run from the main loop.
    void post(std::function<void()> task);
    // Runs the loop until done() returns true (or the program is quitting).
    void run_modal(const std::function<bool()> &done);
    // Runs the loop until quit().
    void run();
    void quit() { m_running = false; }
    bool quitting() const { return !m_running; }
    // True while a dialog or message box is open. Menu commands and shortcuts
    // must be ignored then (the menu bar is not covered by dialog overlays).
    bool in_modal() const { return m_modal_depth > 0; }

    // TTimer. Created disabled when interval_ms <= 0. Returns an id.
    int add_timer(int interval_ms, std::function<void()> on_timer, bool enabled = true);
    void enable_timer(int id, bool enabled);
    bool timer_enabled(int id) const;

    // Called when the user closes the window (FormCloseQuery); true closes.
    std::function<bool()> on_close_query;

    // The application window (frmMain.Caption, WindowState and centerForm).
    void set_window_title(const std::string &title);
    void maximize_window();
    void restore_window();
    // Centres the window on monitor idx (0 when there is no such monitor).
    void center_on_monitor(int idx);

    // A function key (1..12) pressed without modifiers: the main menu's
    // shortcuts. Return true when it was handled.
    std::function<bool(int)> on_function_key;

    // Mouse position in window logical pixels (for popup menus).
    float mouse_x() const { return m_mouse_x; }
    float mouse_y() const { return m_mouse_y; }

    // --- gc::Host (dialog parts; the controller handles the rest) --------
    void show_message(const std::string &text) override;
    bool confirm(const std::string &text) override;
    void process_messages() override;
    void set_busy_cursor(bool busy) override;
    void progress_init() override;
    void progress_set(const std::string &label, int current, int total) override;
    void progress_close() override;

    // The remaining Host members are forwarded to these.
    struct Hooks {
        std::function<void(int)> update_pitch_layer_item;
        std::function<void(int)> restore_adboards;
        std::function<void()> pitch_layer_click;
        std::function<void()> pitch_layer_exit;
        std::function<void()> pitch_layer_virtual_exit;
        std::function<void()> sprite_sheet_exit;
        std::function<void()> repaint_pitch_preview;
        std::function<void()> main_controls_changed;
        std::function<void()> enable_revolving_adboards_clicked;
    } hooks;
    void update_pitch_layer_item(int idx) override { if (hooks.update_pitch_layer_item) hooks.update_pitch_layer_item(idx); }
    void restore_adboards(int idx) override { if (hooks.restore_adboards) hooks.restore_adboards(idx); }
    void pitch_layer_click() override { if (hooks.pitch_layer_click) hooks.pitch_layer_click(); }
    void pitch_layer_exit() override { if (hooks.pitch_layer_exit) hooks.pitch_layer_exit(); }
    void pitch_layer_virtual_exit() override { if (hooks.pitch_layer_virtual_exit) hooks.pitch_layer_virtual_exit(); }
    void sprite_sheet_exit() override { if (hooks.sprite_sheet_exit) hooks.sprite_sheet_exit(); }
    void repaint_pitch_preview() override { if (hooks.repaint_pitch_preview) hooks.repaint_pitch_preview(); }
    void main_controls_changed() override { if (hooks.main_controls_changed) hooks.main_controls_changed(); }
    void enable_revolving_adboards_clicked() override { if (hooks.enable_revolving_adboards_clicked) hooks.enable_revolving_adboards_clicked(); }

private:
    struct Timer {
        int interval_ms = 0;
        uint64_t due = 0;
        bool enabled = false;
        bool running = false;
        std::function<void()> fire;
    };

    // One pass: events, a task, due timers, rendering.
    void step(bool may_wait);
    void render();
    void run_guarded(const std::function<void()> &task);
    bool ask(const std::string &text, bool confirm);
    void debug_script();

    swos::Window &m_window;
    swos::GlWindowAdapter &m_adapter;
    const MainWindow &m_ui;
    std::deque<std::function<void()>> m_tasks;
    std::deque<Timer> m_timers;  // deque: add_timer keeps references valid
    bool m_running = true;
    float m_mouse_x = 0, m_mouse_y = 0;
    int m_answer = -1;           // -1 waiting, 0 cancel, 1 ok
    int m_modal_depth = 0;
    uint64_t m_last_progress = 0;
    uint64_t m_last_process = 0;
    std::deque<std::string> m_script;  // GC_SCRIPT commands
    uint64_t m_script_due = 0;
};

App &app();

} // namespace gc::ui
