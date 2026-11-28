# Porting notes (Delphi -> C++)

Source: `../sprite-analysis` (Delphi, Win32). Target: this folder, C++20, MSVC,
Win64. The Delphi program is the specification: **reproduce its behaviour**,
including the bytes of every file it writes. Do not redesign, "fix" or drop
behaviour. If the original is clearly buggy, keep the behaviour that matters and
leave a `// NOTE(port):` comment; if a literal port would crash or corrupt
memory, make it safe and say so in the comment.

## Layout

    core/       the program's logic. No Slint, no SDL.
    app/        main(), controllers, app/ui/*.slint
    platform/   SDL3 window hosting Slint
    tools/      gc-verify, a console driver comparing outputs with the Delphi program

## Foundation (read the headers)

| Delphi | C++ |
|---|---|
| `TBitmap` | `gc::Bitmap` (`bitmap.h`), real GDI DIB sections; use `dc()` for other GDI calls |
| `string` (1-based) | `std::string`, UTF-8, 0-based -- watch every index; `pos`/`copy_str` keep Delphi's 1-based meaning |
| `StrToInt`, `IntToStr`, `LowerCase`, `Pos`, `Copy` | `rtl.h` |
| `TStringList.CommaText` | `comma_text`, `to_comma_text` |
| `textfile` / `readln` / `writeln` | `LineReader`, `read_lines`, `write_lines` |
| `FileExists`, `CopyFile`, `TFileListBox`, ... | `rtl.h` |
| `ShowMessage`, `MessageDlg`, `Application.ProcessMessages`, wait window | `host()` (`host.h`), `gProgessStatus` |
| global variables of `analysis_u` | `globals.h`, same names without the `T` |
| main-form control values | `gMainControls` |

## Conventions

* Namespace `gc`. Class `TFoo` becomes `gc::Foo` in `core/foo.h/.cpp`; method and
  field names stay exactly as in Delphi.
* Global objects are values, not pointers: `gAdboardEncoder.draw()`. Delphi's
  `create`/`free` pairs disappear.
* Paths are built as the original did: `gCurDir + "\\engine\\..."`. `gCurDir`
  has no trailing backslash.
* `TColor`/COLORREF is 0x00BBGGRR. `TRGBTriple` is `RGBTRIPLE` (blue first).
* `pf24bit` scan lines are B,G,R.
* Delphi `Random(n)` returns 0..n-1; use `<random>`. `Randomize` is implied.
* Integer division `div`/`mod` truncate toward zero, as in C++. `trunc` ->
  static_cast<int>; `round` is banker's rounding (`std::nearbyint`).
* `for i := 0 to n - 1` does not run when n <= 0; mind unsigned types.
* Delphi `array[0..54, 0..41]` -> `[55][42]`.
* UI state a class needs from a form (`frmCrowdCreator.xxx`, `frmMain.xxx`) must
  not pull in any UI library: use `gMainControls`, `host()`, or a plain struct of
  control values declared in that module's header (members named like the Delphi
  controls) which the application fills and displays.

## Checking your code

    cmd.exe /c "src\\scripts\\check.cmd src\\core\\yourfile.cpp"

(from the repository root; compiles only, safe to run concurrently). Full build:
`src\build.cmd` (program and data in `build\`, intermediate files in
`build\obj\`). Source files are not all valid UTF-8 in `sprite-analysis`; read
them with `grep -a` / latin-1.

## User interface

Read `app/app.h` first (threading of Slint callbacks, modal dialogs, timers),
then `app/ui/widgets.slint`, `app/ui_util.h`, `app/controller.h`,
`app/dialogs.h`.

* Slint 1.17 (compiler and headers in `third_party/slint`). The program runs on
  its own SDL3 platform with the software renderer and a single window: dialogs
  are overlays (`ModalFrame`), never extra `Window`s. `PopupWindow`,
  `ContextMenuArea` and `MenuBar` work inside that window.
* Screen state goes to Slint through globals declared in `.slint` files. Globals
  must be exported from `app/ui/main.slint` to be visible in C++.
* Captions, defaults and enabled/visible rules follow the Delphi forms (`.dfm`);
  the look does not. Colours and sizes come from `ui/theme.slint`, icons from
  `ui/icons.slint`, shared controls (`SButton`, `Card`, `GList`, ...) from
  `ui/widgets.slint`. The window's design size is 1360x770 logical px.
* The main menu and popup menus are drawn by the program (`ui/main/menu.slint`;
  tool bar and status bar in `ui/main/chrome.slint`). A new command needs a menu
  entry there; function-key shortcuts are mapped in `main.cpp`.
* Check: `cmd.exe /c "src\\scripts\\check_ui.cmd <name> [root.slint] [cpp...]"`.
* Run: build with `src\build.cmd`, then drive it with the `GC_SCRIPT`
  environment variable described at the top of `app/app.cpp`, e.g.
  (from WSL) `GC_SCRIPT='wait 1500; shot C:\temp\a.bmp; quit' WSLENV=GC_SCRIPT ./graphicsComposer.exe`.
  Coordinates are logical pixels (screenshots are physical: this machine scales
  by 1.25).
