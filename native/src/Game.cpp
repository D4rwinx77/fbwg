#include "Game.h"
#include <string>

#include <algorithm>
#include <cstdint>
#include <iostream>

namespace {
constexpr uintptr_t kWaterHazard = 1u;
constexpr uintptr_t kFireHazard = 2u;
constexpr uintptr_t kBlackHazard = 3u;
constexpr uintptr_t kBlueDiamond = 11u;
constexpr uintptr_t kRedDiamond = 12u;
constexpr uintptr_t kSilverDiamond = 13u;
constexpr uintptr_t kFireboyExit = 21u;
constexpr uintptr_t kWatergirlExit = 22u;
const b2Vec2 kFireboyStart(2.0f, 27.0f);
const b2Vec2 kWatergirlStart(2.0f, 23.0f);
constexpr int kWindowWidth = 780;
constexpr int kWindowHeight = 580;
constexpr float kFixedStep = 1.0f / 26.0f;
constexpr int kVelocityIterations = 8;
constexpr int kPositionIterations = 3;

void drawSpriteAt(SDL_Renderer* renderer, SDL_Texture* texture,
                    const b2Vec2& position, float maxWidth, float maxHeight) {
    if (!texture) return;
    int sourceWidth = 0;
    int sourceHeight = 0;
    SDL_QueryTexture(texture, nullptr, nullptr, &sourceWidth, &sourceHeight);
    const float scale = std::min(
        maxWidth / static_cast<float>(std::max(sourceWidth, 1)),
        maxHeight / static_cast<float>(std::max(sourceHeight, 1)));
    const int width = std::max(1, static_cast<int>(sourceWidth * scale));
    const int height = std::max(1, static_cast<int>(sourceHeight * scale));
    const int cx = static_cast<int>(position.x * 20.0f);
    const int cy = static_cast<int>(position.y * 20.0f);
    SDL_Rect destination{cx - width / 2, cy - height / 2, width, height};
    SDL_RenderCopy(renderer, texture, nullptr, &destination);
}

void drawDigit(SDL_Renderer* renderer, int x, int y, int digit) {
    static constexpr unsigned char glyphs[10][5] = {
        {7,5,5,5,7}, {2,6,2,2,7}, {7,1,7,4,7}, {7,1,7,1,7}, {5,5,7,1,1},
        {7,4,7,1,7}, {7,4,7,5,7}, {7,1,1,1,1}, {7,5,7,5,7}, {7,5,7,1,7}
    };
    SDL_Rect pixel{0,0,2,2};
    for (int row=0; row<5; ++row) {
        for (int col=0; col<3; ++col) {
            if (glyphs[digit][row] & (1u << (2-col))) {
                pixel.x=x+col*3;
                pixel.y=y+row*3;
                SDL_RenderFillRect(renderer,&pixel);
            }
        }
    }
}

void drawCounter(SDL_Renderer* renderer, int x, int y, SDL_Color color, int count) {
    SDL_SetRenderDrawColor(renderer,color.r,color.g,color.b,255);
    SDL_RenderDrawLine(renderer,x+5,y,x+10,y+5);
    SDL_RenderDrawLine(renderer,x+10,y+5,x+5,y+10);
    SDL_RenderDrawLine(renderer,x+5,y+10,x,y+5);
    SDL_RenderDrawLine(renderer,x,y+5,x+5,y);
    SDL_SetRenderDrawColor(renderer,245,245,245,255);
    count=std::clamp(count,0,99);
    if (count>=10) drawDigit(renderer,x+17,y+1,count/10);
    drawDigit(renderer,x+(count>=10?26:17),y+1,count%10);
}

void drawCompletionText(SDL_Renderer* renderer, int x, int y) {
    // Compact 5x7 bitmap font for the completion banner.
    struct Glyph { char character; unsigned char rows[7]; };
    static constexpr Glyph font[] = {
        {'A',{14,17,17,31,17,17,17}}, {'C',{14,17,16,16,16,17,14}},
        {'E',{31,16,16,30,16,16,31}}, {'L',{16,16,16,16,16,16,31}},
        {'M',{17,27,21,21,17,17,17}}, {'N',{17,25,25,21,19,19,17}},
        {'O',{14,17,17,17,17,17,14}}, {'P',{30,17,17,30,16,16,16}},
        {'T',{31,4,4,4,4,4,4}}, {' ' ,{0,0,0,0,0,0,0}}
    };
    const char* message = "LEVEL COMPLETE";
    SDL_SetRenderDrawColor(renderer,245,250,245,255);
    for (const char* cursor=message; *cursor; ++cursor) {
        const Glyph* glyph=nullptr;
        for (const auto& candidate : font) {
            if (candidate.character==*cursor) { glyph=&candidate; break; }
        }
        if (glyph) {
            for (int row=0; row<7; ++row) {
                for (int col=0; col<5; ++col) {
                    if (glyph->rows[row] & (1u << (4-col))) {
                        SDL_Rect pixel{x+col*2,y+row*2,2,2};
                        SDL_RenderFillRect(renderer,&pixel);
                    }
                }
            }
        }
        x += 12;
    }
}
}

