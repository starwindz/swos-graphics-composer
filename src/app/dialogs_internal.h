// dialogs_internal.h -- shared by dialogs*.cpp.
#pragma once

#include "app.h"
#include "dialogs.h"
#include "ui_util.h"

#include <functional>
#include <string>
#include <utility>

namespace gc::ui::dlg {

template <class G> const G &global() { return app().ui().global<G>(); }

// The modal state of one dialog.
class Modal {
public:
    bool open() const { return m_open; }
    // Open, not yet closed and not still handling an earlier event.
    bool active() const { return m_open && !m_closed && !m_busy; }

    // ShowModal: shows the dialog and returns once close() has been called.
    template <class G> void run(const G &g)
    {
        if (m_open) return;
        m_open = true;
        m_closed = false;
        m_busy = false;
        g.set_visible(true);
        app().run_modal([this] { return m_closed; });
        g.set_visible(false);
        m_open = false;
    }

    void close() { m_closed = true; }

    // For Slint callbacks: runs fn from the main loop. It is dropped when the
    // dialog has been closed meanwhile, or while an earlier event of this dialog
    // is still being handled (a second click behind a message box or a child
    // dialog).
    void post(std::function<void()> fn)
    {
        app().post([this, fn = std::move(fn)] {
            if (!active()) return;
            struct Busy {
                bool &flag;
                explicit Busy(bool &f) : flag(f) { flag = true; }
                ~Busy() { flag = false; }
            } busy(m_busy);
            fn();
        });
    }

private:
    bool m_open = false;
    bool m_closed = true;
    bool m_busy = false;
};

// Runs a form's OnCreate / OnActivate code. As in Delphi, an error is reported
// and the dialog opens all the same.
void activate(const std::function<void()> &fn);

void initNameDialogs();
void initProjectDialogs();
void initAdboardDialogs();
void initMiscDialogs();
void initPitchDialogs();

// The forms only reachable from the project file management. `selected` is the
// file selected there ("name.prj"); listChanged(file) refreshes its list and
// selects the file.
using ListChanged = std::function<void(const std::string &)>;
void showNewProjectFile(const ListChanged &listChanged);
void showRenameProjectFile(const std::string &selected, const ListChanged &listChanged);
void showSaveAsProjectFile(const std::string &selected, const ListChanged &listChanged);

} // namespace gc::ui::dlg
