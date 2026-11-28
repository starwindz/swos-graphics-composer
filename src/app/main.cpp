// main.cpp -- SDL3 window, Slint UI, then the program (see app.h).
#include "app.h"
#include "controller.h"
#include "dialogs.h"
#include "globals.h"
#include "rtl.h"
#include "slint_gl_platform.h"
#include "window.h"

#include <SDL3/SDL.h>
#include <SDL3/SDL_main.h>

#include <memory>

namespace {

constexpr int kDesignWidth = 1360;
constexpr int kDesignHeight = 770;   // menu, tool bar, tabs, page, status bar

void fail(const std::string &what)
{
    SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_ERROR, "SWOS Graphics Composer", what.c_str(),
                             nullptr);
}

} // namespace

int main(int, char **)
{
    if (!SDL_Init(SDL_INIT_VIDEO)) {
        fail(std::string("SDL_Init: ") + SDL_GetError());
        return 1;
    }

    // All data lives beside the executable (the Delphi program used its folder).
    if (const char *base = SDL_GetBasePath()) {
        gc::gCurDir = base;
        while (!gc::gCurDir.empty() && (gc::gCurDir.back() == '\\' || gc::gCurDir.back() == '/'))
            gc::gCurDir.pop_back();
        gc::set_current_dir(gc::gCurDir);
    }

    swos::Window window;
    swos::WindowOptions options;
    options.title = "SWOS Graphics Composer";
    options.base_width = kDesignWidth;
    options.base_height = kDesignHeight;
    if (!window.create(options)) {
        fail(window.last_error());
        SDL_Quit();
        return 1;
    }

    auto platform = std::make_unique<swos::SdlPlatform>(window);
    swos::SdlPlatform *sdl_platform = platform.get();
    slint::platform::set_platform(std::move(platform));

    {
        auto ui = MainWindow::create();
        swos::GlWindowAdapter *adapter = sdl_platform->adapter();
        gc::ui::App app(window, *adapter, *ui);
        gc::set_host(&app);

        ui->show();
        adapter->sync_size();

        gc::ui::initController();
        gc::ui::initDialogs();
        app.on_close_query = [] { return gc::ui::formCloseQuery(); };
        // The main menu's shortcuts (see ui/main/menu.slint).
        app.on_function_key = [&ui](int key) {
            const char *id = key == 1    ? "mnu-project-management"
                             : key == 2  ? "mnu-save-project"
                             : key == 5  ? "mnu-publish"
                             : key == 9  ? "mnu-random-pitch"
                             : key == 10 ? "mnu-open-output"
                                         : nullptr;
            if (!id) return false;
            ui->global<AppMenu>().invoke_close();
            ui->global<MainActions>().invoke_command(id);
            return true;
        };
        app.post([] { gc::ui::formCreate(); gc::ui::formActivate(); });
        app.run();

        gc::set_host(nullptr);
        // Close any menu still open: Slint 1.17 aborts when a window is torn
        // down with a popup open while an element had the focus.
        const slint::SharedString escape(slint::platform::key_codes::Escape);
        for (int i = 0; i < 4; ++i) {
            adapter->window().dispatch_key_press_event(escape);
            adapter->window().dispatch_key_release_event(escape);
        }
        ui->hide();
    }
    window.destroy();
    SDL_Quit();
    return 0;
}
