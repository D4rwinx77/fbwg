#pragma once

#include <SDL.h>
#include <box2d/box2d.h>
#include <memory>

#include "Level.h"
#include "Player.h"

class HazardContactListener final : public b2ContactListener {
public:
    bool fireboyDead{false};
    bool watergirlDead{false};
    void BeginContact(b2Contact* contact) override;
};

class Game {
public:
    bool initialize();
    void run();
    void shutdown();

private:
    void processEvents();
    void update(float deltaSeconds);
    void render();

    SDL_Window* window_{};
    SDL_Renderer* renderer_{};
    bool running_{false};
    HazardContactListener hazardListener_;
    std::unique_ptr<b2World> world_;
    std::unique_ptr<Level> level_;
    std::unique_ptr<Player> fireboy_;
    std::unique_ptr<Player> watergirl_;
};
