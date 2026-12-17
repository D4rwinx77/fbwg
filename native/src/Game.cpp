#include "Game.h"

#include <algorithm>
#include <iostream>

namespace {
constexpr int kWindowWidth = 760;
constexpr int kWindowHeight = 560;
constexpr float kFixedStep = 1.0f / 26.0f;
constexpr int kVelocityIterations = 8;
constexpr int kPositionIterations = 3;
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
    level_ = std::make_unique<Level>(*world_);
    fireboy_ = std::make_unique<Player>(*world_, Player::Kind::Fireboy, b2Vec2(3.0f, 24.0f));
    watergirl_ = std::make_unique<Player>(*world_, Player::Kind::Watergirl, b2Vec2(5.0f, 24.0f));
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
