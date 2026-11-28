@echo off
rem Compiles the given files without linking or producing objects, so several
rem people can check their own sources at once:
rem   src\scripts\check.cmd src\core\foo.cpp [more.cpp ...]
setlocal
call "%ProgramFiles%\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat" >nul || exit /b 1
cd /d "%~dp0..\.."
cl /nologo /Zs /std:c++20 /utf-8 /EHsc /W3 /permissive- /DUNICODE /D_UNICODE /DNOMINMAX /DWIN32_LEAN_AND_MEAN /D_CRT_SECURE_NO_WARNINGS /Isrc\core %*
