// pitch_encoder.cpp -- TPitchEncoder and TPaletteChanger (analysis_u.pas).
#include "pitch_encoder.h"

#include "adboard.h"
#include "project.h"
#include "rtl.h"
#include "shadow.h"

namespace gc {

PitchEncoder gPitchEncoder;
PaletteChanger gPaletteChanger;

namespace {

std::string layer_dir(const PitchLayerSetup &pls)
{
    return gCurDir + "\\engine\\component\\" + pls.folder + "\\" + pls.subFolder + "\\" +
           pls.subFolder + "-";
}

// A layer smaller than the pitch (a texture) repeated over the playing area.
void tile(Bitmap &target, const Bitmap &bmp, int size, int cols, int rows)
{
    for (int j = 0; j < rows; ++j)
        for (int i = 0; i < cols; ++i)
            target.transparent_blt(i * size, 16 * 4 + j * size, size, size, bmp, 0, 0, size, size,
                                   RGB(112, 144, 0));
}

void blt_crowd(Bitmap &target, const Bitmap &bmp)
{
    target.bit_blt(0, 0, 672, 16, bmp, 0, 0);
    target.transparent_blt(0, 16, 672, 880 - 16, bmp, 0, 16, 672, 880 - 16, RGB(112, 144, 0));
}

void replace_shadow_color(Bitmap &bmp, const PitchLayerSetup &pls)
{
    if (gShadowMaker.layerCheck(pls)) {
        gShadowMaker.setup(pls);
        gShadowMaker.load();
        gShadowMaker.replaceShadowColorInBitmap(bmp, gShadowMaker.shadowColor);
    }
}

void redraw_adboards(const PitchLayerSetup &pls)
{
    // change shadow color of adboards
    if (pos("adboards-", pls.subFolder) > 0) {
        gAdboardEncoder.setup(pls);
        gAdboardEncoder.load();
        gAdboardEncoder.draw();
        gAdboardEncoder.save();
    }
}

} // namespace

std::string getUncoloredName(const std::string &a)
{
    const int p = pos("[", a);
    return p > 0 ? copy_str(a, 1, p - 2) : a;
}

// --- TPitchEncoder -------------------------------------------------------

void PitchEncoder::init() { bmpRender.clear(); }

void PitchEncoder::close() { bmpRender.clear(); }

void PitchEncoder::clear() { bmpRender.load(gCurDir + "\\engine\\component\\blank.bmp"); }

void PitchEncoder::reset() { bmpRender.clear(); }

void PitchEncoder::render(int lIdx, PitchLayerSetup pls)
{
    std::string fn = layer_dir(pls) + getUncoloredName(pls.selectedFile) + ".bmp";
    if (!file_exists(fn)) {
        host().show_message("File not found: " + fn);
        return;
    }

    Bitmap bmp;
    bmp.load(fn);

    // Adjust object shadow color (outer-1, adboards*, benches, bench-staffs,
    // crowd, staffs-top, staffs-bottom): change the colour to that of pixel
    // (0, 0) of the outer-1 layer.
    auto adjust_object_shadow = [&] {
        if (!gShadowMaker.layerCheckForAdjustColor(pls)) return;
        gShadowMaker.setup(pls);
        gShadowMaker.load();

        gShadowMaker.adjustColor();
        gShadowMaker.setup(pls);
        gShadowMaker.save(lIdx, false);
        pls = gShadowMaker.pitchLayerSetup;
        fn = layer_dir(pls) + pls.selectedFile + ".bmp";
        bmp.load(fn);

        host().update_pitch_layer_item(lIdx);
    };

    if (bmp.width() == 672) {
        // for `field\crowd`
        if (pls.subFolder == "crowd") {
            if (gAdjustObjectShadowColor) adjust_object_shadow();
            replace_shadow_color(bmp, pls);
            blt_crowd(bmpRender, bmp);
        } else {
            if (gAdjustObjectShadowColor) {
                adjust_object_shadow();
                redraw_adboards(pls);
            }
            replace_shadow_color(bmp, pls);
            bmpRender.transparent_blt(0, 0, 672, 880, bmp, 0, 0, 672, 880, RGB(112, 144, 0));
        }
    }
    // for `background\pattern-1`
    else if (bmp.width() == 96) {
        tile(bmpRender, bmp, 96, 7, 9);
    } else {
        tile(bmpRender, bmp, 64, 11, 14);
    }
}

void PitchEncoder::renderMute(int pIdx, int lIdx, PitchLayerSetup pls)
{
    // load layer .bmp file
    std::string fn = layer_dir(pls) + pls.selectedFile + ".bmp";
    if (!file_exists(fn)) {
        host().show_message("File not found: " + fn);
        gAdjustObjectShadowColor = false;
        return;
    }
    Bitmap bmp;
    bmp.load(fn);

    if (bmp.width() == 672) {
        // Adjust object shadow color: see render.
        if (gAdjustObjectShadowColor) {
            if (gShadowMaker.layerCheckForAdjustColor(pls)) {
                gShadowMaker.setup(pls);
                gShadowMaker.load();

                gShadowMaker.adjustColor();
                gShadowMaker.setup(pls);
                gShadowMaker.saveMute(pIdx, lIdx, false);
                pls = gShadowMaker.pitchLayerSetup;
                fn = layer_dir(pls) + pls.selectedFile + ".bmp";
                bmp.load(fn);
            }
            redraw_adboards(pls);
        }

        replace_shadow_color(bmp, pls);

        // for `field\crowd`
        if (pls.subFolder == "crowd")
            blt_crowd(bmpRender, bmp);
        else
            bmpRender.transparent_blt(0, 0, 672, 880, bmp, 0, 0, 672, 880, RGB(112, 144, 0));
    }
    // for `background\pattern-1`
    else if (bmp.width() == 96) {
        tile(bmpRender, bmp, 96, 7, 9);
    } else {
        tile(bmpRender, bmp, 64, 11, 14);
    }
}

void PitchEncoder::putFlags()
{
    const struct { const char *file; int x, y; } flags[] = {
            {"flag-1.bmp", 78, 122},
            {"flag-2.bmp", 587, 122},
            {"flag-3.bmp", 587, 763},
            {"flag-4.bmp", 78, 763},
    };
    Bitmap bmp;
    for (const auto &f : flags) {
        bmp.load(gCurDir + "\\engine\\component\\" + f.file);
        bmpRender.transparent_blt(f.x, f.y, 7, 11, bmp, 0, 0, 7, 11, RGB(112, 144, 0));
    }
}

// --- TPaletteChanger -----------------------------------------------------

void PaletteChanger::load()
{
    const bool improved = gProject.improvedPitchPalette != 0;
    const char *const files[7] = {
            "normal.bmp",
            improved ? "soft-improved.bmp" : "soft.bmp",
            "hard.bmp",
            "dry.bmp",
            improved ? "wet-improved.bmp" : "wet.bmp",
            "frozen.bmp",
            "muddy.bmp",
    };
    Bitmap bmp;
    for (int i = 0; i < 7; ++i) {
        bmp.load(gCurDir + "\\engine\\palettes\\" + files[i]);
        pitchPalettes[i] = bmp.palette();
    }
}

void PaletteChanger::setPalette(Bitmap &bmp, int idx)
{
    // NOTE(port): ignore an index outside the table (an unselected combo box).
    if (idx < 0 || idx >= 7) return;
    bmp.set_palette(pitchPalettes[idx]);
}

} // namespace gc
