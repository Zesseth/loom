// Now Playing's background in GTK (Backdrop.h): blurred once per cover, small, and never by a filter that runs on every frame.
#include "Harness.h"

#include "frontends/gtk/Backdrop.h"

#include <fstream>
#include <iterator>
#include <string>

using namespace loom::gtk;

namespace {
std::vector<uint8_t> halves(int w, int h, size_t stride)   // left black, right white; the padding is filled with junk
{
    std::vector<uint8_t> px(stride * size_t(h), 0x7f);
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x)
            for (int c = 0; c < 4; ++c)
                px[size_t(y) * stride + size_t(x) * 4 + size_t(c)] = c == 3 || x >= w / 2 ? 255 : 0;
    return px;
}
int red(const Pixels &p, int x, int y) { return p.rgb[(size_t(y) * size_t(p.width) + size_t(x)) * 3]; }
} // namespace

TEST_CASE(backdrop_is_small_and_soft)
{
    const auto src = halves(400, 400, 400 * 4 + 12);
    const Pixels p = backdropPixels(src.data(), 400, 400, 400 * 4 + 12);
    CHECK_EQ(p.width, kBackdropSize);
    CHECK_EQ(p.height, kBackdropSize);
    CHECK_EQ(p.rgb.size(), size_t(kBackdropSize) * kBackdropSize * 3);
    // The edge became a slope, and the picture keeps its colour up to the border.
    CHECK(red(p, 0, 0) < 3);
    CHECK(red(p, p.width - 1, p.height - 1) > 252);
    for (int x = 1; x < p.width; ++x) {
        CHECK(red(p, x, 40) >= red(p, x - 1, 40));
        CHECK(red(p, x, 40) - red(p, x - 1, 40) < 30);
    }
}

TEST_CASE(backdrop_keeps_shape_and_colour)
{
    std::vector<uint8_t> px(300 * 100 * 4);
    for (size_t i = 0; i < px.size(); i += 4) {
        px[i] = 120, px[i + 1] = 100, px[i + 2] = 80, px[i + 3] = 255;
    }
    const Pixels p = backdropPixels(px.data(), 300, 100, 300 * 4);
    CHECK_EQ(p.width, 96);
    CHECK_EQ(p.height, 32);
    CHECK(p.rgb[0] > 120 && p.rgb[2] < 80);   // a little more colour, evenly
    CHECK_EQ(int(p.rgb[0]), int(p.rgb[p.rgb.size() - 3]));
    CHECK_EQ(backdropPixels(px.data(), 1, 1, 4).rgb.size(), size_t(3));
    CHECK(backdropPixels(nullptr, 10, 10, 40).rgb.empty());
}

TEST_CASE(stylesheet_has_no_live_blur)
{
    std::ifstream f(LOOM_GTK_STYLE);
    const std::string css((std::istreambuf_iterator<char>(f)), {});
    CHECK(css.find(".np-backdrop {") != std::string::npos);
    CHECK(css.find("blur(") == std::string::npos);
}

HARNESS_MAIN()
