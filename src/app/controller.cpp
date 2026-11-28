// controller.cpp -- the main form (TfrmMain of analysis_u.pas): life cycle,
// menus, page control, tutorial, note and the screen state.
#include "controller_internal.h"

#include "adboard.h"
#include "adboard_ops.h"
#include "adboards_selector.h"
#include "amiga_palette.h"
#include "dialogs.h"
#include "pitch_encoder.h"
#include "pitch_ops.h"
#include "project.h"
#include "rtl.h"
#include "setup_loader.h"
#include "sprite_ops.h"
#include "sys_paths.h"
#include "ui_util.h"

#include <algorithm>
#include <cstring>

namespace gc::ui {

MainFormState gMain;

namespace {

// --- Lists --------------------------------------------------------------------

struct Row {
    std::vector<std::string> cells;
    bool backed = false;  // custom draw: light blue background
    bool operator==(const Row &) const = default;
};

// The rows last given to a list. Rows are updated in place where possible so
// that the list keeps its scroll position; `replace` gives the list a new model
// whenever anything changed (a TListBox that was cleared and refilled).
class Rows {
public:
    template <typename Setter>
    void show(std::vector<Row> rows, Setter set, bool replace = false)
    {
        if (m_model && rows == m_rows) return;
        if (m_model && !replace && rows.size() == m_rows.size()) {
            for (size_t i = 0; i < rows.size(); ++i)
                if (!(rows[i] == m_rows[i])) m_model->set_row_data(i, make(rows[i]));
            m_rows = std::move(rows);
            return;
        }
        m_rows = std::move(rows);
        m_model = std::make_shared<slint::VectorModel<ListRow>>();
        for (const Row &r : m_rows) m_model->push_back(make(r));
        set(m_model);
    }

private:
    static ListRow make(const Row &row)
    {
        ListRow r = list_row(row.cells);
        r.backed = row.backed;
        r.back = slint::Color::from_rgb_uint8(208, 232, 255);
        return r;
    }
    std::vector<Row> m_rows;
    std::shared_ptr<slint::VectorModel<ListRow>> m_model;
};

Rows s_defaultRows, s_setupRows, s_amigaSetupRows, s_layerRows;
Rows s_fileRows, s_amigaFileRows, s_plFileRows;
std::vector<bool> s_layoutChecks;
std::string s_title;
bool s_formLoaded = false;  // the setups and the project have been loaded

std::vector<Row> file_rows(const FileList &list)
{
    std::vector<Row> rows;
    for (const std::string &item : list.items) rows.push_back({{item}, false});
    return rows;
}

int clamped(int idx, size_t size)
{
    return idx >= 0 && idx < static_cast<int>(size) ? idx : -1;
}

void pushLists()
{
    const auto &s = app().ui().global<MainSprites>();
    const auto &p = app().ui().global<MainPitch>();

    std::vector<Row> rows;
    for (const SpriteSheetSetup &v : gSpriteSheetSetupDefault)
        rows.push_back({{int_to_str(v.startIdx), int_to_str(v.endIdx), int_to_str(v.count),
                         int_to_str(v.width), int_to_str(v.height), int_to_str(v.cols),
                         int_to_str(v.rows), v.folderName, v.fileName, v.selectedFile},
                        false});
    const size_t defaults = rows.size();
    s_defaultRows.show(std::move(rows), [&](const auto &m) { s.set_default_rows(m); });
    s.set_default_current(clamped(s.get_default_current(), defaults));

    rows.clear();
    for (const SpriteSheetSetup &v : gSpriteSheetSetup)
        rows.push_back({{v.folderName, v.fileName, v.selectedFile}, v.selectedFile != "default"});
    const size_t sheets = rows.size();
    s_setupRows.show(std::move(rows), [&](const auto &m) { s.set_setup_rows(m); });
    s.set_setup_current(clamped(gMainControls.lvwSpriteSheetSetup, sheets));

    rows.clear();
    for (const SpriteSheetSetupAmiga &v : gSpriteSheetSetupAmiga)
        rows.push_back({{v.folder, v.subFolder, v.selectedFile}, false});
    const size_t amiga = rows.size();
    s_amigaSetupRows.show(std::move(rows), [&](const auto &m) { s.set_amiga_setup_rows(m); });
    s.set_amiga_setup_current(clamped(gMainControls.lvwSpriteSheetSetupAmiga, amiga));

    // lvwPitchLayerSetupVirtual: the eight adboard layers are one row.
    rows.clear();
    const int pitch = std::clamp(gMainControls.cmbPitchNo, 0, MAX_PITCH - 1);
    const int count = std::min(gPitchLayerSetupCnt, MAX_PITCH_LAYER) - 7;
    for (int idx = 0; idx < count; ++idx) {
        Row row;
        if (idx == 6) {
            row.cells = {gPitchLayerSetup[pitch][idx].folder, "adboards", "-"};
        } else {
            const PitchLayerSetup &pls = gPitchLayerSetup[pitch][idx < 6 ? idx : idx + 7];
            row.cells = {pls.folder, pls.subFolder, pls.selectedFile};
            row.backed = pos("default", pls.selectedFile) == 0 &&
                         pos("blank", pls.selectedFile) == 0;
        }
        rows.push_back(std::move(row));
    }
    const size_t layers = rows.size();
    s_layerRows.show(std::move(rows), [&](const auto &m) { p.set_layer_rows(m); });
    p.set_layer_current(clamped(gMainControls.lvwPitchLayerSetupVirtual, layers));

    s_fileRows.show(file_rows(gMain.fileSSList), [&](const auto &m) { s.set_files(m); }, true);
    s.set_file_current(gMain.fileSSList.itemIndex);
    s.set_files_caption(str(gMain.panSpriteSheetFiles));
    s_amigaFileRows.show(file_rows(gMain.fileSSListAmiga),
                         [&](const auto &m) { s.set_amiga_files(m); }, true);
    s.set_amiga_file_current(gMain.fileSSListAmiga.itemIndex);
    s.set_amiga_files_caption(str(gMain.panSpriteSheetFilesAmiga));
    s_plFileRows.show(file_rows(gMain.filePLList), [&](const auto &m) { p.set_files(m); }, true);
    p.set_file_current(gMain.filePLList.itemIndex);
    p.set_files_caption(str(gMain.panPitchLayerFiles));
}

void pushMenu()
{
    const auto &m = app().ui().global<MainMenu>();
    const GlobalOptions &o = gGlobalOptions;
    m.set_open_folder_after(o.openFolderAfter == 1);
    m.set_gimp(o.programName == "gimp");
    m.set_usenti(o.programName == "usenti");
    m.set_photoshop(o.programName != "gimp" && o.programName != "usenti");
    m.set_spacing_on(o.gridSpacing == 1);
    m.set_spacing_off(o.gridSpacing != 1);
    m.set_snap_on(o.gridSnap == 1);
    m.set_snap_off(o.gridSnap != 1);
    m.set_monitor1(o.monitorID == 0);
    m.set_monitor2(o.monitorID != 0);
    m.set_maximize(o.maximizeWindow == 1);
    m.set_adjust_color_enabled(gMain.mnuAdjustColorEnabled);
}

// --- Tutorial -----------------------------------------------------------------

struct TutorialItem {
    int page1 = 0;
    int totPages = 0;
    int curPage = 1;
};

struct Tutorial {
    std::vector<TutorialItem> tutorials;
    int totPages = 0;
    int curTutorial = 0;

