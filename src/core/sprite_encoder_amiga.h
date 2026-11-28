// sprite_encoder_amiga.h -- TSpriteEncoderAmiga (analysis_u.pas): Amiga .RAW
// sprite sheets and SWCPICHn.MAP pitches.
#pragma once

#include "bitmap.h"
#include "types.h"

#include <cstdint>
#include <string>
#include <vector>

namespace gc {

#pragma pack(push, 1)
struct Mapping { uint8_t b1, b2, b3, b4; };
struct PitchBitmapItem { uint8_t bit_array[16][16]; };
struct PitchBitmapsItem { PitchBitmapItem bit_map[55][42]; };
#pragma pack(pop)

class SpriteEncoderAmiga {
public:
    int pitch_matrix_byte[55][42]{};
    Mapping pitch_matrix[55][42]{};
    PitchBitmapsItem pitch_bitmap{};
    std::vector<PitchBitmapItem> pitch_sprite;
    int pitch_sprite_cnt = 0;  // the game accepts at most 284 unique tiles

    uint8_t input_pixel[16]{};
    uint8_t output_byte[8]{};
    std::string proc_bin;

    int w = 0, w2 = 0, w8 = 0, wb = 0, h = 0;
    std::vector<std::vector<uint8_t>> buffer;  // [row][column], top row first

public:
    void makeRaw(const SpriteSheetSetupAmiga &sss);
    // bmp is the rendered 672x880 pitch.
    void makeMap(const Bitmap &bmp, int pIdx, bool testMode);

    std::string dec2bin(int32_t DEC, int len);
    int32_t bin2dec(const std::string &BIN);

    int pitchMatrixProcessing(int zj, int zi);
    bool isSameMatrix(const PitchBitmapItem &za, const PitchBitmapItem &zb);
    void makeWord();

    void rncPack(const std::string &fn);

    void getPixelsFromBmp(const std::string &fn);
};

extern SpriteEncoderAmiga gSpriteEncoderAmiga;

} // namespace gc
