// sys_paths.cpp -- see sys_paths.h.
#include "sys_paths.h"

#include "globals.h"
#include "rtl.h"

#include <utility>

namespace gc {

namespace {

std::string user_profile()
{
    const DWORD n = GetEnvironmentVariableW(L"USERPROFILE", nullptr, 0);
    if (n == 0) return {};
    std::wstring value(n, L'\0');
    value.resize(GetEnvironmentVariableW(L"USERPROFILE", value.data(), n));
    return narrow(value);
}

// TRegistry treats a path with a leading backslash as relative to the root key.
std::wstring registry_path(const std::string &path)
{
    std::wstring p = widen(path);
    if (!p.empty() && p.front() == L'\\') p.erase(0, 1);
    return p;
}

std::string shell_command_dir(const std::string &exe)
{
    const std::string regStr =
            loadFromReg(HKEY_CLASSES_ROOT, "\\Applications\\" + exe + "\\shell\\open\\command", "");
    const int p = pos(exe, regStr);
    // Strips the opening quote and the backslash before the executable name.
    return copy_str(regStr, 2, p - 3);
}

} // namespace

void getSubDirectories(const std::string &directory, std::vector<std::string> &list)
{
    std::string dir = directory;
    while (!dir.empty() && dir.back() == '\\') dir.pop_back();
    for (auto &name : list_dirs(dir)) list.push_back(std::move(name));
}

std::string getLastCreatedDirectory(const std::string &directory)
{
    std::vector<std::string> list;
    getSubDirectories(directory, list);
    const int count = static_cast<int>(list.size());
    std::vector<int> arr(count);

    for (int i = 0; i < count; ++i) {
        const int p = pos(".", list[i]);
        const int num1 = str_to_int(copy_str(list[i], 1, p - 1));
        const int num2 = str_to_int(
                copy_str(list[i], p + 1, static_cast<int>(list[i].size()) - p));
        arr[i] = num1 * 100 + num2;
    }

    for (int i = 0; i < count; ++i) {
        for (int j = 0; j < count; ++j) {
            if (i != j && arr[i] > arr[j]) {
                std::swap(arr[i], arr[j]);
                std::swap(list[i], list[j]);
            }
        }
    }

    if (list.empty()) throw Error("List index out of bounds (no folders in " + directory + ")");
    return list[0];
}

bool saveToReg(HKEY root, const std::string &path, const std::string &name, int value)
{
    HKEY key = nullptr;
    if (RegCreateKeyExW(root, registry_path(path).c_str(), 0, nullptr, 0, KEY_SET_VALUE, nullptr,
                        &key, nullptr) != ERROR_SUCCESS)
        return false;
    const DWORD data = static_cast<DWORD>(value);
    const LSTATUS status = RegSetValueExW(key, widen(name).c_str(), 0, REG_DWORD,
                                          reinterpret_cast<const BYTE *>(&data), sizeof(data));
    RegCloseKey(key);
    if (status != ERROR_SUCCESS) throw Error("Failed to set data for '" + name + "'");
    return true;
}

std::string loadFromReg(HKEY root, const std::string &path, const std::string &name)
{
    HKEY key = nullptr;
    if (RegOpenKeyExW(root, registry_path(path).c_str(), 0, KEY_READ, &key) != ERROR_SUCCESS)
        return {};
    const std::wstring value_name = widen(name);
    DWORD type = 0, bytes = 0;
    std::string result;
    if (RegQueryValueExW(key, value_name.c_str(), nullptr, &type, nullptr, &bytes) ==
                ERROR_SUCCESS &&
        bytes > 0) {
        if (type != REG_SZ && type != REG_EXPAND_SZ) {
            RegCloseKey(key);
            throw Error("Invalid data type for '" + name + "'");
        }
        std::wstring data(bytes / sizeof(wchar_t) + 1, L'\0');
        if (RegQueryValueExW(key, value_name.c_str(), nullptr, nullptr,
                             reinterpret_cast<BYTE *>(data.data()), &bytes) == ERROR_SUCCESS) {
            data.resize(wcsnlen(data.c_str(), data.size()));
            result = narrow(data);
        }
    }
    RegCloseKey(key);
    return result;
}

std::string getGIMPPrefDirectory()
{
    const std::string gimp = user_profile() + "\\AppData\\Roaming\\GIMP";
    if (directory_exists(gimp)) return gimp + "\\" + getLastCreatedDirectory(gimp);
    return "-not-found-";
}

std::string getGIMPExe()
{
    const std::string gimp = user_profile() + "\\AppData\\Roaming\\GIMP\\";
    if (directory_exists(gimp)) return "gimp-" + getLastCreatedDirectory(gimp) + ".exe";
    return "-not-found-";
}

std::string getGIMPDir() { return shell_command_dir(getGIMPExe()); }

std::string getPhotoshopDir() { return shell_command_dir("Photoshop.exe"); }

std::string Uppercase0(const std::string &s)
{
    if (s.empty()) return {};
    return upper_case(s.substr(0, 1)) + s.substr(1);
}

std::string getSWOSDir()
{
    const std::string fn = gCurDir + "\\swos-path.txt";
    if (file_exists(fn)) {
        LineReader fp(fn);
        return fp.readln();
    }
    return gCurDir + "\\SWOS";
}

uint32_t runExeAndWait(const std::string &fileName, const std::string &commandLine, int visibility)
{
    const int code = run_and_wait(fileName + commandLine, {}, visibility == SW_HIDE);
    return code == -1 ? 0u : static_cast<uint32_t>(code);
}

void addFilesToHDF()
{
    static const char *const hdf_dir[5] = {".", "data", "grafs", "s", "sound"};

    const std::string hdf_file_blank = gCurDir + "\\test\\amiga-swos\\disks\\_swos_blank.hdf";
    const std::string hdf_file = gCurDir + "\\test\\amiga-swos\\disks\\swos2020.hdf";
    copy_file(hdf_file_blank, hdf_file, false);
    for (int i = 0; i <= 4; ++i) {
        std::string pc_dir = gCurDir + "\\output\\amiga-swos";
        if (std::string(hdf_dir[i]) != ".") pc_dir += std::string("\\") + hdf_dir[i];

        const std::vector<std::string> files = list_files(pc_dir, "*.*");

        std::vector<std::string> in;
        in.push_back(hdf_file);
        in.push_back(hdf_dir[i]);
        in.push_back(pc_dir + "\\");
        in.push_back(int_to_str(static_cast<long long>(files.size())));
        in.insert(in.end(), files.begin(), files.end());
        write_lines(gCurDir + "\\tools\\adftool\\adftool.in", in);

        set_current_dir(gCurDir + "\\tools\\adftool\\");
        runExeAndWait("adftool.exe", "", 0);
        set_current_dir(gCurDir);
    }
}

} // namespace gc
