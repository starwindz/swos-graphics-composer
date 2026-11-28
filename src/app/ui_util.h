// ui_util.h -- conversions between core types and Slint.
#pragma once

#include "bitmap.h"
#include "main.h"

#include <memory>
#include <string>
#include <vector>

namespace gc::ui {

inline slint::SharedString str(const std::string &s) { return slint::SharedString(s); }
inline std::string str(const slint::SharedString &s) { return std::string(std::string_view(s)); }

// A copy of the bitmap for display (empty image for an empty bitmap).
inline slint::Image to_image(const gc::Bitmap &bmp)
{
    if (bmp.empty()) return {};
    const std::vector<uint8_t> rgb = bmp.to_rgb();
    slint::SharedPixelBuffer<slint::Rgb8Pixel> buffer(
            static_cast<uint32_t>(bmp.width()), static_cast<uint32_t>(bmp.height()),
            reinterpret_cast<const slint::Rgb8Pixel *>(rgb.data()));
    return slint::Image(buffer);
}

inline std::shared_ptr<slint::VectorModel<slint::SharedString>>
string_model(const std::vector<std::string> &items)
{
    auto m = std::make_shared<slint::VectorModel<slint::SharedString>>();
    for (const auto &i : items) m->push_back(str(i));
    return m;
}

inline ListRow list_row(const std::vector<std::string> &cells)
{
    ListRow r{};  // the generated struct leaves tinted & co. unset otherwise
    r.cells = string_model(cells);
    return r;
}

// Rows for a one-column GList (TListBox).
inline std::shared_ptr<slint::VectorModel<ListRow>>
list_rows(const std::vector<std::string> &items)
{
    auto m = std::make_shared<slint::VectorModel<ListRow>>();
    for (const auto &i : items) m->push_back(list_row({i}));
    return m;
}

} // namespace gc::ui
