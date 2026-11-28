// rtl.cpp -- see rtl.h.
#include "rtl.h"

#include "win.h"

#include <shellapi.h>
#include <shlwapi.h>

#include <algorithm>
#include <fstream>

namespace fs = std::filesystem;

namespace gc {

namespace {

std::wstring multi_to_wide(std::string_view s, UINT cp)
{
    if (s.empty()) return {};
    const int n = MultiByteToWideChar(cp, 0, s.data(), static_cast<int>(s.size()), nullptr, 0);
    std::wstring out(static_cast<size_t>(n), L'\0');
    MultiByteToWideChar(cp, 0, s.data(), static_cast<int>(s.size()), out.data(), n);
    return out;
}

std::string wide_to_multi(std::wstring_view s, UINT cp)
{
    if (s.empty()) return {};
    const int n = WideCharToMultiByte(cp, 0, s.data(), static_cast<int>(s.size()), nullptr, 0,
                                      nullptr, nullptr);
    std::string out(static_cast<size_t>(n), '\0');
    WideCharToMultiByte(cp, 0, s.data(), static_cast<int>(s.size()), out.data(), n,
                        nullptr, nullptr);
    return out;
}

char ascii_lower(char c) { return (c >= 'A' && c <= 'Z') ? static_cast<char>(c + 32) : c; }
char ascii_upper(char c) { return (c >= 'a' && c <= 'z') ? static_cast<char>(c - 32) : c; }

std::vector<std::string> list_entries(const std::string &dir, const std::string &mask,
                                      bool directories)
{
    std::vector<std::wstring> names;
    WIN32_FIND_DATAW fd;
    const std::wstring pattern = widen(dir) + L"\\" + widen(mask);
    HANDLE h = FindFirstFileW(pattern.c_str(), &fd);
    if (h == INVALID_HANDLE_VALUE) return {};
    do {
        const bool is_dir = (fd.dwFileAttributes & FILE_ATTRIBUTE_DIRECTORY) != 0;
        if (is_dir != directories) continue;
        if (fd.dwFileAttributes & (FILE_ATTRIBUTE_HIDDEN | FILE_ATTRIBUTE_SYSTEM)) continue;
        const std::wstring name = fd.cFileName;
        if (name == L"." || name == L"..") continue;
        names.push_back(name);
    } while (FindNextFileW(h, &fd));
    FindClose(h);
    // The order of a sorted Windows list box.
    std::sort(names.begin(), names.end(), [](const std::wstring &a, const std::wstring &b) {
        return lstrcmpiW(a.c_str(), b.c_str()) < 0;
    });
    std::vector<std::string> out;
    out.reserve(names.size());
    for (const auto &n : names) out.push_back(narrow(n));
    return out;
}

} // namespace

std::wstring widen(std::string_view utf8) { return multi_to_wide(utf8, CP_UTF8); }
std::string narrow(std::wstring_view wide) { return wide_to_multi(wide, CP_UTF8); }
std::string from_ansi(std::string_view a) { return narrow(multi_to_wide(a, CP_ACP)); }
std::string to_ansi(std::string_view u) { return wide_to_multi(widen(u), CP_ACP); }

std::string int_to_str(long long v) { return std::to_string(v); }

static bool parse_int(std::string_view s, int &out)
{
    size_t i = 0;
    while (i < s.size() && s[i] == ' ') ++i;
    bool negative = false;
    if (i < s.size() && (s[i] == '-' || s[i] == '+')) negative = s[i++] == '-';
    int base = 10;
    if (i < s.size() && s[i] == '$') { base = 16; ++i; }
    if (i >= s.size()) return false;
    long long v = 0;
    for (; i < s.size(); ++i) {
        const char c = ascii_lower(s[i]);
        int d;
        if (c >= '0' && c <= '9') d = c - '0';
        else if (base == 16 && c >= 'a' && c <= 'f') d = c - 'a' + 10;
        else return false;
        v = v * base + d;
        if (v > 0xFFFFFFFFLL) return false;
    }
    if (negative) v = -v;
    if (base == 10 && (v > 2147483647LL || v < -2147483648LL)) return false;
    out = static_cast<int>(v);
    return true;
}

int str_to_int(std::string_view s)
{
    int v = 0;
    if (!parse_int(s, v))
        throw Error("'" + std::string(s) + "' is not a valid integer value");
    return v;
}

int str_to_int_def(std::string_view s, int def)
{
    int v = 0;
    return parse_int(s, v) ? v : def;
}

std::string lower_case(std::string s)
{
    for (char &c : s) c = ascii_lower(c);
    return s;
}

std::string upper_case(std::string s)
{
    for (char &c : s) c = ascii_upper(c);
    return s;
}

std::string trim(std::string_view s)
{
    size_t a = 0, b = s.size();
    while (a < b && static_cast<unsigned char>(s[a]) <= ' ') ++a;
    while (b > a && static_cast<unsigned char>(s[b - 1]) <= ' ') --b;
    return std::string(s.substr(a, b - a));
}

int pos(std::string_view sub, std::string_view s)
{
    if (sub.empty()) return 0;
    const size_t p = s.find(sub);
    return p == std::string_view::npos ? 0 : static_cast<int>(p) + 1;
}

std::string copy_str(std::string_view s, int index, int count)
{
    if (index < 1) index = 1;
    const size_t start = static_cast<size_t>(index - 1);
    if (start >= s.size() || count <= 0) return {};
    return std::string(s.substr(start, static_cast<size_t>(count)));
}

std::string replace_all(std::string s, std::string_view from, std::string_view to)
{
    if (from.empty()) return s;
    for (size_t p = s.find(from); p != std::string::npos; p = s.find(from, p + to.size()))
        s.replace(p, from.size(), to);
    return s;
}

bool same_text(std::string_view a, std::string_view b)
{
    return a.size() == b.size() &&
           std::equal(a.begin(), a.end(), b.begin(),
                      [](char x, char y) { return ascii_lower(x) == ascii_lower(y); });
}

bool ends_with_text(std::string_view s, std::string_view suffix)
{
    return s.size() >= suffix.size() && same_text(s.substr(s.size() - suffix.size()), suffix);
}

std::vector<std::string> comma_text(std::string_view s)
{
    std::vector<std::string> out;
    const size_t n = s.size();
    auto blank = [&](size_t i) { return i < n && static_cast<unsigned char>(s[i]) <= ' '; };
    size_t i = 0;
    while (blank(i)) ++i;
    while (i < n) {
        std::string item;
        if (s[i] == '"') {
            ++i;
            while (i < n) {
                if (s[i] == '"') {
                    if (i + 1 < n && s[i + 1] == '"') { item += '"'; i += 2; continue; }
                    ++i;
                    break;
                }
                item += s[i++];
            }
        } else {
            while (i < n && static_cast<unsigned char>(s[i]) > ' ' && s[i] != ',') item += s[i++];
        }
        out.push_back(std::move(item));
        while (blank(i)) ++i;
        if (i < n && s[i] == ',') {
            ++i;
            while (blank(i)) ++i;
            if (i >= n) out.emplace_back();  // a trailing comma adds an empty item
        }
    }
    return out;
}

std::string to_comma_text(const std::vector<std::string> &items)
{
    if (items.size() == 1 && items[0].empty()) return "\"\"";
    std::string out;
    for (size_t k = 0; k < items.size(); ++k) {
        if (k) out += ',';
        const std::string &it = items[k];
        const bool quote = std::any_of(it.begin(), it.end(), [](char c) {
            return static_cast<unsigned char>(c) <= ' ' || c == ',' || c == '"';
        });
        if (!quote) { out += it; continue; }
        out += '"';
        for (char c : it) { if (c == '"') out += '"'; out += c; }
        out += '"';
    }
    return out;
}

int index_of(const std::vector<std::string> &list, std::string_view item)
{
    for (size_t i = 0; i < list.size(); ++i)
        if (same_text(list[i], item)) return static_cast<int>(i);
    return -1;
}

std::string extract_file_name(std::string_view p)
{
    const size_t i = p.find_last_of("\\/:");
    return std::string(i == std::string_view::npos ? p : p.substr(i + 1));
}

std::string extract_file_path(std::string_view p)
{
    const size_t i = p.find_last_of("\\/:");
    return i == std::string_view::npos ? std::string() : std::string(p.substr(0, i + 1));
}

std::string extract_file_ext(std::string_view p)
{
    const size_t i = p.find_last_of(".\\/:");
    return (i == std::string_view::npos || p[i] != '.') ? std::string() : std::string(p.substr(i));
}

std::string change_file_ext(std::string_view p, std::string_view ext)
{
    return std::string(p.substr(0, p.size() - extract_file_ext(p).size())) + std::string(ext);
}

bool file_exists(const std::string &path)
{
    const DWORD a = GetFileAttributesW(widen(path).c_str());
    return a != INVALID_FILE_ATTRIBUTES && !(a & FILE_ATTRIBUTE_DIRECTORY);
}

bool directory_exists(const std::string &path)
{
    const DWORD a = GetFileAttributesW(widen(path).c_str());
    return a != INVALID_FILE_ATTRIBUTES && (a & FILE_ATTRIBUTE_DIRECTORY);
}

bool create_dir(const std::string &path)
{
    std::error_code ec;
    fs::create_directories(to_path(path), ec);
    return directory_exists(path);
}

void delete_file(const std::string &path) { DeleteFileW(widen(path).c_str()); }

bool rename_file(const std::string &from, const std::string &to)
{
    return MoveFileW(widen(from).c_str(), widen(to).c_str()) != 0;
}

bool copy_file(const std::string &from, const std::string &to, bool fail_if_exists)
{
    return CopyFileW(widen(from).c_str(), widen(to).c_str(), fail_if_exists) != 0;
}

void remove_directory_tree(const std::string &path)
{
    std::error_code ec;
    fs::remove_all(to_path(path), ec);
}

std::vector<std::string> list_files(const std::string &dir, const std::string &mask)
{
    return list_entries(dir, mask, false);
}

std::vector<std::string> list_dirs(const std::string &dir)
{
    return list_entries(dir, "*", true);
}

std::vector<uint8_t> read_bytes(const std::string &path)
{
    std::ifstream in(to_path(path), std::ios::binary);
    if (!in) throw Error("Cannot open file \"" + path + "\"");
    return std::vector<uint8_t>(std::istreambuf_iterator<char>(in), {});
}

void write_bytes(const std::string &path, const void *data, size_t size)
{
    std::ofstream out(to_path(path), std::ios::binary | std::ios::trunc);
    if (out && size) out.write(static_cast<const char *>(data), static_cast<std::streamsize>(size));
    if (!out) throw Error("Cannot create file \"" + path + "\"");
}

std::vector<std::string> read_lines(const std::string &path)
{
    const std::vector<uint8_t> raw = read_bytes(path);
    std::vector<std::string> lines;
    std::string cur;
    for (size_t i = 0; i < raw.size(); ++i) {
        const char c = static_cast<char>(raw[i]);
        if (c == 0x1A) break;  // Ctrl-Z ends a Delphi text file
        if (c == '\r' || c == '\n') {
            if (c == '\r' && i + 1 < raw.size() && raw[i + 1] == '\n') ++i;
            lines.push_back(from_ansi(cur));
            cur.clear();
        } else {
            cur += c;
        }
    }
    if (!cur.empty()) lines.push_back(from_ansi(cur));
    return lines;
}

void write_lines(const std::string &path, const std::vector<std::string> &lines)
{
    std::string body;
    for (const auto &l : lines) { body += to_ansi(l); body += "\r\n"; }
    write_bytes(path, body.data(), body.size());
}

bool shell_open(const std::string &file, const std::string &params, const std::string &dir)
{
    const std::wstring f = widen(file), p = widen(params), d = widen(dir);
    const auto r = reinterpret_cast<INT_PTR>(
            ShellExecuteW(nullptr, L"open", f.c_str(), p.empty() ? nullptr : p.c_str(),
                          d.empty() ? nullptr : d.c_str(), SW_SHOWNORMAL));
    return r > 32;
}

int run_and_wait(const std::string &command_line, const std::string &work_dir, bool hidden)
{
    std::wstring cmd = widen(command_line);
    const std::wstring dir = widen(work_dir);
    STARTUPINFOW si{};
    si.cb = sizeof(si);
    si.dwFlags = STARTF_USESHOWWINDOW;
    si.wShowWindow = static_cast<WORD>(hidden ? SW_HIDE : SW_SHOWNORMAL);
    PROCESS_INFORMATION pi{};
    if (!CreateProcessW(nullptr, cmd.data(), nullptr, nullptr, FALSE,
                        hidden ? CREATE_NO_WINDOW : 0, nullptr,
                        dir.empty() ? nullptr : dir.c_str(), &si, &pi))
        return -1;
    WaitForSingleObject(pi.hProcess, INFINITE);
    DWORD code = 0;
    GetExitCodeProcess(pi.hProcess, &code);
    CloseHandle(pi.hThread);
    CloseHandle(pi.hProcess);
    return static_cast<int>(code);
}

std::string get_current_dir()
{
    wchar_t buf[MAX_PATH * 4];
    const DWORD n = GetCurrentDirectoryW(static_cast<DWORD>(std::size(buf)), buf);
    return narrow(std::wstring_view(buf, n));
}

void set_current_dir(const std::string &dir) { SetCurrentDirectoryW(widen(dir).c_str()); }

} // namespace gc
