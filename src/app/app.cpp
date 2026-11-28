// app.cpp -- see app.h.
//
// Debug hook: GC_SCRIPT="wait 1000; click 100 200; rclick 5 5; move 1 1;
// drag 1 1 50 50; wheel 5 5 1; key F1; type abc; shot C:\x.bmp; close; quit"
// drives the program for testing. Coordinates are logical window pixels.
// Commands run one at a time, 400 ms apart. "close" is the window's close
// button (runs the close query); "quit" ends the program without it.
#include "app.h"

#include "rtl.h"
#include "slint_gl_platform.h"
#include "window.h"

#include <SDL3/SDL.h>

#include <algorithm>
#include <cstdio>
#include <sstream>

namespace gc::ui {

namespace {
App *g_app = nullptr;
}

App &app() { return *g_app; }

App::App(swos::Window &window, swos::GlWindowAdapter &adapter, const MainWindow &ui)
    : m_window(window), m_adapter(adapter), m_ui(ui)
{
    g_app = this;
    m_ui.global<Messages>().on_answered([this](bool ok) { m_answer = ok ? 1 : 0; });
    if (const char *script = SDL_getenv("GC_SCRIPT")) {
        std::stringstream in(script);
        std::string command;
        while (std::getline(in, command, ';'))
            if (!gc::trim(command).empty()) m_script.push_back(gc::trim(command));
        m_script_due = SDL_GetTicks() + 1000;
    }
}

void App::post(std::function<void()> task) { m_tasks.push_back(std::move(task)); }

void App::run_guarded(const std::function<void()> &task)
{
    try {
        task();
    } catch (const std::exception &e) {
        progress_close();
        set_busy_cursor(false);
        std::fprintf(stderr, "[error] %s\n", e.what());
        show_message(e.what());
    }
}

int App::add_timer(int interval_ms, std::function<void()> on_timer, bool enabled)
{
    Timer t;
    t.interval_ms = std::max(interval_ms, 1);
    t.enabled = enabled && interval_ms > 0;
    t.due = SDL_GetTicks() + t.interval_ms;
    t.fire = std::move(on_timer);
    m_timers.push_back(std::move(t));
    return static_cast<int>(m_timers.size()) - 1;
}

void App::enable_timer(int id, bool enabled)
{
    Timer &t = m_timers.at(static_cast<size_t>(id));
    if (enabled && !t.enabled) t.due = SDL_GetTicks() + t.interval_ms;
    t.enabled = enabled;
}

bool App::timer_enabled(int id) const { return m_timers.at(static_cast<size_t>(id)).enabled; }

void App::set_window_title(const std::string &title)
{
    SDL_SetWindowTitle(m_window.sdl_window(), title.c_str());
}

void App::maximize_window() { SDL_MaximizeWindow(m_window.sdl_window()); }

void App::restore_window() { SDL_RestoreWindow(m_window.sdl_window()); }

void App::center_on_monitor(int idx)
{
    SDL_Window *window = m_window.sdl_window();
    int count = 0;
    SDL_DisplayID *displays = SDL_GetDisplays(&count);
    if (!displays) return;
    SDL_Rect bounds{};
    const bool ok = count > 0 && SDL_GetDisplayBounds(displays[idx > 0 && idx < count ? idx : 0],
                                                      &bounds);
    SDL_free(displays);
    if (!ok) return;

    int w = 0, h = 0, top = 0, left = 0, bottom = 0, right = 0;
    SDL_GetWindowSize(window, &w, &h);
    SDL_GetWindowBordersSize(window, &top, &left, &bottom, &right);
    // As centerForm, but the title bar is kept on the monitor.
    const int x = bounds.x + std::max(0, (bounds.w - (w + left + right)) / 2) + left;
    const int y = bounds.y + std::max(0, (bounds.h - (h + top + bottom)) / 2) + top;
    SDL_SetWindowPosition(window, x, y);
}

void App::render()
{
    if (m_adapter.render_if_needed()) m_window.swap();
}

void App::debug_script()
{
    if (m_script.empty() || SDL_GetTicks() < m_script_due) return;
    const std::string line = m_script.front();
    m_script.pop_front();
    m_script_due = SDL_GetTicks() + 400;

    std::stringstream in(line);
    std::string verb;
    in >> verb;
    auto &w = m_adapter.window();
    if (verb == "wait") {
        int ms = 0;
        in >> ms;
        m_script_due = SDL_GetTicks() + ms;
    } else if (verb == "click" || verb == "rclick" || verb == "dblclick" || verb == "move") {
        float x = 0, y = 0;
        in >> x >> y;
        const slint::LogicalPosition p({x, y});
        m_mouse_x = x;
        m_mouse_y = y;
        w.dispatch_pointer_move_event(p);
        const auto button = verb == "rclick" ? slint::PointerEventButton::Right
                                             : slint::PointerEventButton::Left;
        const int times = verb == "move" ? 0 : verb == "dblclick" ? 2 : 1;
        for (int i = 0; i < times; ++i) {
            w.dispatch_pointer_press_event(p, button);
            w.dispatch_pointer_release_event(p, button);
        }
    } else if (verb == "type") {
        std::string text;
        std::getline(in >> std::ws, text);
        for (char c : text) {
            const slint::SharedString s(std::string(1, c));
            w.dispatch_key_press_event(s);
            w.dispatch_key_release_event(s);
        }
    } else if (verb == "shot") {
        std::string path;
        std::getline(in >> std::ws, path);
        m_adapter.window().request_redraw();
        if (m_adapter.render_if_needed()) {
            m_window.capture_framebuffer(path);
            m_window.swap();
        }
    } else if (verb == "drag") {
        float x = 0, y = 0, x2 = 0, y2 = 0;
        in >> x >> y >> x2 >> y2;
        const auto left = slint::PointerEventButton::Left;
        w.dispatch_pointer_move_event(slint::LogicalPosition({x, y}));
        w.dispatch_pointer_press_event(slint::LogicalPosition({x, y}), left);
        for (int i = 1; i <= 4; ++i)
            w.dispatch_pointer_move_event(slint::LogicalPosition(
                    {x + (x2 - x) * i / 4, y + (y2 - y) * i / 4}));
        w.dispatch_pointer_release_event(slint::LogicalPosition({x2, y2}), left);
    } else if (verb == "wheel") {
        float x = 0, y = 0, notches = 0;
        in >> x >> y >> notches;
        const slint::LogicalPosition p({x, y});
        w.dispatch_pointer_move_event(p);
        w.dispatch_pointer_scroll_event(p, 0, notches * 40);
    } else if (verb == "key") {
        std::string name;
        in >> name;
        namespace keys = slint::platform::key_codes;
        slint::SharedString text;
        if (name.size() > 1 && name[0] == 'F' && on_function_key &&
            on_function_key(gc::str_to_int(name.substr(1)))) {
            return;
        }
        if (name.size() > 1 && name[0] == 'F') {
            const char32_t code = 0xF704 + gc::str_to_int(name.substr(1)) - 1;
            const char utf8[3] = {static_cast<char>(0xE0 | (code >> 12)),
                                  static_cast<char>(0x80 | ((code >> 6) & 0x3F)),
                                  static_cast<char>(0x80 | (code & 0x3F))};
            text = slint::SharedString(std::string(utf8, 3));
        } else if (name == "Up") {
            text = slint::SharedString(keys::UpArrow);
        } else if (name == "Down") {
            text = slint::SharedString(keys::DownArrow);
        } else if (name == "Return") {
            text = slint::SharedString(keys::Return);
        } else if (name == "Escape") {
            text = slint::SharedString(keys::Escape);
        }
        w.dispatch_key_press_event(text);
        w.dispatch_key_release_event(text);
    } else if (verb == "close") {
        if (m_modal_depth == 0)
            post([this] { if (!on_close_query || on_close_query()) quit(); });
    } else if (verb == "quit") {
        quit();
    } else {
        std::fprintf(stderr, "[debug] unknown script command: %s\n", line.c_str());
    }
}

void App::step(bool may_wait)
{
    int timeout_ms = 0;
    if (may_wait && m_tasks.empty() && !m_adapter.needs_redraw()) {
        timeout_ms = 1000;
        if (const auto next = slint::platform::duration_until_next_timer_update())
            timeout_ms = static_cast<int>(std::clamp<long long>(next->count(), 0, 1000));
        const uint64_t now = SDL_GetTicks();
        for (const Timer &t : m_timers)
            if (t.enabled && !t.running)
                timeout_ms = std::min(timeout_ms, static_cast<int>(t.due > now ? t.due - now : 0));
        if (!m_script.empty()) timeout_ms = std::min(timeout_ms, 50);
        timeout_ms = std::max(timeout_ms, 1);
    } else if (may_wait && m_adapter.needs_redraw()) {
        timeout_ms = 10;
    }

    SDL_Event event;
    bool have = timeout_ms > 0 ? SDL_WaitEventTimeout(&event, timeout_ms) : SDL_PollEvent(&event);
    while (have) {
        if (event.type == SDL_EVENT_MOUSE_MOTION || event.type == SDL_EVENT_MOUSE_BUTTON_DOWN) {
            const float k = std::max(0.1f, m_adapter.ui_scale() * m_window.units_per_logical());
            m_mouse_x = (event.type == SDL_EVENT_MOUSE_MOTION ? event.motion.x : event.button.x) / k;
            m_mouse_y = (event.type == SDL_EVENT_MOUSE_MOTION ? event.motion.y : event.button.y) / k;
        }
        if (event.type == SDL_EVENT_KEY_DOWN && event.key.key == SDLK_RETURN &&
            (event.key.mod & SDL_KMOD_ALT)) {
            m_window.toggle_fullscreen();
            m_adapter.sync_size();
        } else if (event.type == SDL_EVENT_KEY_DOWN && !event.key.repeat &&
                   !(event.key.mod & (SDL_KMOD_CTRL | SDL_KMOD_ALT | SDL_KMOD_SHIFT)) &&
                   event.key.key >= SDLK_F1 && event.key.key <= SDLK_F12 && on_function_key &&
                   on_function_key(static_cast<int>(event.key.key - SDLK_F1) + 1)) {
            // a menu shortcut
        } else {
            m_adapter.handle_sdl_event(event);
        }
        have = SDL_PollEvent(&event);
    }

    if (m_adapter.close_requested()) {
        m_adapter.clear_close_request();
        // As with a Delphi modal form, the main window cannot be closed while a
        // dialog is open.
        if (m_modal_depth == 0)
            post([this] { if (!on_close_query || on_close_query()) quit(); });
    }

    swos::SdlPlatform::drain_tasks();
    slint::platform::update_timers_and_animations();

    if (!m_tasks.empty()) {
        const std::function<void()> task = std::move(m_tasks.front());
        m_tasks.pop_front();
        run_guarded(task);
    }

    const uint64_t now = SDL_GetTicks();
    for (size_t i = 0; i < m_timers.size(); ++i) {
        Timer &t = m_timers[i];
        if (!t.enabled || t.running || now < t.due) continue;
        t.due = now + t.interval_ms;
        t.running = true;
        run_guarded(t.fire);
        t.running = false;
    }

    debug_script();
    render();
}

void App::run()
{
    while (m_running) step(true);
}

void App::run_modal(const std::function<bool()> &done)
{
    ++m_modal_depth;
    while (m_running && !done()) step(true);
    --m_modal_depth;
}

bool App::ask(const std::string &text, bool confirm)
{
    auto &box = m_ui.global<Messages>();
    // A message raised while another is up (from a timer) waits its turn.
    if (box.get_visible()) run_modal([&box] { return !box.get_visible(); });
    box.set_text(slint::SharedString(text));
    box.set_confirm(confirm);
    box.set_visible(true);
    m_answer = -1;
    run_modal([this] { return m_answer >= 0; });
    box.set_visible(false);
    const bool ok = m_answer == 1;
    m_answer = -1;
    return ok;
}

void App::show_message(const std::string &text) { ask(text, false); }
bool App::confirm(const std::string &text) { return ask(text, true); }

void App::process_messages()
{
    // The encoders call this once per pixel row; drawing the whole window each
    // time would dominate them. While the wait window is up, 30 Hz is enough.
    const uint64_t now = SDL_GetTicks();
    if (m_ui.global<Wait>().get_visible() && now - m_last_process < 33) return;
    m_last_process = now;
    step(false);
}

void App::set_busy_cursor(bool busy)
{
    static SDL_Cursor *wait = SDL_CreateSystemCursor(SDL_SYSTEM_CURSOR_WAIT);
    SDL_SetCursor(busy ? wait : SDL_GetDefaultCursor());
}

void App::progress_init()
{
    auto &w = m_ui.global<Wait>();
    w.set_text({});
    w.set_fraction(0);
    w.set_visible(true);
    m_last_progress = 0;
    render();
}

void App::progress_set(const std::string &label, int current, int total)
{
    auto &w = m_ui.global<Wait>();
    w.set_text(slint::SharedString(label));
    w.set_fraction(total > 0 ? std::clamp(static_cast<float>(current) / total, 0.f, 1.f) : 0.f);
    // Callers report often (once per pixel row); redraw at about 30 Hz.
    const uint64_t now = SDL_GetTicks();
    if (now - m_last_progress >= 33) {
        m_last_progress = now;
        // Only paint and keep the window responsive; no tasks or timers run.
        SDL_PumpEvents();
        slint::platform::update_timers_and_animations();
        render();
    }
}

void App::progress_close()
{
    m_ui.global<Wait>().set_visible(false);
    render();
}

} // namespace gc::ui
