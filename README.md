# SWOS Graphics Composer

**SWOS Graphics Composer** is a Windows graphics authoring and packaging tool for **Sensible World of Soccer (SWOS)**. It lets you design, preview, and export custom pitches and sprite sheets for SWOS (PC / SWOS 2020 and Amiga) without manually hex-editing or encoding game data files.

![SWOS Graphics Composer](screenshots/main.png)

## Features

- **Layer-Based Pitch Composition**: Build custom pitches (Pitch 1–5 and Training Pitch) by combining modular layers—grass patterns, pitch lines, outer borders, adboards (including revolving adboards), benches, coaching lines, staffs, goal nets, crowds, stadium roofs, additional overlays, and shadows.
- **Live Preview & Tile Verification**: Preview individual components or the full assembled pitch across zoom scales and pitch types, inspect tile counts and limits, and adjust shadow colors.
- **Built-in Generators**: Includes a **Crowd Creator** for assembling stadium stands and a **Random Pitch Generator** for quickly creating pitch variations.
- **Sprite Sheet Management**: Manage, convert, and encode PC and Amiga sprite sheets into SWOS `.dat` sprite files.
- **External Pixel Editor Integration**: Open pitch components and sprite sheets directly in GIMP, Usenti, or Photoshop and refresh changes back into the preview.
- **Project & Publishing Workflow**: Organize graphics in `.prj` projects with import/export support, and build/publish finished `.dat` / `.blk` assets directly to your SWOS or DLC folder.

## Introduction Video

