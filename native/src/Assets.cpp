#include "Assets.h"
#include "CharacterAnimData.h"

#include <SDL_image.h>

#include <iostream>
#include <string>
#include <vector>

namespace {
SDL_Texture* loadTextureFromCandidates(SDL_Renderer* renderer,
                                       const std::string& relativePath,
                                       const std::string& executableBase) {
    const std::vector<std::string> candidates = {
        relativePath,
        "../" + relativePath,
        "../../" + relativePath,
        executableBase + relativePath,
        executableBase + "../" + relativePath,
        executableBase + "../../" + relativePath
    };

    for (const std::string& candidate : candidates) {
        SDL_Texture* texture = IMG_LoadTexture(renderer, candidate.c_str());
        if (texture) {
            SDL_SetTextureBlendMode(texture, SDL_BLENDMODE_BLEND);
            return texture;
        }
    }
    return nullptr;
}
}

bool GameAssets::load(SDL_Renderer* renderer) {
    struct Entry {
        GameAsset id;
        const char* path;
    };

    static constexpr Entry entries[] = {
        {GameAsset::Fireboy, "GAME/sprites/DefineSprite_1058_FireBoy/1.png"},
        {GameAsset::Watergirl, "GAME/sprites/DefineSprite_560_WaterGirl/1.png"},
        {GameAsset::Ground1, "GAME/sprites/DefineSprite_982_GroundBox1/1.png"},
        {GameAsset::Ground2, "GAME/sprites/DefineSprite_979_GroundBox2/1.png"},
        {GameAsset::Ground3, "GAME/sprites/DefineSprite_976_GroundBox3/1.png"},
        {GameAsset::Ground4, "GAME/sprites/DefineSprite_973_GroundBox4/1.png"},
        {GameAsset::Ground5, "GAME/sprites/DefineSprite_970_GroundBox5/1.png"},
        {GameAsset::BlueDiamond, "GAME/sprites/DefineSprite_1114_BlueDiamond/1.png"},
        {GameAsset::RedDiamond, "GAME/sprites/DefineSprite_632_RedDiamond/1.png"},
        {GameAsset::SilverDiamond, "GAME/sprites/DefineSprite_613_SilverDiamond/1.png"},
        {GameAsset::FinishBoy, "GAME/sprites/DefineSprite_1088_FinishBoy/1.png"},
        {GameAsset::FinishGirl, "GAME/sprites/DefineSprite_1081_FinishGirl/1.png"},
        {GameAsset::Lever, "GAME/sprites/DefineSprite_894_LeverMc/1.png"},
        {GameAsset::LeverBase, "GAME/sprites/DefineSprite_896_LeverBase/1.png"},
        {GameAsset::Platform, "GAME/sprites/DefineSprite_657_Platform1/1.png"},
        {GameAsset::MovingBox, "GAME/sprites/DefineSprite_677_MovingBox/1.png"},
        {GameAsset::Button, "GAME/sprites/DefineSprite_1112_ButtonBox/1.png"},
        {GameAsset::WaterHazard, "GAME/sprites/DefineSprite_574_WaterBox/1.png"},
        {GameAsset::FireHazard, "GAME/sprites/DefineSprite_1073_FireBox/1.png"},
        {GameAsset::BlackHazard, "GAME/sprites/DefineSprite_1128_BlackBox/1.png"},
        {GameAsset::WaterHazardTriangle, "GAME/sprites/DefineSprite_567_WaterBoxTri/1.png"},
        {GameAsset::FireHazardTriangle, "GAME/sprites/DefineSprite_1066_FireBoxTri/1.png"},
        {GameAsset::BlackHazardTriangle, "GAME/sprites/DefineSprite_1121_BlackBoxTri/1.png"},
        {GameAsset::DeathFire, "GAME/sprites/DefineSprite_1100_deadFire/1.png"},
        {GameAsset::FireStairs, "GAME/sprites/DefineSprite_1012_FireBoystairs/1.png"},
        {GameAsset::WaterStairs, "GAME/sprites/DefineSprite_520_WaterGirlStairs/1.png"}
    };

    struct Animation {
        GameAsset id;
        const char* directory;
        std::size_t frameCount;
    };
    static constexpr Animation animations[] = {
        {GameAsset::DeathFire, "GAME/sprites/DefineSprite_1100_deadFire", 49},
        {GameAsset::FireStairs, "GAME/sprites/DefineSprite_1012_FireBoystairs", 25},
        {GameAsset::WaterStairs, "GAME/sprites/DefineSprite_520_WaterGirlStairs", 35},
        {GameAsset::FinishBoy, "GAME/sprites/DefineSprite_1088_FinishBoy", 22},
        {GameAsset::FinishGirl, "GAME/sprites/DefineSprite_1081_FinishGirl", 22},
        {GameAsset::WaterHazard, "GAME/sprites/DefineSprite_574_WaterBox", 10},
        {GameAsset::FireHazard, "GAME/sprites/DefineSprite_1073_FireBox", 15},
        {GameAsset::BlackHazard, "GAME/sprites/DefineSprite_1128_BlackBox", 15},
        {GameAsset::WaterHazardTriangle, "GAME/sprites/DefineSprite_567_WaterBoxTri", 15},
        {GameAsset::FireHazardTriangle, "GAME/sprites/DefineSprite_1066_FireBoxTri", 15},
        {GameAsset::BlackHazardTriangle, "GAME/sprites/DefineSprite_1121_BlackBoxTri", 15}
    };

    if ((IMG_Init(IMG_INIT_PNG) & IMG_INIT_PNG) == 0) {
        std::cerr << "SDL_image PNG initialization failed: " << IMG_GetError() << '\n';
        return false;
    }

    char* executableBasePath = SDL_GetBasePath();
    const std::string executableBase = executableBasePath ? executableBasePath : "";
    SDL_free(executableBasePath);

    bool loadedAny = false;
    for (const Entry& entry : entries) {
        const std::size_t index = static_cast<std::size_t>(entry.id);
        SDL_Texture* texture = loadTextureFromCandidates(renderer, entry.path, executableBase);
        if (!texture) {
            std::cerr << "Could not load " << entry.path << ": " << IMG_GetError() << '\n';
            continue;
        }

        textures_[index] = texture;
        animatedFrames_[index][0] = texture;
        frameCounts_[index] = 1;
        loadedAny = true;
    }

    for (const Animation& animation : animations) {
        const std::size_t index = static_cast<std::size_t>(animation.id);
        if (!animatedFrames_[index][0]) continue;

        for (std::size_t frame = 2; frame <= animation.frameCount; ++frame) {
            const std::string path = std::string(animation.directory) + "/" +
                                     std::to_string(frame) + ".png";
            SDL_Texture* texture = loadTextureFromCandidates(renderer, path, executableBase);
            if (!texture) {
                std::cerr << "Animation frame missing: " << path
                          << ": " << IMG_GetError() << '\n';
                break;
            }
            animatedFrames_[index][frame - 1] = texture;
            frameCounts_[index] = frame;
        }
    }

    // Original Fireboy / Watergirl body + head animation parts (see tools/gen_character_anim.py).
    for (const CharState* states : {fire_states, water_states}) {
        for (int s = 0; s < 5; ++s) {
            for (int l = 0; l < states[s].layerCount; ++l) {
                const CharLayer& layer = states[s].layers[l];
                for (int p = 0; p < layer.count; ++p) {
                    const char* path = layer.parts[p].path;
                    if (parts_.count(path)) continue;
                    SDL_Texture* texture = loadTextureFromCandidates(renderer, path, executableBase);
                    if (!texture) {
                        std::cerr << "Could not load character part " << path << '\n';
                        continue;
                    }
                    SDL_SetTextureScaleMode(texture, SDL_ScaleModeBest);
                    parts_[path] = texture;
                }
            }
        }
    }

    if (!loadedAny) {
        std::cerr << "No game artwork was loaded. Check that the GAME folder is beside the native folder.\n";
    }
    return loadedAny;
}

void GameAssets::destroy() {
    for (auto& entry : parts_) SDL_DestroyTexture(entry.second);
    parts_.clear();
    for (std::size_t i = 0; i < textures_.size(); ++i) {
        for (SDL_Texture*& frame : animatedFrames_[i]) {
            if (frame && (i >= textures_.size() ||
                          frame != textures_[i])) {
                SDL_DestroyTexture(frame);
            }
            frame = nullptr;
        }
        if (textures_[i]) SDL_DestroyTexture(textures_[i]);
        textures_[i] = nullptr;
        frameCounts_[i] = 0;
    }
    IMG_Quit();
}
