// dialogs_project.cpp -- select_your_project, project_file_man and
// import_project.
#include "dialogs_internal.h"

#include "adboard_ops.h"
#include "controller.h"
#include "pitch_ops.h"
#include "project.h"
#include "rtl.h"
#include "sys_paths.h"

#include <algorithm>
#include <memory>
#include <string>
#include <vector>

namespace gc::ui {

namespace dlg {
namespace {

Modal s_select;
Modal s_projects;
Modal s_import;

bool s_newOrLoad = false;
bool s_prjDeleted = false;
FileList s_prjList;     // frmProjectFileManagement.filePFList
FileList s_importList;  // frmImportProject.filePFList

// The files matching dir\mask, "default.prj" first.
std::vector<std::string> defaultFirst(const std::string &dir, const std::string &mask)
{
    const std::vector<std::string> files = list_files(dir, mask);
    std::vector<std::string> out;
    for (const std::string &f : files)
        if (lower_case(f) == "default.prj") {
            out.push_back(f);
            break;
        }
    for (const std::string &f : files)
        if (lower_case(f) != "default.prj") out.push_back(f);
    return out;
}

// --- frmProjectFileManagement ------------------------------------------------

// The rows are updated in place: a GList that is given a new model while on
// screen can leave the texts of its rows unpainted.
std::shared_ptr<slint::VectorModel<ListRow>> s_prjRows;

void setRows(slint::VectorModel<ListRow> &rows, const std::vector<std::string> &items)
{
    while (rows.row_count() > items.size()) rows.erase(rows.row_count() - 1);
    for (size_t i = 0; i < items.size(); ++i) {
        if (i >= rows.row_count()) {
            rows.push_back(list_row({items[i]}));
            continue;
        }
        const ListRow row = *rows.row_data(i);
        std::static_pointer_cast<slint::VectorModel<slint::SharedString>>(row.cells)
            ->set_row_data(0, str(items[i]));
    }
}

void pushProjectList()
{
    setRows(*s_prjRows, s_prjList.items);
    global<DlgProjects>().set_current(s_prjList.itemIndex);
}

void setProjectFileList()
{
    s_prjList.items = defaultFirst(gCurDir + "\\project", "*.prj");
    s_prjList.itemIndex =
        s_prjList.items.empty()
            ? -1
            : searchItemIndexInList(s_prjList.items, gProject.projectName + ".prj");
    pushProjectList();
}

void projectsFormActivate()
{
    setProjectFileList();
    s_prjDeleted = false;
    global<DlgProjects>().set_cancel_enabled(true);
}

// The user's selection; "" when there is none.
std::string selectedProject()
{
    s_prjList.itemIndex = global<DlgProjects>().get_current();
    return s_prjList.selected();
}

void listChanged(const std::string &file)
{
    setProjectFileList();
    searchAndSelectFileList(s_prjList, file);
    pushProjectList();
}

void btnSelectClick()
{
    const std::string itm = selectedProject();
    if (itm.empty()) return;
    gProject.setProjectName(change_file_ext(itm, ""));

    gProject.load();
    gProject.putToUI();

    showPitchesTab();
    gMainControls.lvwPitchLayerSetup = 0;
    host().main_controls_changed();
    lvwPitchLayerSetupClick();

    s_prjDeleted = false;
    global<DlgProjects>().set_cancel_enabled(true);

    s_projects.close();
}

void btnNewClick()
{
    if (selectedProject().empty()) return;
    showNewProjectFile(listChanged);
}

void btnRenameClick()
{
    const std::string itm = selectedProject();
    if (itm.empty()) return;
    if (lower_case(itm) == "default.prj") {
        app().show_message("Warning! Default project file cannot be renamed.");
        return;
    }
    showRenameProjectFile(itm, listChanged);
}

void btnSaveAsClick()
{
    const std::string itm = selectedProject();
    if (itm.empty()) return;
    showSaveAsProjectFile(itm, listChanged);
}

void btnDeleteClick()
{
    const std::string itm = selectedProject();
    if (itm.empty()) return;

    if (lower_case(itm) == "default.prj") {
        app().show_message("Warning! Default project file cannot be deleted.");
        return;
    }

    if (app().confirm("Are you sure to delete " + itm + "?")) {
        deleteAdboardLayerFiles(copy_str(itm, 1, pos(".prj", itm) - 1));
        delete_file(gCurDir + "\\project\\" + itm);

        setProjectFileList();

        s_prjDeleted = true;
        global<DlgProjects>().set_cancel_enabled(false);
    }
}

void btnOpenFolderClick() { shell_open(gCurDir + "\\share"); }

void btnExportClick()
{
    const std::string itm = selectedProject();
    if (itm.empty()) return;

    const std::string curPrjName = gProject.projectName;
    const std::string selPrjName = copy_str(itm, 1, pos(".prj", itm) - 1);

    if (!app().confirm("Are you sure to export " + selPrjName + ".prj?")) return;

    set_current_dir(gCurDir);  // exportProject works with relative paths
    if (selPrjName == curPrjName) {
        gProject.getFromUI();
        gProject.save();

        gProject.compressName = selPrjName;
        gProject.exportProject();
    } else {
        // NOTE(port): the current project is also restored after an error.
        const auto restore = [&curPrjName] {
            gProject.projectName = curPrjName;
            gProject.load();
        };
        try {
            gProject.projectName = selPrjName;
            gProject.load();

            gProject.compressName = selPrjName;
            gProject.exportProject();
        } catch (...) {
            restore();
            throw;
        }
        restore();
    }

    btnOpenFolderClick();
}

// --- frmImportProject --------------------------------------------------------

void importProject()
{
    s_importList.itemIndex = global<DlgImport>().get_current();
    const std::string a7z = s_importList.selected();
    if (a7z.empty()) return;
    const std::string a7zHeader = copy_str(a7z, 1, pos(".7z", a7z) - 1);
    const std::string prj = a7zHeader + ".prj";

    if (!app().confirm("Are you sure to import " + a7z + "?")) return;

    // (compared case-sensitively, as the original did)
    if (std::find(s_prjList.items.begin(), s_prjList.items.end(), prj) != s_prjList.items.end() &&
        !app().confirm("Are you sure to overwrite the project?"))
        return;

    // extract the .7z file
    app().set_busy_cursor(true);
    set_current_dir(gCurDir);
    runExeAndWait("tools\\7z\\7z.exe", " x \"share\\" + a7z + "\" -y", SW_HIDE);
    app().set_busy_cursor(false);

    projectsFormActivate();
    searchAndSelectFileList(s_prjList, prj);
    pushProjectList();

    // load the project (and close the project file management)
    btnSelectClick();

    app().show_message(a7z + " has been imported.");
}

void btnImportClick()
{
    importProject();
    s_import.close();
}

void showImportForm()
{
    if (s_import.open()) return;
    activate([] {
        s_importList.items = defaultFirst(gCurDir + "\\share", "*.7z");
        s_importList.itemIndex = s_importList.items.empty() ? -1 : 0;
    });
    const auto &g = global<DlgImport>();
    g.set_rows(list_rows(s_importList.items));
    g.set_current(s_importList.itemIndex);
    s_import.run(g);
}

} // namespace

void initProjectDialogs()
{
    const auto &sel = global<DlgSelectProject>();
    sel.on_continue_project([] { s_select.post([] { s_select.close(); }); });
    sel.on_close([] { s_select.post([] { s_select.close(); }); });
    sel.on_new_or_load_project([] {
        s_select.post([] {
            s_newOrLoad = true;
            s_select.close();
        });
    });

    const auto &g = global<DlgProjects>();
    s_prjRows = std::make_shared<slint::VectorModel<ListRow>>();
    g.set_rows(s_prjRows);
    g.on_new_file([] { s_projects.post(btnNewClick); });
    g.on_rename_file([] { s_projects.post(btnRenameClick); });
    g.on_save_as_file([] { s_projects.post(btnSaveAsClick); });
    g.on_delete_file([] { s_projects.post(btnDeleteClick); });
    g.on_export_file([] { s_projects.post(btnExportClick); });
    g.on_import_file([] { s_projects.post(showImportForm); });
    g.on_open_folder([] { s_projects.post(btnOpenFolderClick); });
    g.on_select([] { s_projects.post(btnSelectClick); });
    g.on_cancel([] { s_projects.post([] { s_projects.close(); }); });
    // NOTE(port): the original form had no close button; the frame's one is the
    // Cancel button, which is disabled once a project has been deleted.
    g.on_close([] {
        s_projects.post([] {
            if (!s_prjDeleted) s_projects.close();
        });
    });

    const auto &imp = global<DlgImport>();
    imp.on_import([] { s_import.post(btnImportClick); });
    imp.on_cancel([] { s_import.post([] { s_import.close(); }); });
}

} // namespace dlg

void showSelectYourProject()
{
    using namespace dlg;
    if (s_select.open()) return;
    s_newOrLoad = false;
    s_select.run(global<DlgSelectProject>());
    if (s_newOrLoad) showProjectFileManagement();
}

void showProjectFileManagement()
{
    using namespace dlg;
    if (s_projects.open()) return;
    activate(projectsFormActivate);
    s_projects.run(global<DlgProjects>());
}

// The original's import form is only opened from the project file management,
// whose list it works with.
void showImportProject()
{
    using namespace dlg;
    if (!s_projects.open()) activate(projectsFormActivate);
    showImportForm();
}

} // namespace gc::ui
