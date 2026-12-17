#include "Assets.h"

#include <SDL_image.h>

#include <iostream>
#include <string>
#include <vector>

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
        {GameAsset::BlackHazard, "GAME/sprites/DefineSprite_1128_BlackBox/1.png"}
    };

    if ((IMG_Init(IMG_INIT_PNG) & IMG_INIT_PNG) == 0) {
        std::cerr << "SDL_image PNG initialization failed: " << IMG_GetError() << '\n';
        return false;
    }

    const char* executableBase = SDL_GetBasePath();
    const std::string base = executableBase ? executableBase : "";
    if (executableBase) SDL_free(const_cast<char*>(executableBase));

    bool loadedAny = false;
    for (const Entry& entry : entries) {
        const std::string relative(entry.path);
        const std::vector<std::string> candidates = {
            relative,
            "../" + relative,
            "../../" + relative,
            base + relative,
            base + "../" + relative,
            base + "../../" + relative
        };

        SDL_Texture* texture = nullptr;
        std::string loadedPath;
        for (const std::string& candidate : candidates) {
            texture = IMG_LoadTexture(renderer, candidate.c_str());
            if (texture) {
                loadedPath = candidate;
                break;
            }
        }

        if (!texture) {
            std::cerr << "Could not load " << entry.path
                      << ": " << IMG_GetError() << '\n';
            continue;
        }

        SDL_SetTextureBlendMode(texture, SDL_BLENDMODE_BLEND);
        textures_[static_cast<std::size_t>(entry.id)] = texture;
        loadedAny = true;
    }

    if (!loadedAny) {
        std::cerr << "No game artwork was loaded. Check that the GAME folder is beside the native folder.\n";
    }
    return loadedAny;
}

void GameAssets::destroy() {
    for (SDL_Texture*& texture : textures_) {
        if (texture) SDL_DestroyTexture(texture);
        texture = nullptr;
    }
    IMG_Quit();
}