void HazardContactListener::BeginContact(b2Contact* contact) {
    b2Fixture* a = contact->GetFixtureA();
    b2Fixture* b = contact->GetFixtureB();
    b2Fixture* hazard = nullptr;
    b2Body* playerBody = nullptr;
    const uintptr_t tagA = a->GetUserData().pointer;
    const uintptr_t tagB = b->GetUserData().pointer;

    if (tagA >= kWaterHazard && tagA <= kBlackHazard) { hazard = a; playerBody = b->GetBody(); }
    else if (tagB >= kWaterHazard && tagB <= kBlackHazard) { hazard = b; playerBody = a->GetBody(); }
    if (hazard && playerBody) {
        auto* player = reinterpret_cast<Player*>(playerBody->GetUserData().pointer);
        if (player) {
            const uintptr_t kind = hazard->GetUserData().pointer;
            if (kind == kBlackHazard ||
                (kind == kWaterHazard && player->kind() == Player::Kind::Fireboy)) {
                if (player->kind() == Player::Kind::Fireboy) fireboyDead = true;
                else watergirlDead = true;
            }
            if (kind == kFireHazard && player->kind() == Player::Kind::Watergirl) {
                watergirlDead = true;
            }
        }
    }

    auto updateExitContact = [](uintptr_t tag, b2Fixture* other, int& fireCount, int& waterCount) {
        if (tag != kFireboyExit && tag != kWatergirlExit) return;
        auto* player = reinterpret_cast<Player*>(other->GetBody()->GetUserData().pointer);
        if (!player) return;
        if (tag == kFireboyExit && player->kind() == Player::Kind::Fireboy) ++fireCount;
        if (tag == kWatergirlExit && player->kind() == Player::Kind::Watergirl) ++waterCount;
    };
    updateExitContact(tagA,b,fireboyExitContacts,watergirlExitContacts);
    updateExitContact(tagB,a,fireboyExitContacts,watergirlExitContacts);

    auto collectFrom = [this](b2Fixture* diamondFixture, b2Fixture* otherFixture) {
        const uintptr_t diamondTag = diamondFixture->GetUserData().pointer;
        if (diamondTag < kBlueDiamond || diamondTag > kSilverDiamond) return;
        auto* player = reinterpret_cast<Player*>(otherFixture->GetBody()->GetUserData().pointer);
        if (!player) return;

        const bool allowed =
            (diamondTag == kBlueDiamond && player->kind() == Player::Kind::Watergirl) ||
            (diamondTag == kRedDiamond && player->kind() == Player::Kind::Fireboy) ||
            diamondTag == kSilverDiamond;
        if (!allowed) return;

        b2Body* diamondBody = diamondFixture->GetBody();
        if (std::find(collectedDiamonds.begin(),collectedDiamonds.end(),diamondBody) != collectedDiamonds.end()) return;
        collectedDiamonds.push_back(diamondBody);

        if (diamondTag == kBlueDiamond) ++blueCount;
        else if (diamondTag == kRedDiamond) ++redCount;
        else ++silverCount;
    };
    collectFrom(a,b);
    collectFrom(b,a);
}

void HazardContactListener::EndContact(b2Contact* contact) {
    b2Fixture* a = contact->GetFixtureA();
    b2Fixture* b = contact->GetFixtureB();
    const uintptr_t tagA = a->GetUserData().pointer;
    const uintptr_t tagB = b->GetUserData().pointer;

    auto updateExitContact = [](uintptr_t tag, b2Fixture* other, int& fireCount, int& waterCount) {
        if (tag != kFireboyExit && tag != kWatergirlExit) return;
        auto* player = reinterpret_cast<Player*>(other->GetBody()->GetUserData().pointer);
        if (!player) return;
        if (tag == kFireboyExit && player->kind() == Player::Kind::Fireboy) fireCount = std::max(0,fireCount-1);
        if (tag == kWatergirlExit && player->kind() == Player::Kind::Watergirl) waterCount = std::max(0,waterCount-1);
    };
    updateExitContact(tagA,b,fireboyExitContacts,watergirlExitContacts);
    updateExitContact(tagB,a,fireboyExitContacts,watergirlExitContacts);
}

