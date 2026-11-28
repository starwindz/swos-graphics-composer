// rtl.h -- the parts of the Delphi RTL the original program relies on.
//
// All std::string values are UTF-8. Text files on disk are in the system ANSI
// code page (as Delphi wrote them) and are converted on the way in and out.
#pragma once

#include <cstdint>
#include <filesystem>
#include <stdexcept>
#include <string>
#include <string_view>
#include <vector>

namespace gc {

using Path = std::filesystem::path;

// Thrown wherever Delphi would have raised an exception.
struct Error : std::runtime_error {
    using std::runtime_error::runtime_error;
};

// --- Encoding --------------------------------------------------------------
std::wstring widen(std::string_view utf8);
std::string narrow(std::wstring_view wide);
std::string from_ansi(std::string_view ansi);
std::string to_ansi(std::string_view utf8);
inline Path to_path(std::string_view utf8) { return Path(widen(utf8)); }
inline std::string path_string(const Path &p) { return narrow(p.native()); }

// --- Strings ---------------------------------------------------------------
std::string int_to_str(long long v);
// Delphi StrToInt: accepts surrounding blanks on the left, a sign and "$" hex;
// anything else throws gc::Error.
int str_to_int(std::string_view s);
int str_to_int_def(std::string_view s, int def);
std::string lower_case(std::string s);   // ASCII only, as Delphi LowerCase
std::string upper_case(std::string s);   // ASCII only, as Delphi UpperCase
std::string trim(std::string_view s);    // strips chars <= ' ' at both ends
// Delphi Pos: 1-based index of sub in s, 0 when absent.
int pos(std::string_view sub, std::string_view s);
// Delphi Copy(s, index, count) with a 1-based index, clamped like Delphi.
std::string copy_str(std::string_view s, int index, int count);
std::string replace_all(std::string s, std::string_view from, std::string_view to);
bool same_text(std::string_view a, std::string_view b);  // ASCII case-insensitive
bool ends_with_text(std::string_view s, std::string_view suffix);
// TStrings.CommaText (getter and setter). Note that, as in Delphi, unquoted
// blanks separate items just as commas do.
std::vector<std::string> comma_text(std::string_view line);
std::string to_comma_text(const std::vector<std::string> &items);
// Index of item in list (case-insensitive, as TStrings.IndexOf), or -1.
int index_of(const std::vector<std::string> &list, std::string_view item);

// --- File names ------------------------------------------------------------
std::string extract_file_name(std::string_view path);
std::string extract_file_path(std::string_view path);  // keeps the trailing '\'
std::string extract_file_ext(std::string_view path);   // includes the '.'
std::string change_file_ext(std::string_view path, std::string_view ext);

// --- Files and folders (UTF-8 paths) ---------------------------------------
bool file_exists(const std::string &path);
bool directory_exists(const std::string &path);
bool create_dir(const std::string &path);          // creates parents too
void delete_file(const std::string &path);         // silent when absent
bool rename_file(const std::string &from, const std::string &to);
// Win32 CopyFile: fail_if_exists=true leaves an existing target untouched.
bool copy_file(const std::string &from, const std::string &to, bool fail_if_exists);
void remove_directory_tree(const std::string &path);
// Names (not paths) of the files matching a Win32 mask such as "*.bmp",
// sorted case-insensitively as TFileListBox shows them.
std::vector<std::string> list_files(const std::string &dir, const std::string &mask = "*.*");
// Names of the immediate subdirectories, sorted the same way.
std::vector<std::string> list_dirs(const std::string &dir);

// Delphi ReadLn over a whole file. Throws when the file cannot be opened.
std::vector<std::string> read_lines(const std::string &path);
// WriteLn for every line (CRLF terminated). Throws when it cannot be written.
void write_lines(const std::string &path, const std::vector<std::string> &lines);

// Sequential reader mimicking `readln(fp, s)` / `eof(fp)`. Reading past the end
// yields an empty string, as in Delphi.
class LineReader {
public:
    explicit LineReader(const std::string &path) : m_lines(read_lines(path)) { }
    std::string readln() { return eof() ? std::string() : m_lines[m_next++]; }
    int read_int() { return str_to_int(readln()); }
    bool eof() const { return m_next >= m_lines.size(); }

private:
    std::vector<std::string> m_lines;
    size_t m_next = 0;
};

std::vector<uint8_t> read_bytes(const std::string &path);
void write_bytes(const std::string &path, const void *data, size_t size);

// --- Processes ---------------------------------------------------------------
// ShellExecute 'open'.
bool shell_open(const std::string &file, const std::string &params = {},
                const std::string &dir = {});
// Runs a command line and waits for it (WinExecAndWait32). Returns the exit
// code, or -1 when it could not be started.
int run_and_wait(const std::string &command_line, const std::string &work_dir = {},
                 bool hidden = true);

std::string get_current_dir();
void set_current_dir(const std::string &dir);

} // namespace gc