[![Watch the SWOS Graphics Composer introduction video](https://img.youtube.com/vi/CbLCTjTtr1o/hqdefault.jpg)](https://youtu.be/CbLCTjTtr1o)

Watch the introduction video on YouTube: https://youtu.be/CbLCTjTtr1o

## Repository Structure

- `src/` — C++20 / Slint / SDL3 port (Win64, MSVC), including `core/` (encoders and logic), `app/` (controllers and `.slint` UI), `platform/` (SDL3 + OpenGL host), and `tools/` (`gc-verify` output verifier).
- `sprite-analysis/` — Original Delphi (Win32) source code and runtime assets (`engine/`, `project/`, `manual/`, etc.).
- `screenshots/` — Application screenshots.

## Building

SWOS Graphics Composer builds as a **Windows x64** (`graphicsComposer.exe`) executable targeting the MSVC ABI.

### Building on Windows

#### Prerequisites

- **Windows (x64)**
- **Visual Studio 2022** with the *Desktop development with C++* workload
- **CMake 3.21+**
- **PowerShell** (for fetching prebuilt SDKs)
- **7-Zip** (used to unpack the Slint SDK; `fetch_deps.ps1` checks `%ProgramFiles%\7-Zip\7z.exe` and falls back to `sprite-analysis\tools\7z\7z.exe`)

#### Quick Build

From the repository root in Command Prompt:

```cmd
src\build.cmd
```

This script automatically:
1. Downloads prebuilt **Slint** and **SDL3** packages into `third_party\` (if not already present).
2. Configures the CMake build in `build\obj\` using the *Visual Studio 17 2022* (`x64`) generator.
3. Builds the `Release` configuration and copies `graphicsComposer.exe`, required DLLs, and runtime data into `build\`.

#### Manual Build (CMake)

1. Fetch prebuilt dependencies (`Slint` and `SDL3`) into `third_party\`:
   ```powershell
   powershell -ExecutionPolicy Bypass -File src\scripts\fetch_deps.ps1
   ```

2. Configure and build:
   ```cmd
   cmake -S src -B build\obj -G "Visual Studio 17 2022" -A x64
   cmake --build build\obj --config Release
   ```

### Building on Linux (Win64 `.exe`)

#### Option 1: WSL (Windows Subsystem for Linux)

If you are developing in WSL on a Windows host that has the Windows prerequisites installed, invoke the Windows build script directly from the repository root:

```bash
cmd.exe /c "src\\build.cmd"
```

#### Option 2: Native Linux Cross-Compilation (`clang-cl` + `lld-link` + `xwin`)

Because `src/CMakeLists.txt` uses MSVC compiler flags and links against the MSVC-ABI prebuilt **Slint** and **SDL3** libraries, native Linux cross-compilation uses **LLVM (`clang-cl`, `lld-link`, `llvm-rc`)** with **[xwin](https://github.com/Jake-Shadle/xwin)** for the MSVC CRT and Windows SDK (MinGW is not supported out of the box).

1. **Install prerequisites**:
   - `cmake` (3.21+), `ninja`, `clang` (`clang-cl`), `lld` (`lld-link`), `llvm` (`llvm-lib`, `llvm-rc`), `curl`, `7z` (`p7zip-full`), `unzip`
   - `xwin` (e.g., `cargo install xwin` or a prebuilt release binary)

2. **Download the MSVC CRT and Windows SDK** via `xwin`:
   ```bash
   xwin --accept-license splat --output "$HOME/.xwin"
   ```

3. **Download the prebuilt Win64 MSVC dependencies** (`Slint` and `SDL3`) into `third_party/`:
   ```bash
   mkdir -p third_party /tmp/swosgc-deps

   # Slint C++ SDK (Win64 MSVC)
   curl -fL "https://github.com/slint-ui/slint/releases/download/v1.17.1/Slint-cpp-1.17.1-win64-MSVC-AMD64.exe" \
     -o /tmp/swosgc-deps/slint.exe
   7z x /tmp/swosgc-deps/slint.exe -othird_party/slint -y

   # SDL3 development package (VC)
   curl -fL "https://github.com/libsdl-org/SDL/releases/download/release-3.4.20/SDL3-devel-3.4.20-VC.zip" \
     -o /tmp/swosgc-deps/sdl3.zip
   unzip -qo /tmp/swosgc-deps/sdl3.zip -d /tmp/swosgc-deps
   rm -rf third_party/SDL3 && mv /tmp/swosgc-deps/SDL3-3.4.20 third_party/SDL3
   ```

4. **Configure and build** with CMake + Ninja (`-DSLINT_COMPILER=download` tells `SlintConfig.cmake` to download the native Linux `slint-compiler` binary automatically):
   ```bash
   XWIN="$HOME/.xwin"

   cmake -S src -B build/obj -G Ninja \
     -DCMAKE_BUILD_TYPE=Release \
     -DCMAKE_SYSTEM_NAME=Windows \
     -DCMAKE_SYSTEM_PROCESSOR=AMD64 \
     -DCMAKE_CXX_COMPILER=clang-cl \
     -DCMAKE_LINKER=lld-link \
     -DCMAKE_AR=llvm-lib \
     -DCMAKE_RC_COMPILER=llvm-rc \
     -DSLINT_COMPILER=download \
     -DCMAKE_CXX_FLAGS="--target=x86_64-pc-windows-msvc /imsvc${XWIN}/crt/include /imsvc${XWIN}/sdk/include/ucrt /imsvc${XWIN}/sdk/include/um /imsvc${XWIN}/sdk/include/shared" \
     -DCMAKE_EXE_LINKER_FLAGS="/manifest:no /libpath:${XWIN}/crt/lib/x86_64 /libpath:${XWIN}/sdk/lib/ucrt/x86_64 /libpath:${XWIN}/sdk/lib/um/x86_64" \
     -DCMAKE_RC_FLAGS="/I${XWIN}/sdk/include/um /I${XWIN}/sdk/include/shared"

   cmake --build build/obj
   ```

The finished Win64 binary (`build/graphicsComposer.exe`), DLLs (`slint_cpp.dll`, `SDL3.dll`), and runtime data are placed in `build/`.

### Running

Run the built executable from the `build/` directory on Windows (or under Wine on Linux):

```cmd
build\graphicsComposer.exe
```

Intermediate build files are placed in `build/obj/`. Runtime data files are copied from `sprite-analysis/` into `build/` without overwriting existing files, so saved projects and edits in `build/` are preserved across rebuilds.

## License & Third-Party Notices

See [src/NOTICE.md](src/NOTICE.md) and [src/LICENSE.GPL-3.0](src/LICENSE.GPL-3.0) for licensing details and third-party attributions (including Slint, SDL3, and Tabler Icons).