bool Game::initialize() {
    if (SDL_Init(SDL_INIT_VIDEO | SDL_INIT_EVENTS) != 0) {
        std::cerr << "SDL_Init failed: " << SDL_GetError() << '\n';
        return false;
    }

    window_ = SDL_CreateWindow(
        "Fireboy & Watergirl — Native C++",
        SDL_WINDOWPOS_CENTERED, SDL_WINDOWPOS_CENTERED,
        kWindowWidth, kWindowHeight, SDL_WINDOW_SHOWN
    );
    if (!window_) {
        std::cerr << "SDL_CreateWindow failed: " << SDL_GetError() << '\n';
        shutdown();
        return false;
    }

    renderer_ = SDL_CreateRenderer(window_, -1, SDL_RENDERER_ACCELERATED | SDL_RENDERER_PRESENTVSYNC);
    if (!renderer_) renderer_ = SDL_CreateRenderer(window_, -1, SDL_RENDERER_SOFTWARE);
    if (!renderer_) {
        std::cerr << "SDL_CreateRenderer failed: " << SDL_GetError() << '\n';
        shutdown();
        return false;
    }

    assets_.load(renderer_);
    loadLevel(1);
    running_ = true;
    return true;
}

void Game::run() {
    Uint64 previous = SDL_GetPerformanceCounter();
    float accumulator = 0.0f;

    while (running_) {
        processEvents();
        const Uint64 now = SDL_GetPerformanceCounter();
        const float frameTime = static_cast<float>(now - previous) /
            static_cast<float>(SDL_GetPerformanceFrequency());
        previous = now;
        accumulator += std::min(frameTime, 0.25f);

        while (accumulator >= kFixedStep) {
            update(kFixedStep);
            world_->Step(kFixedStep, kVelocityIterations, kPositionIterations);
            level_->update();

            // Original doors open while their matching character stands at the exit,
            // then close again when that character leaves.
            fireDoorFrame_ = std::clamp(
                fireDoorFrame_ + (hazardListener_.fireboyExitContacts > 0 ? 1 : -1), 0, 21);
            waterDoorFrame_ = std::clamp(
                waterDoorFrame_ + (hazardListener_.watergirlExitContacts > 0 ? 1 : -1), 0, 21);

            if (finishSequenceFrame_ < 0 &&
                hazardListener_.fireboyExitContacts > 0 &&
                hazardListener_.watergirlExitContacts > 0 &&
                fireDoorFrame_ >= 21 && waterDoorFrame_ >= 21) {
                fireboyFinishPosition_ = fireboy_->body()->GetPosition();
                watergirlFinishPosition_ = watergirl_->body()->GetPosition();
                fireboy_->freeze();
                watergirl_->freeze();
                finishSequenceFrame_ = 0;
            } else if (finishSequenceFrame_ >= 0 && finishSequenceFrame_ < 34) {
                ++finishSequenceFrame_;
            }

            for (b2Body* diamond : hazardListener_.collectedDiamonds) {
                level_->collectDiamond(diamond);
            }
            hazardListener_.collectedDiamonds.clear();

            if (hazardListener_.fireboyDead) {
                fireboy_->startDeath();
                hazardListener_.fireboyDead = false;
            }
            if (hazardListener_.watergirlDead) {
                watergirl_->startDeath();
                hazardListener_.watergirlDead = false;
            }
            if (fireboy_->deathAnimationFinished()) {
                fireboy_->reset(level_->fireboyStart());
            }
            if (watergirl_->deathAnimationFinished()) {
                watergirl_->reset(level_->watergirlStart());
            }

            if (!levelComplete_ && hazardListener_.fireboyExitContacts > 0 &&
                hazardListener_.watergirlExitContacts > 0) {
                levelComplete_ = true;
                SDL_SetWindowTitle(window_,(std::string("Fireboy & Watergirl — Adventure ") +
                    std::to_string(currentLevel_) + (currentLevel_ < kLevelCount
                        ? " Complete! Press N" : " Complete!")).c_str());
            }
            accumulator -= kFixedStep;
        }
        render();
    }
}

