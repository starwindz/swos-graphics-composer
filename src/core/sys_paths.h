// sys_paths.h -- the unit-level helpers of analysis_u.pas: where SWOS and the
// pixel editors live, the registry, and running the external tools.
#pragma once

#include "win.h"

#include <cstdint>
#include <string>
#include <vector>

namespace gc {

void getSubDirectories(const std::string &directory, std::vector<std::string> &list);
// The highest "major.minor" subdirectory name; throws gc::Error when there is
// none or a name is not of that form.
std::string getLastCreatedDirectory(const std::string &directory);

bool saveToReg(HKEY root, const std::string &path, const std::string &name, int value);
// "" when the key or value does not exist. name "" is the default value.
std::string loadFromReg(HKEY root, const std::string &path, const std::string &name);

std::string getGIMPPrefDirectory();  // "-not-found-" without a GIMP profile
std::string getGIMPExe();            // "gimp-X.Y.exe" or "-not-found-"
std::string getGIMPDir();            // "" when not registered
std::string getPhotoshopDir();       // "" when not registered

std::string Uppercase0(const std::string &s);  // capitalises the first letter

// First line of <gCurDir>\swos-path.txt, else <gCurDir>\SWOS.
std::string getSWOSDir();

// Runs fileName + commandLine and waits. visibility is an SW_ value; returns
// the exit code, or 0 when the program could not be started.
uint32_t runExeAndWait(const std::string &fileName, const std::string &commandLine,
                       int visibility);

// Builds test\amiga-swos\disks\swos2020.hdf from output\amiga-swos using
// tools\adftool.
void addFilesToHDF();

} // namespace gc
