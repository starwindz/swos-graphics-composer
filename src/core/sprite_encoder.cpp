// sprite_encoder.cpp -- see sprite_encoder.h.
#include "sprite_encoder.h"

#include "rtl.h"

#include <algorithm>
#include <cstdio>
#include <cstring>

namespace gc {

SpriteEncoder gSpriteEncoder;

namespace {

int getBitmapWidth(int w) { return (((w - 1) / 4) + 1) * 4; }
int getBit(int x, int n) { return (x & (1 << n)) >> n; }
int setBit(int x, int n) { return x | (1 << n); }

std::string int_to_hex2(int v)
{
    char buf[16];
    std::snprintf(buf, sizeof(buf), "%02X", v);
    return buf;
}

// TMemoryStream.Read: copies what is left, leaves the rest of dst untouched.
// dst may be null to skip.
void read_stream(const std::vector<uint8_t> &ms, size_t &position, void *dst, size_t count)
{
    const size_t n = position < ms.size() ? std::min(count, ms.size() - position) : 0;
    if (n && dst) std::memcpy(dst, ms.data() + position, n);
    position += n;
}

void append(std::vector<uint8_t> &out, const void *data, size_t size)
{
    const uint8_t *p = static_cast<const uint8_t *>(data);
    out.insert(out.end(), p, p + size);
}

// The palette of the sheets made by createBitmapSpriteSheetHeader, as R,G,B.
constexpr uint8_t kPaletteAnimation[17][3] = {  // r-animation and s-animation
    {112, 144, 0},   {80, 80, 80},    {112, 112, 112}, {32, 32, 32},    {240, 0, 0},
    {240, 112, 112}, {128, 128, 128}, {144, 144, 144}, {160, 160, 160}, {176, 176, 176},
    {240, 176, 176}, {192, 192, 192}, {208, 208, 208}, {224, 224, 224}, {240, 240, 240},
    {252, 76, 76},   {112, 144, 0},
};

constexpr uint8_t kPaletteGame[17][3] = {
    {112, 144, 0},   {180, 180, 180}, {252, 252, 252}, {0, 0, 0},       {108, 36, 0},
    {180, 72, 0},    {252, 108, 0},   {108, 108, 108}, {36, 36, 36},    {72, 72, 72},
    {252, 0, 0},     {0, 0, 252},     {108, 0, 36},    {144, 144, 252}, {36, 144, 0},
    {252, 252, 0},   {112, 144, 0},
};

} // namespace

void SpriteEncoder::setWorkDir(const std::string &wd) { workDir = wd; }

void SpriteEncoder::setDebugConsole(bool dMode) { debugMode = dMode; }

void SpriteEncoder::setPreviewImage(bool dMode) { previewImageMode = dMode; }

void SpriteEncoder::loadSpriteInfo()
{
    LineReader fp(curDir + "\\engine\\sprite-info.csv");

    fp.readln();
    int cnt = 0;
    while (!fp.eof()) {
        const std::vector<std::string> ts = comma_text(fp.readln());
        ++cnt;
        if (cnt > MAX_SPRITES) throw Error("sprite-info.csv: too many sprites");
        if (ts.size() < 19) throw Error("sprite-info.csv: List index out of bounds");

        Sprite &s = sprites[cnt - 1];
        s.ptr = static_cast<uint32_t>(str_to_int(ts[6]));
        s.width = static_cast<int16_t>(str_to_int(ts[11]));
        s.height = static_cast<int16_t>(str_to_int(ts[12]));
        s.wquads = static_cast<int16_t>(str_to_int(ts[13]));
        s.center_x = static_cast<int16_t>(str_to_int(ts[14]));
        s.center_y = static_cast<int16_t>(str_to_int(ts[15]));
        s.field_20 = static_cast<uint8_t>(str_to_int(ts[16]));
        s.nlines_div4 = static_cast<uint8_t>(str_to_int(ts[17]));
        s.ordinal = static_cast<uint16_t>(str_to_int(ts[18]));

        s.size = static_cast<int16_t>(str_to_int(ts[2]));
        s.dat_file = static_cast<int16_t>(str_to_int(ts[7]));
        s.dat_filename = ts[8];
    }
}

void SpriteEncoder::setSpriteSheet(const std::string &fn, int16_t _w, int16_t _h, int16_t _cs,
                                   int16_t _rs)
{
    spriteSheet.fileName = fn;
    spriteSheet.width = _w;
    spriteSheet.height = _h;
    spriteSheet.cols = _cs;
    spriteSheet.rows = _rs;

    const int w = spriteSheet.width * spriteSheet.cols;
    const int w2 = getBitmapWidth(spriteSheet.width * spriteSheet.cols);
    const int h = spriteSheet.height * spriteSheet.rows;
    if (w < 0 || h < 0) throw Error("Invalid sprite sheet size: " + fn);

    const size_t sizePixel = static_cast<size_t>(w) * h;
    const size_t sizeBitmap = static_cast<size_t>(getBitmapWidth(w)) * h;

    std::vector<uint8_t> buffer(sizeBitmap);
    const std::vector<uint8_t> ms = read_bytes(fn);
    size_t position = 0;

    BITMAPFILEHEADER _bitmapFileHeader{};
    BITMAPINFOHEADER _bitmapInfoHeader{};
    read_stream(ms, position, &_bitmapFileHeader, sizeof(_bitmapFileHeader));
    read_stream(ms, position, &_bitmapInfoHeader, sizeof(_bitmapInfoHeader));

    const int _colorSpaceSize = static_cast<int>(_bitmapInfoHeader.biSize) - 40;
    if (_colorSpaceSize < 0) throw Error("Bitmap image is not valid: " + fn);
    read_stream(ms, position, nullptr, static_cast<size_t>(_colorSpaceSize));

    // NOTE(port): as in the original, the pixels are taken to follow biClrUsed
    // palette entries (bfOffBits is ignored, and biClrUsed = 0 counts as none).
    read_stream(ms, position, nullptr, static_cast<size_t>(_bitmapInfoHeader.biClrUsed) * 4);
    read_stream(ms, position, buffer.data(), sizeBitmap);

    pixelsSpriteSheet.assign(sizePixel, 0);
    for (int j = 0; j < h; ++j)
        for (int i = 0; i < w; ++i)
            pixelsSpriteSheet[i + static_cast<size_t>(w) * j] =
                    buffer[i + static_cast<size_t>(w2) * (h - 1 - j)];
}

void SpriteEncoder::getPixelsFromSpriteSheet(int ssIdx)
{
    if (spriteSheet.cols == 0) throw Error("Division by zero (sprite sheet without columns)");
    const int rPos = (ssIdx / spriteSheet.cols) * spriteSheet.height;
    const int cPos = (ssIdx % spriteSheet.cols) * spriteSheet.width;

    std::string s;
    for (int j = 0; j < sprite.height; ++j) {
        if (debugMode) s.clear();
        for (int i = 0; i < sprite.width; ++i) {
            // NOTE(port): a sprite reaching past the sheet reads 0 instead of
            // whatever followed the buffer.
            const long long src = static_cast<long long>(cPos + i) +
                    static_cast<long long>(spriteSheet.cols * spriteSheet.width) * (rPos + j);
            const uint8_t v = (src >= 0 && src < static_cast<long long>(pixelsSpriteSheet.size()))
                    ? pixelsSpriteSheet[static_cast<size_t>(src)] : 0;
            pixels.at(i + static_cast<size_t>(sprite.width) * j) = v;
            if (debugMode) s += int_to_hex2(v) + ' ';
        }
        if (debugMode) debugMemo.push_back(s);
    }
    if (debugMode) debugMemo.emplace_back();
}

// ssIdx  : Index of sprite sheet
// sprIdx : Index of sprite(info)
void SpriteEncoder::init(int ssIdx, int sprIdx)
{
    if (sprIdx < 0 || sprIdx >= MAX_SPRITES) throw Error("Sprite index out of range");
    sprite = sprites[sprIdx];
    if (sprite.width < 0 || sprite.height < 0 || sprite.wquads < 0)
        throw Error("Invalid sprite size");

    sprite.data.assign(static_cast<size_t>(sprite.wquads) * 8 * sprite.height, 0);
    pixels.assign(static_cast<size_t>(sprite.width) * 8 * sprite.height, 0);
    srcLineBuffer.assign(static_cast<size_t>(sprite.wquads) * 8 * 8, 0);
    tarLineBuffer.assign(static_cast<size_t>(sprite.wquads) * 8 * 8, 0);

    getPixelsFromSpriteSheet(ssIdx);
}

void SpriteEncoder::getBitArray(uint8_t b, uint8_t (&ba)[4])
{
    for (int i = 0; i <= 3; ++i) ba[3 - i] = static_cast<uint8_t>(getBit(b, i));
}

// TMemoryStream.Write at the current position: grows the stream as needed and
// writes nothing at a negative position.
void SpriteEncoder::writeStream(int64_t &position, const void *data, size_t size)
{
    if (position < 0 || size == 0) return;
    const size_t end = static_cast<size_t>(position) + size;
    if (end > cMS.size()) cMS.resize(end, 0);
    std::memcpy(cMS.data() + position, data, size);
    position += static_cast<int64_t>(size);
}

void SpriteEncoder::save()
{
    // Save
    int64_t offset = 0;
    if (sprite.dat_filename == "BENCH.DAT")
        offset = static_cast<int64_t>(sprites[1179].ptr) - 24;

    int64_t position = static_cast<int64_t>(sprite.ptr) - 24 - offset;

    writeStream(position, &sprite.ptr, sizeof(sprite.ptr));
    writeStream(position, sprite.unk1, 6);

    writeStream(position, &sprite.width, sizeof(sprite.width));
    writeStream(position, &sprite.height, sizeof(sprite.height));
    writeStream(position, &sprite.wquads, sizeof(sprite.wquads));
    writeStream(position, &sprite.center_x, sizeof(sprite.center_x));
    writeStream(position, &sprite.center_y, sizeof(sprite.center_y));

    writeStream(position, &sprite.field_20, sizeof(sprite.field_20));
    writeStream(position, &sprite.nlines_div4, sizeof(sprite.nlines_div4));
    writeStream(position, &sprite.ordinal, sizeof(sprite.ordinal));

    writeStream(position, sprite.data.data(), sprite.data.size());
}

void SpriteEncoder::createSpriteSheetFile(const SpriteSheetSetup &ss)
{
    spriteSheet.width = ss.width;
    spriteSheet.height = ss.height;
    spriteSheet.cols = ss.cols;
    spriteSheet.rows = ss.rows;
    spriteSheet.folderName = ss.folderName;
    spriteSheet.fileName = ss.fileName;

    createBitmapSpriteSheetHeader(ss);
    if (spriteSheet.cols == 0) throw Error("Division by zero (sprite sheet without columns)");

    std::string s;
    for (int k = ss.startIdx; k <= ss.endIdx; ++k) {
        loadBitmapPixels(ss, k);

        const int x = ((k - ss.startIdx) % spriteSheet.cols) * spriteSheet.width;
        const int y = ((k - ss.startIdx) / spriteSheet.cols) * spriteSheet.height;

        for (int j = 0; j < sprites[k].height; ++j) {
            if (debugMode) s.clear();
            for (int i = 0; i < sprites[k].width; ++i) {
                // NOTE(port): pixels falling outside the sheet are dropped
                // instead of overrunning the buffer.
                const long long dst = static_cast<long long>(x + i) +
                        static_cast<long long>(spriteSheet.width * spriteSheet.cols) * (y + j);
                const uint8_t v = bitmapSprite.pixels[i + static_cast<size_t>(sprites[k].width) * j];
                if (dst >= 0 && dst < static_cast<long long>(bitmapSpriteSheet.pixels.size()))
                    bitmapSpriteSheet.pixels[static_cast<size_t>(dst)] = v;
                if (debugMode) s += int_to_hex2(v) + ' ';
            }
            if (debugMode) debugMemo.push_back(s);
        }
        if (debugMode) debugMemo.emplace_back();
    }

    create_dir(curDir + "\\engine\\sprite-sheet");
    create_dir(curDir + "\\engine\\sprite-sheet\\" + spriteSheet.folderName);
    create_dir(curDir + "\\engine\\sprite-sheet\\" + spriteSheet.folderName + "\\" +
               spriteSheet.fileName);
    const std::string fn = curDir + "\\engine\\sprite-sheet\\" + spriteSheet.folderName + "\\" +
            spriteSheet.fileName + "\\" + spriteSheet.fileName + "-default.bmp";
    writeSpriteSheet(fn);
}

// The common tail of createSpriteSheetFile and createCustomSpriteSheetFile:
// flips bitmapSpriteSheet.pixels into the bottom-up buffer and writes the file.
void SpriteEncoder::writeSpriteSheet(const std::string &fn)
{
    const int w = spriteSheet.width * spriteSheet.cols;
    const int w2 = getBitmapWidth(spriteSheet.width * spriteSheet.cols);
    const int h = spriteSheet.height * spriteSheet.rows;
    for (int j = 0; j < h; ++j)
        for (int i = 0; i < w; ++i)
            bitmapSpriteSheet.buffer[i + static_cast<size_t>(w2) * (h - 1 - j)] =
                    bitmapSpriteSheet.pixels[i + static_cast<size_t>(w) * j];

    std::vector<uint8_t> ms;
    append(ms, &bitmapSpriteSheet.bitmapFileHeader, sizeof(bitmapSpriteSheet.bitmapFileHeader));
    append(ms, &bitmapSpriteSheet.bitmapInfoHeader, sizeof(bitmapSpriteSheet.bitmapInfoHeader));
    append(ms, bitmapSpriteSheet.colorIndex, 17 * 4);
    append(ms, bitmapSpriteSheet.buffer.data(), bitmapSpriteSheet.buffer.size());
    write_bytes(fn, ms.data(), ms.size());

    if (previewImageMode) previewImage.load(fn);
}

void SpriteEncoder::loadBitmapPixels(const SpriteSheetSetup &ss, int idx)
{
    if (idx < 0 || idx >= MAX_SPRITES) throw Error("Sprite index out of range");

    char name[32];
    std::snprintf(name, sizeof(name), "spr%04d.bmp", idx);
    const std::string fn = ss.folderName == "team2"
            ? curDir + "\\engine\\bmp\\work\\team2\\" + name
            : curDir + "\\engine\\bmp\\work\\" + name;

    const int w = sprites[idx].width;
    const int h = sprites[idx].height;
    if (w < 0 || h < 0) throw Error("Invalid sprite size");
    const size_t size = static_cast<size_t>(w) * h;
    const int w2 = (((w - 1) / 4) + 1) * 4;
    const size_t size2 = static_cast<size_t>(w2) * h;
    bitmapSprite.buffer.assign(size2, 0);
    bitmapSprite.pixels.assign(size, 0);

    const std::vector<uint8_t> ms = read_bytes(fn);
    size_t position = 0;
    read_stream(ms, position, &bitmapSprite.bitmapFileHeader, sizeof(bitmapSprite.bitmapFileHeader));
    read_stream(ms, position, &bitmapSprite.bitmapInfoHeader, sizeof(bitmapSprite.bitmapInfoHeader));
    read_stream(ms, position, bitmapSprite.colorIndex, 17 * 4);
    read_stream(ms, position, bitmapSprite.buffer.data(), size2);

    std::string s;
    for (int r = 0; r < h; ++r) {
        if (debugMode) s.clear();
        for (int c = 0; c < w; ++c) {
            const uint8_t v = bitmapSprite.buffer[c + static_cast<size_t>(w2) * (h - 1 - r)];
            bitmapSprite.pixels[c + static_cast<size_t>(w) * r] = v;
            if (debugMode) s += int_to_hex2(v) + ' ';
        }
        if (debugMode) debugMemo.push_back(s);
    }
}

void SpriteEncoder::createBitmapSpriteSheetHeader(const SpriteSheetSetup &ss)
{
    const int w = spriteSheet.width * spriteSheet.cols;
    const int h = spriteSheet.height * spriteSheet.rows;
    const int w2 = (((w - 1) / 4) + 1) * 4;
    if (w < 0 || h < 0) throw Error("Invalid sprite sheet size");

    BITMAPFILEHEADER &f = bitmapSpriteSheet.bitmapFileHeader;
    f.bfType = 19778;
    f.bfSize = static_cast<DWORD>(w2 * h + 122);
    f.bfReserved1 = 0;
    f.bfReserved2 = 0;
    f.bfOffBits = 122;

    BITMAPINFOHEADER &info = bitmapSpriteSheet.bitmapInfoHeader;
    info.biSize = 40;
    info.biWidth = w;
    info.biHeight = h;
    info.biPlanes = 1;
    info.biBitCount = 8;
    info.biCompression = 0;
    info.biSizeImage = static_cast<DWORD>(w * h);
    info.biXPelsPerMeter = 0;
    info.biYPelsPerMeter = 0;
    info.biClrUsed = 17;
    info.biClrImportant = 17;

    const auto &colors = (ss.startIdx == 1209 || ss.startIdx == 1241) ? kPaletteAnimation
                                                                      : kPaletteGame;
    for (int i = 0; i < 17; ++i) {
        RGBQUAD &q = bitmapSpriteSheet.colorIndex[i];
        q.rgbRed = colors[i][0];
        q.rgbGreen = colors[i][1];
        q.rgbBlue = colors[i][2];
        q.rgbReserved = 0;
    }

    const size_t size = static_cast<size_t>(w + 1) * (h + 1);
    const size_t size2 = static_cast<size_t>(w2) * h;
    bitmapSpriteSheet.buffer.assign(size2, 0);
    bitmapSpriteSheet.pixels.assign(size, 0);
}

void SpriteEncoder::loadSpriteIndex()
{
    const std::vector<uint8_t> ms = read_bytes(workDir + "\\sprite.dat");
    size_t position = 0;
    read_stream(ms, position, spriteIndex, MAX_SPRITES * sizeof(uint32_t));
}

void SpriteEncoder::createLineBuffer(int h)
{
    uint8_t ba[4];

    size_t cnt = 0;
    for (int i = 0; i < sprite.width; ++i) {
        const uint8_t b = pixels.at(i + static_cast<size_t>(sprite.width) * h);
        getBitArray(b, ba);

        for (int j = 0; j <= 3; ++j) {
            // NOTE(port): bounds guard for a sprite wider than its wquads.
            if (cnt < srcLineBuffer.size()) srcLineBuffer[cnt] = ba[j];
            ++cnt;
        }
    }

    if (debugMode) {
        std::string s;
        for (int i = 0; i < sprite.wquads * 8 * 8; ++i) {
            s += int_to_str(srcLineBuffer[i]);
            if ((i + 1) % 4 == 0) s += ' ';
            if ((i + 1) % 8 == 0) s += ' ';
        }
        debugMemo.push_back(s);
    }
}

void SpriteEncoder::encodeLineBuffer()
{
    size_t cnt = 0;
    const int bitPerPlane = sprite.wquads * 8 * (8 / 4);
    for (int bpp = 3; bpp >= 0; --bpp) {
        for (int px = 0; px < bitPerPlane; ++px) {
            const size_t idx = static_cast<size_t>(bpp) + static_cast<size_t>(px) * 4;
            tarLineBuffer[cnt] = srcLineBuffer[idx];
            ++cnt;
        }
    }

    if (debugMode) {
        std::string s;
        for (int i = 0; i < sprite.wquads * 8 * 8; ++i) {
            s += int_to_str(tarLineBuffer[i]);
            if ((i + 1) % 4 == 0) s += ' ';
            if ((i + 1) % 8 == 0) s += ' ';
        }
        debugMemo.push_back(s);
    }
}

void SpriteEncoder::copyLineBufferToSpriteData(int h)
{
    const size_t line = static_cast<size_t>(sprite.wquads) * 8;
    size_t cnt = 0;
    for (size_t i = 0; i < line; ++i) {
        int bb = 0;
        for (int k = 0; k <= 7; ++k) {
            const int b = tarLineBuffer[cnt];
            if (b == 1) bb = setBit(bb, 7 - k);
            ++cnt;
        }
        sprite.data[i + line * h] = static_cast<uint8_t>(bb);
    }

    if (debugMode) {
        std::string s;
        for (size_t i = 0; i < line; ++i)
            s += int_to_hex2(sprite.data[i + line * h]) + std::string(9, ' ');
        debugMemo.push_back(s);
    }
}

void SpriteEncoder::encode()
{
    for (int h = 0; h < sprite.height; ++h) {
        createLineBuffer(h);
        encodeLineBuffer();
        copyLineBufferToSpriteData(h);
        if (debugMode) debugMemo.emplace_back();
    }
}

std::string SpriteEncoder::datFileName(const SpriteSheetSetup &sss) const
{
    if (sss.folderName == "team2") return "TEAM2.DAT";
    if (sss.startIdx < 0 || sss.startIdx >= MAX_SPRITES) throw Error("Sprite index out of range");
    return sprites[sss.startIdx].dat_filename;
}

void SpriteEncoder::close(const SpriteSheetSetup &sss)
{
    write_bytes(workDir + "\\" + datFileName(sss), cMS.data(), cMS.size());
    cMS.clear();
    cMS.shrink_to_fit();
}

void SpriteEncoder::open(const SpriteSheetSetup &sss)
{
    cMS = read_bytes(workDir + "\\" + datFileName(sss));
}

void SpriteEncoder::createCustomSpriteSheetFile(const SpriteSheetSetup &ss, const Bitmap &img,
                                                const std::string &fn)
{
    spriteSheet.width = ss.width;
    spriteSheet.height = ss.height;
    spriteSheet.cols = ss.cols;
    spriteSheet.rows = ss.rows;
    spriteSheet.folderName = ss.folderName;
    spriteSheet.fileName = ss.fileName;

    createBitmapSpriteSheetHeader(ss);

    const int w = spriteSheet.width * spriteSheet.cols;
    const int h = spriteSheet.height * spriteSheet.rows;

    // fill pixels
    for (int j = 0; j < h; ++j) {
        for (int i = 0; i < w; ++i) {
            const COLORREF p = img.pixel(i, j);
            const int r = GetRValue(p);
            const int g = GetGValue(p);
            const int b = GetBValue(p);

            int ci = 0;
            for (int k = 0; k <= 16; ++k) {
                const RGBQUAD &q = bitmapSpriteSheet.colorIndex[k];
                if (r == q.rgbRed && g == q.rgbGreen && b == q.rgbBlue) {
                    ci = k;
                    break;
                }
            }
            bitmapSpriteSheet.pixels[i + static_cast<size_t>(w) * j] = static_cast<uint8_t>(ci);
        }
    }

    // fill buffer, write
    writeSpriteSheet(curDir + "\\engine\\sprite-sheet\\" + spriteSheet.folderName + "\\" +
                     spriteSheet.fileName + "\\" + fn);
}

} // namespace gc