void Game::processEvents() {
    SDL_Event event;
    while (SDL_PollEvent(&event)) {
        if (event.type == SDL_QUIT) running_ = false;
        if (event.type == SDL_KEYDOWN && event.key.keysym.sym == SDLK_ESCAPE) running_ = false;
        if (event.type == SDL_KEYDOWN && event.key.keysym.sym == SDLK_n &&
            levelComplete_ && finishSequenceFrame_ >= 34 && currentLevel_ < kLevelCount) {
            loadLevel(currentLevel_ + 1);
            continue;
        }
        if (fireboy_) fireboy_->handleEvent(event);
        if (watergirl_) watergirl_->handleEvent(event);
        if (finishSequenceFrame_ < 0 && level_ && fireboy_ && watergirl_) {
            level_->handleEvent(event,fireboy_->body()->GetPosition(),watergirl_->body()->GetPosition());
        }
    }
}

void Game::loadLevel(int levelNumber) {
    fireboy_.reset();
    watergirl_.reset();
    level_.reset();
    world_.reset();

    hazardListener_.fireboyDead = false;
    hazardListener_.watergirlDead = false;
    hazardListener_.blueCount = 0;
    hazardListener_.redCount = 0;
    hazardListener_.silverCount = 0;
    hazardListener_.fireboyExitContacts = 0;
    hazardListener_.watergirlExitContacts = 0;
    hazardListener_.collectedDiamonds.clear();
    levelComplete_ = false;
    currentLevel_ = levelNumber;
    fireDoorFrame_ = 0;
    waterDoorFrame_ = 0;
    finishSequenceFrame_ = -1;
    world_ = std::make_unique<b2World>(b2Vec2(0.0f,26.0f));
    world_->SetContactListener(&hazardListener_);
    level_ = std::make_unique<Level>(*world_,currentLevel_);
    fireboy_ = std::make_unique<Player>(*world_,Player::Kind::Fireboy,level_->fireboyStart());
    watergirl_ = std::make_unique<Player>(*world_,Player::Kind::Watergirl,level_->watergirlStart());
    SDL_SetWindowTitle(window_,(std::string("Fireboy & Watergirl — Adventure ") +
        std::to_string(currentLevel_)).c_str());
}

void Game::update(float) {
    fireboy_->update();
    watergirl_->update();
}

void Game::render() {
    SDL_SetRenderDrawColor(renderer_, 28, 30, 36, 255);
    SDL_RenderClear(renderer_);
    level_->render(renderer_,assets_,fireDoorFrame_,waterDoorFrame_);
    if (finishSequenceFrame_ < 0) {
        fireboy_->render(renderer_,assets_);
        watergirl_->render(renderer_,assets_);
    } else {
        const int fireFrame = std::min(finishSequenceFrame_, 24);
        const int waterFrame = std::min(finishSequenceFrame_, 34);
        drawSpriteAt(renderer_,assets_.getAnimated(GameAsset::FireStairs,
            static_cast<Uint32>(fireFrame)),fireboyFinishPosition_,34.0f,42.0f);
        drawSpriteAt(renderer_,assets_.getAnimated(GameAsset::WaterStairs,
            static_cast<Uint32>(waterFrame)),watergirlFinishPosition_,34.0f,42.0f);
    }

    drawCounter(renderer_,12,12,SDL_Color{50,170,250,255},hazardListener_.blueCount);
    drawCounter(renderer_,58,12,SDL_Color{245,60,60,255},hazardListener_.redCount);
    drawCounter(renderer_,104,12,SDL_Color{225,230,240,255},hazardListener_.silverCount);
    if (levelComplete_) {
        SDL_SetRenderDrawColor(renderer_,20,76,43,245);
        SDL_Rect banner{282,8,216,30};
        SDL_RenderFillRect(renderer_,&banner);
        SDL_SetRenderDrawColor(renderer_,105,205,130,255);
        SDL_RenderDrawRect(renderer_,&banner);
        drawCompletionText(renderer_,306,15);
        if (currentLevel_ < kLevelCount) {
            SDL_SetRenderDrawColor(renderer_,245,250,245,255);
            SDL_RenderDrawLine(renderer_,383,43,383,51);
            SDL_RenderDrawLine(renderer_,383,43,390,51);
            SDL_RenderDrawLine(renderer_,390,43,390,51);
        }
    }
    SDL_RenderPresent(renderer_);
}

void Game::shutdown() {
    fireboy_.reset();
    watergirl_.reset();
    level_.reset();
    world_.reset();
    assets_.destroy();
    if (renderer_) SDL_DestroyRenderer(renderer_);
    if (window_) SDL_DestroyWindow(window_);
    renderer_ = nullptr;
    window_ = nullptr;
    SDL_Quit();
}