    void setInit(int pages)
    {
        tutorials.push_back({totPages + 1, pages, 1});
        totPages += pages;
    }
} gTutorial;

int s_curNote = 0;

enum class NoteEncoding { Ansi, Utf8, Utf16 };
NoteEncoding s_noteEncoding = NoteEncoding::Ansi;

// TStrings.Text: CR, LF or CR+LF end a line; a final line break adds none.
std::vector<std::string> split_lines(const std::string &text)
{
    std::vector<std::string> lines;
    std::string line;
    for (size_t i = 0; i < text.size(); ++i) {
        const char c = text[i];
        if (c == '\r' || c == '\n') {
            if (c == '\r' && i + 1 < text.size() && text[i + 1] == '\n') ++i;
            lines.push_back(line);
            line.clear();
        } else {
            line += c;
        }
    }
    if (!line.empty()) lines.push_back(line);
    return lines;
}

std::string note_file()
{
    return gCurDir + "\\notes\\" + int_to_str(s_curNote) + ".txt";
}

// --- Menu commands -------------------------------------------------------------

void setProgram(const char *name)
{
    gGlobalOptions.programName = name;
}

void mnuMonitorClick(int monitor)
{
    app().restore_window();
    gGlobalOptions.monitorID = monitor;
    app().center_on_monitor(monitor);
}

void mnuAboutClick()
{
    app().show_message(gGlobalOptions.appName + ": " + gGlobalOptions.appVer + "\n" + "\n" +
                       "  Programmed by starwindz (starwindz777@hotmail.com)\n" +
                       "  Graphic components created by Carling and Francescomanetti82\n" +
                       "  New adboards created by SrS, Francescomanetti82 and Insane\n" +
                       "  Speedball graphics created by DancingWolf\n" +
                       "  Production management by Playaveli");
}

void mnuSaveProjectFileClick()
{
    gProject.getFromUI();
    gProject.save();

    cProject.projectName = gProject.projectName;
    cProject.load();
}

// FormCloseQuery. Returns true when the program may end.
bool closeQuery()
{
    // NOTE(port): after a failed start-up there is nothing sensible to save.
    if (!s_formLoaded) return true;

    gProject.getFromUI();
    if (projectModified()) {
        if (app().confirm("Are you sure to save current project?")) gProject.save();
    }

    mnuCreateAndPublish();

    gPitchEncoder.close();
    gAdboardEncoder.getFromUI();
    gAdboardEncoder.close();
    gProject.saveLatestProjectName();
    gProject.close();
    sProject.close();
    cProject.close();
    noteSave();
    gGlobalOptions.getFromUI();
    gGlobalOptions.save();
    gRandomAdboardPool.close();
    gAdboardsSelectorOnPitch.close();
    for (auto &files : gLayerFiles) files.clear();
    return true;
}

bool menuCommand(const std::string &id)
{
    if (id == "mnu-project-management") {
        showProjectFileManagement();
    } else if (id == "mnu-save-project") {
        mnuSaveProjectFileClick();
    } else if (id == "mnu-random-pitch") {
        showRandomPitchGenerator();
        lvwPitchLayerSetupClick();
    } else if (id == "mnu-quit") {
        if (closeQuery()) app().quit();
    } else if (id == "mnu-open-folder-after") {
        gGlobalOptions.openFolderAfter = gGlobalOptions.openFolderAfter == 1 ? 0 : 1;
        gGlobalOptions.getFromUI();
    } else if (id == "mnu-gimp") {
        setProgram("gimp");
    } else if (id == "mnu-usenti") {
        setProgram("usenti");
    } else if (id == "mnu-photoshop") {
        setProgram("photoshop");
    } else if (id == "mnu-grid-spacing-on" || id == "mnu-grid-spacing-off") {
        gGlobalOptions.gridSpacing = id == "mnu-grid-spacing-on" ? 1 : 0;
        gGlobalOptions.getFromUI();
    } else if (id == "mnu-grid-snap-on" || id == "mnu-grid-snap-off") {
        gGlobalOptions.gridSnap = id == "mnu-grid-snap-on" ? 1 : 0;
        gGlobalOptions.getFromUI();
    } else if (id == "mnu-monitor-1") {
        mnuMonitorClick(0);
    } else if (id == "mnu-monitor-2") {
        mnuMonitorClick(1);
    } else if (id == "mnu-maximize") {
        gGlobalOptions.maximizeWindow = gGlobalOptions.maximizeWindow == 1 ? 0 : 1;
    } else if (id == "mnu-adjust-color") {
        showSetShadowColor();
    } else if (id == "mnu-adjust-color-all") {
        // (despite its text it adjusts the current component only)
        if (app().confirm("Are you sure to adjust shadow color of all components to background?"))
            btnAdjustColorClick();
    } else if (id == "mnu-publish") {
        mnuCreateAndPublish();
    } else if (id == "mnu-open-output") {
        if (gGlobalOptions.editMode == 0)
            openOutputFolder();
        else
            openOutputFolderAmiga();
    } else if (id == "mnu-about") {
        mnuAboutClick();
    } else if (id.rfind("tutorial-", 0) == 0) {
        if (id == "tutorial-left") {
            tutorialMove(-1);
        } else if (id == "tutorial-right") {
            tutorialMove(1);
        } else {
            const int n = str_to_int(id.substr(9));
            tutorialShow(n);
            gMain.pagePitchesPreview = tabTutorial;
            // The pitch component pages also select their component.
            if (n >= 4 && n <= 20) selectComponent(n - 4);
        }
    } else {
        return false;
    }
    return true;
}

void onCommand(const std::string &id)
{
    if (!menuCommand(id) && !spriteCommand(id)) pitchCommand(id);
}

void onCombo(const std::string &id, int index)
{
    if (id == "tab") {
        setPageMain(index);
    } else if (id == "preview-tab") {
        gMain.pagePitchesPreview = index;
    } else if (id == "sheet-scale") {
        spriteScaleClick(false);
    } else if (id == "amiga-sheet-scale") {
        spriteScaleClick(true);
    } else {
        pitchCombo(id, index);
    }
}

} // namespace

// --- Shared ---------------------------------------------------------------------

void mainCommand(std::function<void()> handler)
{
    app().post([handler = std::move(handler)] {
        if (gMain.busy || app().in_modal()) {
            pushState();  // undo what the control showed by itself
            return;
        }
        MainBusy busy;
        try {
            handler();
        } catch (...) {
            pushState();
            throw;
        }
        pushState();
    });
}

void pushState()
{
    const auto &st = app().ui().global<MainState>();
    st.set_caption(str(gMainControls.caption.empty() ? "SWOS Graphics Composer"
                                                     : gMainControls.caption));
    if (s_title != gMainControls.caption && !gMainControls.caption.empty()) {
        s_title = gMainControls.caption;
        app().set_window_title(s_title);
    }
    st.set_developers(gMain.developers);
    st.set_edit_mode(gGlobalOptions.editMode);
    st.set_tab(gMain.pageMain);
    st.set_preview_tab(gMain.pagePitchesPreview);
    st.set_pitch_tabs_visible(gMain.virtualTabsVisible);
    st.set_pitch_no(gMainControls.cmbPitchNo);

    pushMenu();
    pushLists();

    const auto &p = app().ui().global<MainPitch>();
    p.set_revolving(gMainControls.chkEnableRevolvingAdboards);
    p.set_corner_flags(gMainControls.chkEnableCornerFlags);
    p.set_improved_palette(gMainControls.chkImprovedPitchPalette);
    p.set_run_swos(gMainControls.chkRunSWOS);
    p.set_common_enabled(gGlobalOptions.editMode == 0);  // setUserInterface
    p.set_setup_enabled(gMain.btnRevAdsSetupEnabled);
    p.set_buttons_enabled(gMain.plButtonsEnabled);
    p.set_layout_visible(gMain.panHideFilePLList);
    p.set_layout_enabled(gMain.layoutEnabled);

    const AdboardsLayoutForm &f = gAdboardsLayoutForm;
    const std::vector<bool> checks{f.chkAdboardsNormal,       f.chkAdboardsTop,
                                   f.chkAdboardsLeftTop,      f.chkAdboardsRightTop,
                                   f.chkAdboardsLeftBottom,   f.chkAdboardsRightBottom,
                                   f.chkAdboardsBottom,       f.chkAdboardsBottom2};
    if (checks != s_layoutChecks) {
        s_layoutChecks = checks;
        auto model = std::make_shared<slint::VectorModel<bool>>();
        for (bool v : checks) model->push_back(v);
        p.set_layout_checks(model);
    }

    p.set_pitch_type(gPitchOpsControls.cmbPreviewPitchType);
    p.set_max_tiles(str(gMainControls.panMaxTiles));
    p.set_amiga_max_tiles(str(gMainControls.panMaxTilesAmiga));
}

void pushPitchImages()
{
    const auto &p = app().ui().global<MainPitch>();
    p.set_layer_image(to_image(gPitchViews.imgLayerPreview));
    p.set_pitch_image(to_image(gPitchViews.imgPitchPreview));
    p.set_amiga_image(to_image(gPitchViews.imgPitchPreviewAmiga));
}

void pushCursor()
{
    const auto &p = app().ui().global<MainPitch>();
    const ShapeCursor &c = gAdboardsSelectorOnPitch.shapeCursor;
    p.set_cursor_visible(c.Visible);
    p.set_cursor_x(static_cast<float>(c.Left));
    p.set_cursor_y(static_cast<float>(c.Top));
    p.set_cursor_width(static_cast<float>(c.Width));
    p.set_cursor_height(static_cast<float>(c.Height));
    p.set_cursor_color(slint::Color::from_rgb_uint8(GetRValue(c.PenColor), GetGValue(c.PenColor),
                                                    GetBValue(c.PenColor)));
    p.set_cursor_hint(str(replace_all(c.Hint, "\r\n", "\n")));
}

void focusList(int target)
{
    // Never take the focus away from a dialog.
    if (app().in_modal()) return;
    const auto &st = app().ui().global<MainState>();
    st.set_focus_target(target);
    st.set_focus_tick(st.get_focus_tick() + 1);
}

void setPageMain(int page)
{
    gMain.pageMain = page;
    // tabSpritesShow / tabPitchesShow (the other pages leave the selector as it is)
    if (page == tabSprites) gMain.virtualTabsVisible = false;
    if (page == tabPitches) gMain.virtualTabsVisible = true;
}

// initImageScaleFactorCombobox: "0.6X", "0.8X", ... "5.0X"
float getScaleFactor(int comboIndex)
{
    return static_cast<float>(6 + 2 * std::clamp(comboIndex, 0, 22)) / 10.0f;
}

// --- Tutorial ---------------------------------------------------------------------

void tutorialInit()
{
    gTutorial = {};
    // Introduction, user interface
    for (int i = 0; i < 4; ++i) gTutorial.setInit(1);
    // Pitch component creation: pattern-1 .. goal-net, crowd, staffs .. shadow
    for (int i = 0; i < 11; ++i) gTutorial.setInit(1);
    gTutorial.setInit(3);
    for (int i = 0; i < 5; ++i) gTutorial.setInit(1);
    // Component pixel editing
    gTutorial.setInit(1);
    gTutorial.setInit(1);
}

void tutorialShow(int cur)
{
    if (cur < 0 || cur >= static_cast<int>(gTutorial.tutorials.size())) return;
    const TutorialItem &t = gTutorial.tutorials[cur];
    const auto &p = app().ui().global<MainPitch>();
    p.set_tutorial_buttons(t.totPages != 1);

    gTutorial.curTutorial = cur;
    p.set_tutorial_info(str(int_to_str(t.curPage) + " of " + int_to_str(t.totPages)));

    const std::string fn = gCurDir + "\\manual\\tutorial\\slide" +
                           int_to_str(t.page1 + t.curPage - 1) + ".png";
    if (!file_exists(fn)) throw Error("Cannot open file \"" + fn + "\"");
    p.set_tutorial_image(slint::Image::load_from_path(str(fn)));
}

void tutorialMove(int direction)
{
    TutorialItem &t = gTutorial.tutorials.at(static_cast<size_t>(gTutorial.curTutorial));
    t.curPage += direction;
    if (t.curPage < 1) t.curPage = t.totPages;
    if (t.curPage > t.totPages) t.curPage = 1;
    tutorialShow(gTutorial.curTutorial);
}

// --- Note -----------------------------------------------------------------------

// TStrings.LoadFromFile recognises a byte order mark, and SaveToFile then
// writes the same encoding; without one the file is in the ANSI code page.
void noteLoad()
{
    std::string text;
    s_noteEncoding = NoteEncoding::Ansi;
    if (file_exists(note_file())) {
        const std::vector<uint8_t> raw = read_bytes(note_file());
        const std::string bytes(raw.begin(), raw.end());
        std::string decoded;
        if (bytes.rfind("\xFF\xFE", 0) == 0) {
            s_noteEncoding = NoteEncoding::Utf16;
            std::wstring wide((bytes.size() - 2) / 2, L'\0');
            std::memcpy(wide.data(), bytes.data() + 2, wide.size() * 2);
            decoded = narrow(wide);
        } else if (bytes.rfind("\xEF\xBB\xBF", 0) == 0) {
            s_noteEncoding = NoteEncoding::Utf8;
            decoded = bytes.substr(3);
        } else {
            decoded = from_ansi(bytes);
        }
        for (const std::string &line : split_lines(decoded)) text += line + "\n";
    }
    app().ui().global<MainPitch>().set_note(str(text));
}

void noteSave()
{
    // TStrings.SaveToFile: every line of the memo, each ended by a line break.
    std::string text;
    for (const std::string &line : split_lines(str(app().ui().global<MainPitch>().get_note())))
        text += line + "\r\n";

    std::string bytes;
    if (s_noteEncoding == NoteEncoding::Utf16) {
        const std::wstring wide = widen(text);
        bytes = "\xFF\xFE";
        bytes.append(reinterpret_cast<const char *>(wide.data()), wide.size() * 2);
    } else if (s_noteEncoding == NoteEncoding::Utf8) {
        bytes = "\xEF\xBB\xBF" + text;
    } else {
        bytes = to_ansi(text);
    }
    write_bytes(note_file(), bytes.data(), bytes.size());
}

void noteSetCurrent(int idx) { s_curNote = idx; }

// --- Public (controller.h) -----------------------------------------------------

FileList &fileSSList() { return gMain.fileSSList; }
FileList &fileSSListAmiga() { return gMain.fileSSListAmiga; }
FileList &filePLList() { return gMain.filePLList; }
void refreshFileLists() { pushState(); }
void showPitchesTab()
{
    setPageMain(tabPitches);
    pushState();
}

void refreshPreviews()
{
    pushPitchImages();
    pushSpriteImages();
    app().ui().global<MainPitch>().set_layout_image(to_image(gAdboardsLayoutForm.imgLayout));
    pushCursor();
    pushState();
}

bool checkValidName(const std::string &s)
{
    const std::string name = lower_case(trim(s));
    if (name.empty()) return false;
    return pos(".", name) == 0 && pos("[", name) == 0 && pos("]", name) == 0;
}

void searchAndSelectFileList(FileList &list, const std::string &item)
{
    for (size_t i = 0; i < list.items.size(); ++i) {
        if (list.items[i] == item) {
            list.itemIndex = static_cast<int>(i);
            break;
        }
    }
    if (&list == &gMain.fileSSList || &list == &gMain.fileSSListAmiga ||
        &list == &gMain.filePLList)
        pushState();
}

// --- Life cycle -------------------------------------------------------------------

void initController()
{
    const auto &actions = app().ui().global<MainActions>();
    actions.on_command([](const slint::SharedString &id) {
        // F9 is also the generator dialogs' Generate shortcut (see dialogs.h).
        if (str(id) == "mnu-random-pitch" && app().in_modal()) {
            dialogShortcutF9();
            return;
        }
        mainCommand([id = str(id)] { onCommand(id); });
    });
    actions.on_combo([](const slint::SharedString &id, int index) {
        mainCommand([id = str(id), index] { onCombo(id, index); });
    });
    actions.on_list_clicked([](int list, int row) {
        mainCommand([list, row] {
            if (list >= 5)
                pitchListClicked(list, row);
            else
                spriteListClicked(list, row);
        });
    });
    actions.on_list_moved([](int list, int row) {
        mainCommand([list, row] {
            if (list >= 5)
                pitchListMoved(list, row);
            else
                spriteListMoved(list, row);
        });
    });
    actions.on_list_double_clicked([](int list, int row) {
        mainCommand([list, row] {
            if (list == 0) {
                spriteListMoved(list, row);
                spriteCommand("create-sheet");
            }
        });
    });
    actions.on_wheel([](int view, float delta) {
        mainCommand([view, delta] {
            if (view == 0)
                spriteWheel(delta);
            else
                pitchWheel(view, delta);
        });
    });
    initPitchCallbacks();

    app().hooks.update_pitch_layer_item = [](int) { pushState(); };
    app().hooks.restore_adboards = [](int idx) { restoreAdboards(idx); };
    app().hooks.pitch_layer_click = [] { lvwPitchLayerSetupClick(); };
    app().hooks.pitch_layer_exit = [] { lvwPitchLayerSetupExit(); };
    app().hooks.pitch_layer_virtual_exit = [] { lvwPitchLayerSetupExit(); };
    // lvwSpriteSheetSetupExit only draws the frame the list shows by itself.
    app().hooks.sprite_sheet_exit = [] { pushState(); };
    app().hooks.repaint_pitch_preview = [] { pushPitchImages(); };
    app().hooks.main_controls_changed = [] { pushState(); };
    app().hooks.enable_revolving_adboards_clicked = [] {
        // Setting "Improve pitch palette" reloaded the palettes in the original.
        if (gProgramStarted) gPaletteChanger.load();
        chkEnableRevolvingAdboardsClick();
        gMain.btnRevAdsSetupEnabled = gMainControls.chkEnableRevolvingAdboards;
        pushState();
    };

    // timAnimation (revolving adboards)
    app().add_timer(gRevAdboardsAnimation.timAnimationInterval, [] {
        if (!gProgramStarted || !gRevAdboardsAnimation.timAnimationEnabled) return;
        if (gPitchEncoder.bmpRender.empty()) return;
        timAnimationTimer();
        gPitchViews.imgPitchPreview = gPitchEncoder.bmpRender;
        app().ui().global<MainPitch>().set_pitch_image(to_image(gPitchViews.imgPitchPreview));
    });
    // timPitchPreview (the colour of the component cursor)
    app().add_timer(gAdboardsSelectorOnPitch.timer.Interval, [] {
        if (!gAdboardsSelectorOnPitch.timer.Enabled) return;
        gAdboardsSelectorOnPitch.animateCursor();
        pushCursor();
    });
}

void formCreate()
{
    MainBusy busy;

    gEnableShowAdboardsLayout = true;
    gEnableAdboardCheckBoxClicked = true;

    // The list views start without a selection.
    gMainControls.lvwSpriteSheetSetup = -1;
    gMainControls.lvwSpriteSheetSetupAmiga = -1;
    gMainControls.lvwPitchLayerSetup = -1;
    gMainControls.lvwPitchLayerSetupVirtual = -1;
    // The designed state of the controls
    gMainControls.cmbPitchNo = 0;
    gMainControls.cmbShadowColor = 1;
    gMainControls.chkEnableRevolvingAdboards = true;
    gMainControls.chkEnableCornerFlags = true;
    gMainControls.chkImprovedPitchPalette = true;

    initSpriteEncoder();

    gPitchEncoder.init();
    gPitchEncoder.clear();

    gAdboardEncoder.init();

    gProject.alloc();
    sProject.alloc();
    cProject.alloc();

    tutorialInit();
    noteSetCurrent(0);
    noteLoad();

    gGlobalOptions.load();
    gGlobalOptions.putToUI();

    gAmigaPaletteConverter.loadPalette();

    selectPitchTab(0);

    gProgramStarted = false;
    gBmpCreation = false;
    gAdjustObjectShadowColor = false;

    gAdboardsSelectorOnPitch.init();

    DEFAULT_PROJECT_PROTECTED = true;

    gMain.developers = file_exists(gCurDir + "\\developers.key");

    syncSelectorInputs();
    gMain.pagePitchesPreview = tabPitchPreview;
    pushState();
}

namespace {

void setUserInterface()
{
    // The page visibility and the "Common" check boxes follow gGlobalOptions
    // (pushState). A page that disappeared cannot stay active.
    if (gGlobalOptions.editMode == 0 && gMain.pageMain == tabSpritesAmiga)
        setPageMain(tabPitches);
    if (gGlobalOptions.editMode != 0 && gMain.pageMain == tabSprites) setPageMain(tabPitches);
    gMain.pagePitchesPreview = gGlobalOptions.editMode == 0 ? tabPitchPreview
                                                            : tabPitchPreviewAmiga;
}

void loadProject()
{
    gProject.loadLatestProjectName();
    gProject.load();

    cProject.projectName = gProject.projectName;
    cProject.load();

    gProject.putToUI();
    gPaletteChanger.load();

    setUserInterface();

    setPageMain(tabSprites);
    gMainControls.lvwSpriteSheetSetup = 0;
    lvwSpriteSheetSetupClick();

    setPageMain(tabSpritesAmiga);
    gMainControls.lvwSpriteSheetSetupAmiga = 0;
    lvwSpriteSheetSetupAmigaClick();

    setPageMain(tabPitches);
    gMainControls.lvwPitchLayerSetup = 0;
    gMainControls.lvwPitchLayerSetupVirtual = 0;
    lvwPitchLayerSetupClick();

    activateRevAdboardsAnimation(gProject.enableRevolvingAdboards == 1);

    syncSelectorInputs();
    gAdboardsSelectorOnPitch.setup(0, gMainControls.cmbPitchNo);
}

// timMain: runs once, after the main form is up.
void timMainTimer()
{
    MainBusy busy;
    gRandomAdboardPool.init();
    lvwPitchLayerSetupExit();
    showSelectYourProject();
    pushState();
}

} // namespace

void formActivate()
{
    if (gProgramStarted) return;
    MainBusy busy;

    app().center_on_monitor(gGlobalOptions.monitorID);
    if (gGlobalOptions.maximizeWindow == 1) app().maximize_window();

    loadSpriteSheetSetup();
    loadSpriteSheetSetupAmiga();
    loadPitchLayerSetup();

    for (auto &files : gLayerFiles) files.clear();

    pushState();

    loadProject();

    gProgramStarted = true;
    s_formLoaded = true;
    pushState();

    // timMain, interval 50 ms, disabled by its first tick
    static int timMain = -1;
    timMain = app().add_timer(50, [] {
        app().enable_timer(timMain, false);
        app().post(timMainTimer);
    });
}

bool formCloseQuery()
{
    if (gMain.busy) return false;
    MainBusy busy;
    return closeQuery();
}

} // namespace gc::ui
