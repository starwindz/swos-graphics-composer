@echo off
rem Configures and builds the Win64 Release program into ..\build
rem (intermediate files in ..\build\obj)
setlocal
set "SRC=%~dp0."
set "BUILD=%~dp0..\build\obj"
set "CMAKE=cmake"
where cmake >nul 2>&1 || set "CMAKE=%ProgramFiles%\CMake\bin\cmake.exe"
if not exist "%~dp0..\third_party\slint\lib" (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\fetch_deps.ps1" || exit /b 1
)
if not exist "%BUILD%\CMakeCache.txt" (
    "%CMAKE%" -S "%SRC%" -B "%BUILD%" -G "Visual Studio 17 2022" -A x64 || exit /b 1
)
"%CMAKE%" --build "%BUILD%" --config Release %*
