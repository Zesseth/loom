// Now Playing's background: a small, blurred, slightly more colourful copy of the cover, made once per cover and drawn scaled up.
// (As a CSS filter on the whole window it was worked out again for every frame: on a computer whose graphics GTK can't use, the
// CPU did that, and the window stood still for seconds.) No GTK in here, so tests/qtfree can run it.
#pragma once

#include <algorithm>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <vector>

namespace loom::gtk {

struct Pixels {
    int width = 0, height = 0;
    std::vector<uint8_t> rgb;   // 3 bytes a pixel, rows without padding
};

// rgba: 4 bytes a pixel (R, G, B, A, premultiplied), `stride` bytes a row. The result is at most kBackdropSize on its long side.
inline constexpr int kBackdropSize = 96;

inline Pixels backdropPixels(const uint8_t *rgba, int w, int h, size_t stride)
{
    Pixels out;
    if (!rgba || w <= 0 || h <= 0)
        return out;
    const double scale = std::min(1.0, double(kBackdropSize) / std::max(w, h));
    const int W = std::max(1, int(std::lround(w * scale))), H = std::max(1, int(std::lround(h * scale)));
    // Shrink: the mean of the pixels under each new one.
    std::vector<float> px(size_t(W) * H * 3);
    for (int y = 0; y < H; ++y) {
        const int y0 = int(int64_t(y) * h / H), y1 = std::max(y0 + 1, int(int64_t(y + 1) * h / H));
        for (int x = 0; x < W; ++x) {
            const int x0 = int(int64_t(x) * w / W), x1 = std::max(x0 + 1, int(int64_t(x + 1) * w / W));
            double sum[3] = {0, 0, 0};
            for (int sy = y0; sy < y1; ++sy)
                for (int sx = x0; sx < x1; ++sx)
                    for (int c = 0; c < 3; ++c)
                        sum[c] += rgba[size_t(sy) * stride + size_t(sx) * 4 + size_t(c)];
            for (int c = 0; c < 3; ++c)
                px[(size_t(y) * W + x) * 3 + size_t(c)] = float(sum[c] / (double(y1 - y0) * (x1 - x0)));
        }
    }
    // Gaussian blur, rows then columns; the edge pixels go on past the edge, so the picture keeps its colour up to the border.
    const double sigma = std::max(W, H) * 0.05;
    const int r = std::max(1, int(std::ceil(sigma * 3)));
    std::vector<float> k(size_t(r) + 1);
    float total = 0;
    for (int i = 0; i <= r; ++i) {
        k[size_t(i)] = float(std::exp(-(i * i) / (2 * sigma * sigma)));
        total += i ? 2 * k[size_t(i)] : k[size_t(i)];
    }
    for (float &v : k)
        v /= total;
    std::vector<float> tmp(px.size());
    auto pass = [&](const std::vector<float> &from, std::vector<float> &to, bool rows) {
        for (int y = 0; y < H; ++y)
            for (int x = 0; x < W; ++x)
                for (int c = 0; c < 3; ++c) {
                    float v = 0;
                    for (int i = -r; i <= r; ++i) {
                        const int sx = rows ? std::clamp(x + i, 0, W - 1) : x, sy = rows ? y : std::clamp(y + i, 0, H - 1);
                        v += k[size_t(std::abs(i))] * from[(size_t(sy) * W + sx) * 3 + size_t(c)];
                    }
                    to[(size_t(y) * W + x) * 3 + size_t(c)] = v;
                }
    };
    pass(px, tmp, true);
    pass(tmp, px, false);
    // Saturation 1.3 (the CSS filter's matrix).
    out.width = W;
    out.height = H;
    out.rgb.resize(px.size());
    for (size_t i = 0; i < px.size(); i += 3) {
        const float grey = 0.213f * px[i] + 0.715f * px[i + 1] + 0.072f * px[i + 2];
        for (size_t c = 0; c < 3; ++c)
            out.rgb[i + c] = uint8_t(std::clamp(grey + 1.3f * (px[i + c] - grey), 0.0f, 255.0f) + 0.5f);
    }
    return out;
}

} // namespace loom::gtk
