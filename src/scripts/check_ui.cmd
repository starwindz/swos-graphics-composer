@echo off
rem Compiles the Slint UI and syntax-checks application sources, into a private
rem folder so several people can check at once:
rem   src\scripts\check_ui.cmd <name> [src\app\foo.cpp ...]
rem With no .cpp files only the .slint files are compiled.
setlocal
cd /d "%~dp0..\.."
set "OUT=build\obj\check\%~1"
if not exist "%OUT%" mkdir "%OUT%"
shift
rem An optional .slint root (default: the real one) lets you compile only your part.
set "SLINT=src\app\ui\main.slint"
if /i "%~x1"==".slint" (
    set "SLINT=%~1"
    shift
)
third_party\slint\bin\slint-compiler.exe --embed-resources embed-files -o "%OUT%\main.h" "%SLINT%" || exit /b 1
set "FILES="
:collect
if "%~1"=="" goto compile
set "FILES=%FILES% %1"
shift
goto collect
:compile
if "%FILES%"=="" exit /b 0
call "%ProgramFiles%\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat" >nul || exit /b 1
cl /nologo /Zs /std:c++20 /utf-8 /EHsc /W3 /permissive- /DUNICODE /D_UNICODE /DNOMINMAX /DWIN32_LEAN_AND_MEAN /D_CRT_SECURE_NO_WARNINGS /bigobj /I"%OUT%" /Isrc\core /Isrc\app /Isrc\platform /Ithird_party\slint\include\slint /Ithird_party\SDL3\include %FILES%
