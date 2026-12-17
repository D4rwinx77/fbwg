#pragma once

#include <SDL.h>
#include <array>
#include <cstddef>

enum class GameAsset {
    Fireboy, Watergirl,
    Ground1, Ground2, Ground3, Ground4, Ground5,
    BlueDiamond, RedDiamond, SilverDiamond,
    FinishBoy, FinishGirl,
    Lever, LeverBase, Platform, MovingBox, Button,
    WaterHazard, FireHazard, BlackHazard,
    WaterHazardTriangle, FireHazardTriangle, BlackHazardTriangle,
    DeathFire, FireStairs, WaterStairs,
    Count
};

class GameAssets {
public:
    bool load(SDL_Renderer* renderer);
    void destroy();
    SDL_Texture* get(GameAsset asset) const {
        return textures_[static_cast<std::size_t>(asset)];
    }
    SDL_Texture* getAnimated(GameAsset asset, Uint32 frameNumber) const {
        const std::size_t index = static_cast<std::size_t>(asset);
        const std::size_t count = frameCounts_[index];
        if (count == 0) return nullptr;
        return animatedFrames_[index][frameNumber % count];
    }
    SDL_Texture* getFrame(GameAsset asset, std::size_t frameIndex) const {
        const std::size_t index = static_cast<std::size_t>(asset);
        const std::size_t count = frameCounts_[index];
        if (count == 0) return nullptr;
        if (frameIndex >= count) frameIndex = count - 1;
        return animatedFrames_[index][frameIndex];
    }

private:
    static constexpr std::size_t kMaxAnimationFrames = 50;
    std::array<SDL_Texture*, static_cast<std::size_t>(GameAsset::Count)> textures_{};
    std::array<std::array<SDL_Texture*, kMaxAnimationFrames>,
               static_cast<std::size_t>(GameAsset::Count)> animatedFrames_{};
    std::array<std::size_t, static_cast<std::size_t>(GameAsset::Count)> frameCounts_{};
};
