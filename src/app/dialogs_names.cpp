// dialogs_names.cpp -- the "new", "rename" and "save as" forms of project files,
// sprite sheets (PC and Amiga) and pitch components.
#include "dialogs_internal.h"

#include "adboard_ops.h"
#include "controller.h"
#include "project.h"
#include "rtl.h"

#include <functional>
#include <string>

namespace gc::ui {

namespace dlg {
namespace {

Modal s_name;

struct NameForm {
    std::string title;
    std::string groupCaption;
    bool twoFields = false;
    std::string nameFrom;
    std::string nameTo = "noname-1";  // the .dfm text of the "new" forms
    // btnOKClick without its Close; false keeps the dialog open.
    std::function<bool(const std::string &)> ok;
    // FormCloseQuery of the new_pl form leaves gDlgRetStatus alone.
    bool closeSetsStatus = true;
};

NameForm s_form;

// FormCloseQuery: it also runs after OK, so callers find an empty gDlgRetValue
// and (except after new_pl) the status 'Cancel'.
void nameFormCloseQuery()
{
    gDlgRetValue.clear();
    if (s_form.closeSetsStatus) gDlgRetStatus = "Cancel";
}

void btnCancelClick()
{
    gDlgRetValue.clear();
    gDlgRetStatus = "Cancel";
    nameFormCloseQuery();
    s_name.close();
}

void runNameForm(NameForm form)
{
    if (s_name.open()) return;
    s_form = std::move(form);
    const auto &g = global<DlgName>();
    g.set_title(str(s_form.title));
    g.set_group_caption(str(s_form.groupCaption));
    g.set_two_fields(s_form.twoFields);
    g.set_name_from(str(s_form.nameFrom));
    g.set_name_to(str(s_form.nameTo));
    s_name.run(g);
}

// The start every btnOKClick shares.
bool acceptName(const std::string &name, const char *invalid)
{
    if (!checkValidName(name)) {
        app().show_message(invalid);
        return false;
    }
    gDlgRetValue = trim(name);
    gDlgRetStatus = "OK";
    return true;
}

// The check before a copy: different names, and the user agrees to overwrite.
bool targetAccepted(const std::string &src, const std::string &tar)
{
    if (trim(src) == trim(tar)) {
        app().show_message("File names are same. Please enter another name.");
        return false;
    }
    if (file_exists(tar) && !app().confirm("File already exists. Are you sure to continue?"))
        return false;
    return true;
}

// Whether two paths name the same file on a Windows file system.
bool sameFileName(const std::string &a, const std::string &b)
{
    return CompareStringOrdinal(widen(a).c_str(), -1, widen(b).c_str(), -1, TRUE) == CSTR_EQUAL;
}

// The copy half of a rename. Returns whether the source still has to be deleted.
// NOTE(port): the original deleted the source even when the copy had failed (the
// new name differs only in case, or holds characters a file name cannot have),
// which lost the file. A change of case renames the file, and a failed copy
// stops here with an error.
bool copyForRename(const std::string &src, const std::string &tar)
{
    if (sameFileName(src, tar)) {
        if (!rename_file(src, tar)) throw Error("Cannot rename file \"" + src + "\"");
        return false;
    }
    if (!copy_file(src, tar, false)) throw Error("Cannot create file \"" + tar + "\"");
    return true;
}

// copy(itm, len + 2, length(itm) - (len + 2) - 3): "header-NAME.bmp" -> "NAME"
std::string stripHeaderAndExt(const std::string &itm, const std::string &header)
{
    const int len = static_cast<int>(header.size());
    return copy_str(itm, len + 2, static_cast<int>(itm.size()) - (len + 2) - 3);
}

const std::string &selectedItem(const FileList &list)
{
    if (list.itemIndex < 0 || list.itemIndex >= static_cast<int>(list.items.size()))
        throw Error("List index out of bounds (" + int_to_str(list.itemIndex) + ")");
    return list.items[static_cast<size_t>(list.itemIndex)];
}

// getUncoloredName: "name [color]" -> "name"
std::string uncoloredName(const std::string &a)
{
    const int p = pos("[", a);
    return p > 0 ? copy_str(a, 1, p - 2) : a;
}

enum class Mode { New, Rename, SaveAs };

// --- Sprite sheets and pitch components --------------------------------------

// Where one of these nine forms works.
struct FileSet {
    std::string folder;  // ...\<sub folder>
    std::string name;    // the common prefix of the files ("<name>-xxx.bmp")
};

FileSet spriteSheetSet()
{
    const SpriteSheetSetup &s = gCurrentSpriteSheetSetup;
    return {gCurDir + "\\engine\\sprite-sheet\\" + s.folderName + "\\" + s.fileName, s.fileName};
}

FileSet spriteSheetSetAmiga()
{
    const SpriteSheetSetupAmiga &s = gCurrentSpriteSheetSetupAmiga;
    return {gCurDir + "\\engine\\sprite-sheet-amiga\\" + s.folder + "\\" + s.subFolder,
            s.subFolder};
}

FileSet pitchLayerSet()
{
    const PitchLayerSetup &s = gCurrentPitchLayerSetup;
    return {gCurDir + "\\engine\\component\\" + s.folder + "\\" + s.subFolder, s.subFolder};
}

// The file copy of btnOKClick. `source` is the selected file (rename, save as).
bool copyLayerFile(Mode mode, const FileSet &set, const std::string &source)
{
    const std::string header = set.folder + "\\";
    const std::string src =
        header + (mode == Mode::New ? set.name + "-default.bmp" : source);
    const std::string tar = header + set.name + "-" + gDlgRetValue + ".bmp";
    if (!targetAccepted(src, tar)) return false;

    if (mode == Mode::Rename) {
        if (copyForRename(src, tar)) delete_file(src);
    } else {
        copy_file(src, tar, false);
    }
    return true;
}

const char *spriteTitle(Mode mode)
{
    return mode == Mode::New ? "New Sprite Sheet"
         : mode == Mode::Rename ? "Rename Sprite Sheet" : "Save as Sprite Sheet";
}

const char *layerTitle(Mode mode)
{
    return mode == Mode::New ? "New Pitch Component"
         : mode == Mode::Rename ? "Rename Pitch Component" : "Save as Pitch Component";
}

void showSpriteSheetForm(Mode mode)
{
    if (s_name.open()) return;
    NameForm f;
    f.title = spriteTitle(mode);
    f.twoFields = mode != Mode::New;
    activate([&] {
        const FileSet set = spriteSheetSet();
        f.groupCaption = " " + set.name + "- ";
        if (mode != Mode::New) {
            const std::string itm = set.name + "-" + selectedItem(fileSSList()) + ".bmp";
            f.nameFrom = f.nameTo = stripHeaderAndExt(itm, set.name);
        }
    });
    f.ok = [mode](const std::string &name) {
        if (!acceptName(name, "Invalid sprite sheet name")) return false;

        const FileSet set = spriteSheetSet();
        const std::string source = set.name + "-" + selectedItem(fileSSList()) + ".bmp";
        if (!copyLayerFile(mode, set, source)) return false;

        setSpriteSheetFileList(gCurrentSpriteSheetSetup);
        searchAndSelectFileList(fileSSList(), gDlgRetValue);
        refreshFileLists();
        fileSSListClick();
        return true;
    };
    runNameForm(std::move(f));
}

void showSpriteSheetFormAmiga(Mode mode)
{
    if (s_name.open()) return;
    NameForm f;
    f.title = spriteTitle(mode);  // the Amiga forms have the same captions
    f.twoFields = mode != Mode::New;
    activate([&] {
        const FileSet set = spriteSheetSetAmiga();
        f.groupCaption = " " + set.name + "- ";
        if (mode != Mode::New)
            f.nameFrom = f.nameTo = stripHeaderAndExt(selectedItem(fileSSListAmiga()), set.name);
    });
    f.ok = [mode](const std::string &name) {
        if (!acceptName(name, "Invalid sprite sheet name")) return false;

        const FileSet set = spriteSheetSetAmiga();
        const std::string source = selectedItem(fileSSListAmiga());
        if (!copyLayerFile(mode, set, source)) return false;

        setSpriteSheetFileListAmiga(gCurrentSpriteSheetSetupAmiga);
        searchAndSelectFileList(fileSSListAmiga(), set.name + "-" + gDlgRetValue + ".bmp");
        refreshFileLists();
        fileSSListAmigaClick();
        return true;
    };
    runNameForm(std::move(f));
}

void showPitchLayerForm(Mode mode)
{
    if (s_name.open()) return;
    NameForm f;
    f.title = layerTitle(mode);
    f.twoFields = mode != Mode::New;
    f.closeSetsStatus = mode != Mode::New;
    activate([&] {
        const FileSet set = pitchLayerSet();
        f.groupCaption = " " + set.name + "- ";
        if (mode != Mode::New) {
            const std::string itm =
                set.name + "-" + uncoloredName(selectedItem(filePLList())) + ".bmp";
            f.nameFrom = f.nameTo = stripHeaderAndExt(itm, set.name);
        }
    });
    f.ok = [mode](const std::string &name) {
        if (!acceptName(name, "Invalid pitch component name")) return false;

        const FileSet set = pitchLayerSet();
        const std::string source = set.name + "-" + selectedItem(filePLList()) + ".bmp";
        if (!copyLayerFile(mode, set, source)) return false;

        setPitchLayerFileList(gCurrentPitchLayerSetup);
        searchAndSelectFileList(filePLList(), gDlgRetValue);
        refreshFileLists();
        filePLListClick();
        return true;
    };
    runNameForm(std::move(f));
}

} // namespace

// --- Project files -----------------------------------------------------------
// `selected` is the file selected in the project file management ("name.prj");
// listChanged(file) refreshes its list and selects the file.

void showNewProjectFile(const std::function<void(const std::string &)> &listChanged)
{
    NameForm f;
    f.title = "New Project File";
    f.ok = [listChanged](const std::string &name) {
        if (!acceptName(name, "Invalid project name")) return false;

        const std::string header = gCurDir + "\\project\\";
        const std::string src = header + "default.prj";
        const std::string tar = header + gDlgRetValue + ".prj";
        if (!targetAccepted(src, tar)) return false;

        gProject.setProjectName("default");
        gProject.init();
        gProject.save();

        copy_file(src, tar, false);
        syncAdboardLayerFiles(gDlgRetValue);

        listChanged(gDlgRetValue + ".prj");
        return true;
    };
    runNameForm(std::move(f));
}

void showRenameProjectFile(const std::string &selected,
                           const std::function<void(const std::string &)> &listChanged)
{
    NameForm f;
    f.title = "Rename Project File";
    f.twoFields = true;
    f.nameFrom = f.nameTo = change_file_ext(selected, "");
    f.ok = [selected, listChanged](const std::string &name) {
        if (!acceptName(name, "Invalid project name")) return false;

        const std::string header = gCurDir + "\\project\\";
        const std::string src = header + selected;
        const std::string tar = header + gDlgRetValue + ".prj";
        if (!targetAccepted(src, tar)) return false;

        gProject.getFromUI();
        gProject.save();
        // NOTE(port): after a change of case only, the old and the new name are
        // the same files, so nothing may be deleted.
        const bool deleteSource = copyForRename(src, tar);
        syncAdboardLayerFiles(gDlgRetValue);
        if (deleteSource) {
            deleteAdboardLayerFiles(copy_str(selected, 1, pos(".prj", selected) - 1));
            delete_file(src);
        }

        listChanged(gDlgRetValue + ".prj");
        return true;
    };
    runNameForm(std::move(f));
}

void showSaveAsProjectFile(const std::string &selected,
                           const std::function<void(const std::string &)> &listChanged)
{
    NameForm f;
    f.title = "Save as Project File";
    f.twoFields = true;
    f.nameFrom = f.nameTo = change_file_ext(selected, "");
    f.ok = [selected, listChanged](const std::string &name) {
        if (!acceptName(name, "Invalid project name")) return false;

        const std::string header = gCurDir + "\\project\\";
        const std::string src = header + selected;
        const std::string tar = header + gDlgRetValue + ".prj";
        if (!targetAccepted(src, tar)) return false;

        // preserve the original file, save the current project, copy the actual
        // file, then recover the original one
        const std::string tmp = header + "project.tmp";
        copy_file(src, tmp, false);

        gProject.getFromUI();
        gProject.save();

        copy_file(src, tar, false);

        copy_file(tmp, src, false);
        syncAdboardLayerFiles(gDlgRetValue);

        delete_file(tmp);

        listChanged(gDlgRetValue + ".prj");
        return true;
    };
    runNameForm(std::move(f));
}

void initNameDialogs()
{
    const auto &g = global<DlgName>();
    g.on_ok([] {
        s_name.post([] {
            if (s_form.ok(str(global<DlgName>().get_name_to()))) {
                nameFormCloseQuery();
                s_name.close();
            }
        });
    });
    g.on_cancel([] { s_name.post(btnCancelClick); });
    // NOTE(port): the original forms had no close button; the frame's one cancels.
    g.on_close([] { s_name.post(btnCancelClick); });
}

} // namespace dlg

void showNewSpriteSheet() { dlg::showSpriteSheetForm(dlg::Mode::New); }
void showRenameSpriteSheet() { dlg::showSpriteSheetForm(dlg::Mode::Rename); }
void showSaveAsSpriteSheet() { dlg::showSpriteSheetForm(dlg::Mode::SaveAs); }
void showNewSpriteSheetAmiga() { dlg::showSpriteSheetFormAmiga(dlg::Mode::New); }
void showRenameSpriteSheetAmiga() { dlg::showSpriteSheetFormAmiga(dlg::Mode::Rename); }
void showSaveAsSpriteSheetAmiga() { dlg::showSpriteSheetFormAmiga(dlg::Mode::SaveAs); }
void showNewPitchLayer() { dlg::showPitchLayerForm(dlg::Mode::New); }
void showRenamePitchLayer() { dlg::showPitchLayerForm(dlg::Mode::Rename); }
void showSaveAsPitchLayer() { dlg::showPitchLayerForm(dlg::Mode::SaveAs); }

} // namespace gc::ui
