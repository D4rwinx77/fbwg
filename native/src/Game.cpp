#include "Game.h"

#include <algorithm>
#include <cstdint>
#include <iostream>

namespace {
constexpr uintptr_t kWaterHazard = 1u;
constexpr uintptr_t kFireHazard = 2u;
constexpr uintptr_t kBlackHazard = 3u;
const b2Vec2 kFireboyStart(2.0f, 27.0f);
const b2Vec2 kWatergirlStart(2.0f, 23.0f);
constexpr int kWindowWidth = 780;
constexpr int kWindowHeight = 580;
constexpr float kFixedStep = 1.0f / 26.0f;
constexpr int kVelocityIterations = 8;
constexpr int kPositionIterations = 3;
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
    if (!hazard || !playerBody) return;

    auto* player = reinterpret_cast<Player*>(playerBody->GetUserData().pointer);
    if (!player) return;
    const uintptr_t kind = hazard->GetUserData().pointer;
    if (kind == kBlackHazard || (kind == kWaterHazard && player->kind() == Player::Kind::Fireboy)) {
        if (player->kind() == Player::Kind::Fireboy) fireboyDead = true;
        else watergirlDead = true;
    }
    if (kind == kFireHazard && player->kind() == Player::Kind::Watergirl) watergirlDead = true;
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

    world_ = std::make_unique<b2World>(b2Vec2(0.0f, 26.0f));
    world_->SetContactListener(&hazardListener_);
    level_ = std::make_unique<Level>(*world_);
    fireboy_ = std::make_unique<Player>(*world_, Player::Kind::Fireboy, kFireboyStart);
    watergirl_ = std::make_unique<Player>(*world_, Player::Kind::Watergirl, kWatergirlStart);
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
            if (hazardListener_.fireboyDead) { fireboy_->reset(kFireboyStart); hazardListener_.fireboyDead = false; }
            if (hazardListener_.watergirlDead) { watergirl_->reset(kWatergirlStart); hazardListener_.watergirlDead = false; }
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
        if (fireboy_) fireboy_->handleEvent(event);
        if (watergirl_) watergirl_->handleEvent(event);
    }
}

void Game::update(float) {
    fireboy_->update();
    watergirl_->update();
}

void Game::render() {
    SDL_SetRenderDrawColor(renderer_, 28, 30, 36, 255);
    SDL_RenderClear(renderer_);
    level_->render(renderer_);
    fireboy_->render(renderer_);
    watergirl_->render(renderer_);
    SDL_RenderPresent(renderer_);
}

void Game::shutdown() {
    fireboy_.reset();
    watergirl_.reset();
    level_.reset();
    world_.reset();
    if (renderer_) SDL_DestroyRenderer(renderer_);
    if (window_) SDL_DestroyWindow(window_);
    renderer_ = nullptr;
    window_ = nullptr;
    SDL_Quit();
}
