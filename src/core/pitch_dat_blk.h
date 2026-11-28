// pitch_dat_blk.h -- TPitchDatBlkEncoder.
#pragma once

#include "bitmap.h"
#include "globals.h"

#include <cstdint>
#include <vector>

namespace gc {

#pragma pack(push, 1)
struct FourBytes { uint8_t b1, b2, b3, b4; };
struct Blk { uint8_t cell_16x16[16][16]; };
struct Dat { Blk cell_55x42[55][42]; };
#pragma pack(pop)

class PitchDatBlkEncoder {
public:
    void make(Bitmap &bmp, int pIdx, bool testMode);
    void makePitch(Bitmap &bmp, int pIdx, bool testMode);
    void makeGoalNet(Bitmap &bmp);
    void enableRevolvingAdboards();
    void disableCornerFlags();
    void createRevolvingAdboardsLayerFile();

    // Tile number of cell (column i, row j) from the last makePitch
    // (pitch_dat_integer, which TfrmMain.drawGrid prints on the preview).
    int tileNumber(int j, int i) const { return pitch_dat_integer[j][i]; }
    int tileCount() const { return pitch_blk_num; }

private:
    uint8_t pixels_buffer[880][672]{};
    Dat pitch_dat_blk{};
    FourBytes pitch_dat[55][42]{};
    int pitch_dat_integer[55][42]{};
    std::vector<Blk> pitch_blk;
    int pitch_blk_num = 0;
    Palette pitchPalette{};

    void loadPalette();
    bool isSameBlk(const Blk &za, const Blk &zb);
    int pitchMatrixProcessing(int zj, int zi);
    void copySpriteFiles();
};

extern PitchDatBlkEncoder gPitchDatBlkEncoder;

} // namespace gc
