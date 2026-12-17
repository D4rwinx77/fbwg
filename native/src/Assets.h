#pragma once

#include <SDL.h>
#include <array>
#include <cstddef>

enum class GameAsset {
    Fireboy, Watergirl,
    Ground1, Ground2, Ground3, Ground4, Ground5,
    BlueDiamond, RedDiamond, SilverDiamond,
    FinishBoy, FinishGirl,
    Lever, LeverBase, Platform, MovingBox, Button,\n    WaterHazard, FireHazard, BlackHazard,
    Count
};

class GameAssets {
public:
    bool load(SDL_Renderer* renderer);
    void destroy();
    SDL_Texture* get(GameAsset asset) const {
        return textures_[static_cast<std::size_t>(asset)];
    }

private:
    std::array<SDL_Texture*, static_cast<std::size_t>(GameAsset::Count)> textures_{};
};
