// types.h -- the records and constants shared across the program
// (analysis_u.pas / sprite_encoder_u.pas).
#pragma once

#include <cstdint>
#include <string>

namespace gc {

inline constexpr int MAX_PITCH_LAYER = 32;
inline constexpr int MAX_PITCH = 6;
inline constexpr int MAX_POSITION = 7;
inline constexpr int MAX_SECTION = 3;

inline constexpr int DIR_HORIZONTAL = 0;
inline constexpr int DIR_SIDE_LEFT = 1;
inline constexpr int DIR_SIDE_RIGHT = 2;

inline constexpr int COL_GREEN = 0;
inline constexpr int COL_GRAY = 1;
inline constexpr int COL_BLUE = 2;
inline constexpr int COL_RED = 3;

inline constexpr int MAX_TUTORIAL = 32;

struct PitchLayerSetup {
    std::string folder;
    std::string subFolder;
    std::string selectedFile;
    std::string randomOption;
};

struct SpriteSheetSetup {
    int startIdx = 0, endIdx = 0;
    int16_t count = 0;
    int16_t width = 0;
    int16_t height = 0;
    int16_t cols = 0;
    int16_t rows = 0;
    std::string folderName;
    std::string fileName;
    std::string selectedFile;
};

struct SpriteSheetSetupAmiga {
    std::string folder;
    std::string subFolder;
    std::string selectedFile;
};

struct AdboardSetup {
    // source
    std::string srcBmpFilename;
    int srcX = 0, srcY = 0;
    // target
    int tarX = 0, tarY = 0;
    int offsetX = 0, offsetY = 0;
    // colours
    int textColor = 0;
    int backgroundColor = 0;
    int upperBorderColor = 0;
    int lowerBorderColor = 0;
    int shadowColor = 0;
};

} // namespace gc
