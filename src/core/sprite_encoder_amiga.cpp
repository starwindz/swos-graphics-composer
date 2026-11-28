// sprite_encoder_amiga.cpp -- see sprite_encoder_amiga.h.
#include "sprite_encoder_amiga.h"

#include "globals.h"
#include "rtl.h"
#include "sys_paths.h"

#include <algorithm>
#include <cstring>

namespace gc {

SpriteEncoderAmiga gSpriteEncoderAmiga;

std::string SpriteEncoderAmiga::dec2bin(int32_t DEC, int len)
{
    std::string BIN;
    if (DEC == 0) {
        BIN = "0";
    } else {
        int I = 0;
        while (I < 30 && (1 << (I + 1)) <= DEC) ++I;
        // (1 SHL (I + 1)) = 2^(I + 1)
        for (int J = 0; J <= I; ++J) {
            if ((static_cast<uint32_t>(DEC) >> (I - J)) == 1)
                BIN += '1';  // (DEC SHR (I - J)) = DEC DIV 2^(I - J)
            else
                BIN += '0';

            DEC = DEC & ((1 << (I - J)) - 1);  // DEC MOD 2^(I - J)
        }
    }

    const int ln = static_cast<int>(trim(BIN).size());
    if (ln < len) BIN.insert(0, static_cast<size_t>(len - ln), '0');
    return BIN;
}

int32_t SpriteEncoderAmiga::bin2dec(const std::string &BIN)
{
    uint32_t DEC = 0;
    bool error = false;
    const int length = static_cast<int>(BIN.size());

    for (int J = 1; J <= length; ++J) {
        const char c = BIN[J - 1];
        if (c != '0' && c != '1') error = true;
        if (c == '1') DEC += 1u << ((length - J) & 31);  // 2^(Length(BIN) - J)
    }

    return error ? 0 : static_cast<int32_t>(DEC);
}

void SpriteEncoderAmiga::rncPack(const std::string &fn)
{
    const std::string toolPath = gCurDir + "\\tools\\rnc";
    // NOTE(port): the executable path is quoted (the original was not).
    const std::string exe = "\"" + toolPath + "\\rnc-tool.exe\"";
    const std::string param = " p \"" + fn + "\" \"" + toolPath + "\\temp.dat\"";

    runExeAndWait(exe, param, 0);
    // NOTE(port): as in the original, nothing checks that the packer succeeded;
    // if it did not write temp.dat, an older temp.dat is copied over fn.
    copy_file(toolPath + "\\temp.dat", fn, false);
}

void SpriteEncoderAmiga::makeRaw(const SpriteSheetSetupAmiga &sss)
{
    std::string fn = gCurDir + "\\engine\\sprite-sheet-amiga\\" + sss.folder + "\\" +
            sss.subFolder + "\\" + sss.subFolder + "-" + sss.selectedFile + ".bmp";

    // init buffer
    getPixelsFromBmp(fn);

    // set dimension
    std::vector<std::string> bin8(w8);
    std::vector<uint8_t> array8(w8);

    std::vector<uint8_t> ms;

    // make .raw
    std::string bin;
    std::string bpp[4];
    for (int j = 0; j < h; ++j) {
        bin.clear();
        for (int i = 0; i < w2; ++i) bin += dec2bin(buffer[j][i], 4);

        for (int b = 0; b <= 3; ++b) {
            bpp[b].clear();
            for (int i = 0; i < w2; ++i) bpp[b] += copy_str(bin, 3 - b + i * 4 + 1, 1);
        }

        for (int b = 0; b <= 3; ++b) {
            for (int x = 0; x < w8; ++x) {
                bin8[x].clear();
                for (int y = 0; y <= 7; ++y) bin8[x] += copy_str(bpp[b], y + x * 8 + 1, 1);
            }
            for (int x = 0; x < w8; ++x) array8[x] = static_cast<uint8_t>(bin2dec(bin8[x]));
            ms.insert(ms.end(), array8.begin(), array8.end());
        }
    }

    // save to .raw
    fn = gCurDir + "\\output\\amiga-swos\\grafs\\" + sss.folder + ".RAW";
    write_bytes(fn, ms.data(), ms.size());

    // run rnc pack
    rncPack(fn);
}

bool SpriteEncoderAmiga::isSameMatrix(const PitchBitmapItem &za, const PitchBitmapItem &zb)
{
    return std::memcmp(za.bit_array, zb.bit_array, sizeof(za.bit_array)) == 0;
}

int SpriteEncoderAmiga::pitchMatrixProcessing(int zj, int zi)
{
    const PitchBitmapItem &a = pitch_bitmap.bit_map[zj][zi];

    for (int i = 0; i < pitch_sprite_cnt; ++i)
        if (isSameMatrix(a, pitch_sprite[i])) return i;

    // New
    ++pitch_sprite_cnt;
    pitch_sprite.resize(pitch_sprite_cnt);
    pitch_sprite[pitch_sprite_cnt - 1] = a;
    return pitch_sprite_cnt - 1;
}

void SpriteEncoderAmiga::makeWord()
{
    proc_bin.clear();
    for (int i = 0; i <= 15; ++i) proc_bin += dec2bin(input_pixel[i], 4);

    // output_byte[n] gathers one bit plane of one half of the 16 pixels:
    // planes from the lowest bit up, left half before right half.
    static constexpr int start[8] = {3, 35, 2, 34, 1, 33, 0, 32};
    std::string b;
    for (int n = 0; n < 8; ++n) {
        b.clear();
        for (int i = 0; i <= 7; ++i) b += copy_str(proc_bin, start[n] + i * 4 + 1, 1);
        output_byte[n] = static_cast<uint8_t>(bin2dec(b));
    }
}

void SpriteEncoderAmiga::makeMap(const Bitmap &bmp, int pIdx, bool testMode)
{
    if (testMode) gProgessStatus.init();

    // set dimension
    const int bw = bmp.width();
    const int bh = bmp.height();
    // NOTE(port): the original read past its buffer for a smaller bitmap.
    if (bw < 42 * 16 || bh < 55 * 16 || bmp.bpp() < 8)
        throw Error("The pitch bitmap must be a 672x880 8-bit image");

    // make pitch_bitmap (buffer[kj][ki] is byte ki of scan line kj)
    for (int j = 0; j <= 54; ++j) {
        for (int aj = 0; aj <= 15; ++aj) {
            const uint8_t *row = bmp.scanline(j * 16 + aj);
            for (int i = 0; i <= 41; ++i)
                std::memcpy(pitch_bitmap.bit_map[j][i].bit_array[aj], row + i * 16, 16);
        }
    }
    if (testMode) gProgessStatus.setPosition("Pitch files are being created...", 25, 100);

    // make pitch_matrix
    // -- init
    std::memset(pitch_matrix_byte, 0, sizeof(pitch_matrix_byte));
    std::memset(pitch_matrix, 0, sizeof(pitch_matrix));
    pitch_sprite_cnt = 0;
    pitch_sprite.clear();

    // -- make
    for (int j = 0; j <= 54; ++j)
        for (int i = 0; i <= 41; ++i) pitch_matrix_byte[j][i] = pitchMatrixProcessing(j, i);
    if (testMode) gProgessStatus.setPosition("Pitch files are being created...", 50, 100);

    std::vector<uint8_t> ms;

    // make .map
    // -- step 1 (index : .blk)
    for (int j = 0; j <= 54; ++j) {
        for (int i = 0; i <= 41; ++i) {
            const int p = pitch_matrix_byte[j][i];
            const int p2 = p / 2;
            const int pr = p % 2;
            const int h80 = pr == 0 ? 0 : 128;
            pitch_matrix[j][i].b1 = 0;
            pitch_matrix[j][i].b2 = 0;
            pitch_matrix[j][i].b3 = static_cast<uint8_t>(p2);
            pitch_matrix[j][i].b4 = static_cast<uint8_t>(h80);
        }
    }
    const uint8_t *matrix = reinterpret_cast<const uint8_t *>(pitch_matrix);
    ms.insert(ms.end(), matrix, matrix + sizeof(pitch_matrix));

    if (testMode) gProgessStatus.setPosition("Pitch files are being created...", 75, 100);

    // -- step 2 (pixel: .dat)
    for (int k = 0; k < pitch_sprite_cnt; ++k) {
        for (int i = 0; i <= 15; ++i) {
            for (int j = 0; j <= 15; ++j) input_pixel[j] = pitch_sprite[k].bit_array[i][j];
            makeWord();
            ms.insert(ms.end(), output_byte, output_byte + sizeof(output_byte));
        }
    }
    gMainControls.panMaxTilesAmiga = "Max Tiles : " + int_to_str(pitch_sprite_cnt);
    host().main_controls_changed();

    if (testMode) gProgessStatus.setPosition("Pitch files are being created...", 100, 100);

    // save to .map
    std::string fn;
    if (testMode) {
        // NOTE(port): as in the original, only the last of the six copies
        // (SWCPICH6.MAP) is RNC packed below.
        for (int i = 0; i <= 5; ++i) {
            fn = gCurDir + "\\output\\amiga-swos\\grafs\\SWCPICH" + int_to_str(i + 1) + ".MAP";
            write_bytes(fn, ms.data(), ms.size());
        }
    } else {
        fn = gCurDir + "\\output\\amiga-swos\\grafs\\SWCPICH" + int_to_str(pIdx + 1) + ".MAP";
        write_bytes(fn, ms.data(), ms.size());
    }

    // run rnc pack
    rncPack(fn);

    if (testMode) gProgessStatus.close();
}

void SpriteEncoderAmiga::getPixelsFromBmp(const std::string &fn)
{
    const std::vector<uint8_t> ms = read_bytes(fn);
    size_t position = 0;
    // TMemoryStream.Read; dst may be null to skip.
    auto read = [&](void *dst, size_t count) {
        const size_t n = position < ms.size() ? std::min(count, ms.size() - position) : 0;
        if (n && dst) std::memcpy(dst, ms.data() + position, n);
        position += n;
    };

    BITMAPFILEHEADER _bitmapFileHeader{};
    BITMAPINFOHEADER _bitmapInfoHeader{};
    read(&_bitmapFileHeader, sizeof(_bitmapFileHeader));
    read(&_bitmapInfoHeader, sizeof(_bitmapInfoHeader));

    const int width = _bitmapInfoHeader.biWidth;
    const int height = _bitmapInfoHeader.biHeight;
    const int _colorSpaceSize = static_cast<int>(_bitmapInfoHeader.biSize) - 40;
    if (width < 0 || height < 0 || width > 32768 || height > 32768 || _colorSpaceSize < 0)
        throw Error("Bitmap image is not valid: " + fn);

    w = width;
    wb = (w + 3) / 4 * 4;
    w2 = (w + 7) / 8 * 8;
    w8 = (w + 7) / 8;
    h = height;

    std::vector<uint8_t> _buffer(static_cast<size_t>(wb) * h, 0);
    buffer.assign(h, std::vector<uint8_t>(w2, 0));

    read(nullptr, static_cast<size_t>(_colorSpaceSize));
    // NOTE(port): as in the original, the pixels are taken to follow biClrUsed
    // palette entries (bfOffBits is ignored, and biClrUsed = 0 counts as none).
    read(nullptr, static_cast<size_t>(_bitmapInfoHeader.biClrUsed) * 4);
    read(_buffer.data(), _buffer.size());

    for (int j = 0; j < h; ++j)
        for (int i = 0; i < w; ++i)
            buffer[j][i] = _buffer[i + static_cast<size_t>(wb) * (h - 1 - j)];

    // The original returns here; the palette rewriting that followed was
    // unreachable.
}

} // namespace gc
