// sprite_encoder.h -- TSpriteEncoder (sprite_encoder_u.pas): converts sprite
// sheet bitmaps into the planar sprites of sprite.dat's companion files
// (team*.dat, goal*.dat, charset.dat, bench.dat, score.dat), and builds
// "-default" sprite sheets from single sprite bitmaps.
#pragma once

#include "bitmap.h"
#include "types.h"
#include "win.h"

#include <cstdint>
#include <string>
#include <vector>

namespace gc {

inline constexpr int MAX_SPRITES = 1334;
inline constexpr int MAX_DAT_FILES = 7;

struct SpriteBitmap {
    BITMAPFILEHEADER bitmapFileHeader{};
    BITMAPINFOHEADER bitmapInfoHeader{};
    RGBQUAD colorIndex[17]{};
    std::vector<uint8_t> buffer;
    std::vector<uint8_t> pixels;
};

struct Sprite {
    // original data
    uint32_t ptr = 0;          // pointer to actual graphics
    uint8_t unk1[6]{};         // unknown

    int16_t width = 0;         // width
    int16_t height = 0;        // height
    int16_t wquads = 0;        // (number of bytes / 8) in one line
    int16_t center_x = 0;      // center x coordinate
    int16_t center_y = 0;      // center y coordinate

    uint8_t field_20 = 0;
    uint8_t nlines_div4 = 0;   // height / 4
    uint16_t ordinal = 0;      // ordinal number in sprite.dat

    std::vector<uint8_t> data;

    // additional data
    int16_t size = 0;
    int16_t dat_file = 0;
    std::string dat_filename;
};

struct SpriteSheet {
    int16_t width = 0;
    int16_t height = 0;
    int16_t cols = 0;
    int16_t rows = 0;

    std::string folderName;
    std::string fileName;
};

class SpriteEncoder {
public:
    std::string curDir;

    uint32_t spriteIndex[MAX_SPRITES]{};
    SpriteSheet spriteSheet;
    Sprite sprites[MAX_SPRITES];

    Sprite sprite;
    std::vector<uint8_t> pixels;
    std::vector<uint8_t> pixelsSpriteSheet;

    std::vector<uint8_t> srcLineBuffer;
    std::vector<uint8_t> tarLineBuffer;

    std::string workDir;

    SpriteBitmap bitmapSprite;
    SpriteBitmap bitmapSpriteSheet;

    std::vector<std::string> debugMemo;  // lines of the Delphi debug memo
    bool debugMode = false;

    // The sheet last written by createSpriteSheetFile /
    // createCustomSpriteSheetFile, loaded when previewImageMode is on.
    Bitmap previewImage;
    bool previewImageMode = false;

    std::vector<uint8_t> cMS;  // the .dat file being rewritten

public:
    void setWorkDir(const std::string &wd);
    void setDebugConsole(bool dMode);
    void setPreviewImage(bool dMode);

    void loadSpriteInfo();   // <curDir>\engine\sprite-info.csv
    void loadSpriteIndex();  // <workDir>\sprite.dat

    void setSpriteSheet(const std::string &fn, int16_t _w, int16_t _h, int16_t _cs, int16_t _rs);
    void init(int ssIdx, int sprIdx);
    void getPixelsFromSpriteSheet(int ssIdx);

    void encode();
    void createLineBuffer(int h);
    void encodeLineBuffer();
    void copyLineBufferToSpriteData(int h);
    void getBitArray(uint8_t b, uint8_t (&ba)[4]);

    void open(const SpriteSheetSetup &sss);
    void close(const SpriteSheetSetup &sss);
    void save();

    void createSpriteSheetFile(const SpriteSheetSetup &ss);
    void createBitmapSpriteSheetHeader(const SpriteSheetSetup &ss);
    void loadBitmapPixels(const SpriteSheetSetup &ss, int idx);

    // img is the picture of the Delphi TImage; fn is a bare file name inside the
    // sheet's folder.
    void createCustomSpriteSheetFile(const SpriteSheetSetup &ss, const Bitmap &img,
                                     const std::string &fn);

private:
    std::string datFileName(const SpriteSheetSetup &sss) const;
    void writeSpriteSheet(const std::string &fn);
    void writeStream(int64_t &position, const void *data, size_t size);
};

extern SpriteEncoder gSpriteEncoder;

} // namespace gc
