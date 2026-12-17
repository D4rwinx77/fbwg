#pragma once

#include <SDL.h>
#include <box2d/box2d.h>
#include <memory>
#include <vector>

#include "Assets.h"
#include "Level.h"
#include "Player.h"

class HazardContactListener final : public b2ContactListener {
public:
    bool fireboyDead{false};
    bool watergirlDead{false};
    int blueCount{0};
    int redCount{0};
    int silverCount{0};
    int fireboyExitContacts{0};
    int watergirlExitContacts{0};
    std::vector<b2Body*> collectedDiamonds;

    void BeginContact(b2Contact* contact) override;
    void EndContact(b2Contact* contact) override;
};

inline constexpr int kLevelCount = 3;

class Game {
public:
    bool initialize();
    void run();
    void shutdown();

private:
    void processEvents();
    void update(float deltaSeconds);
    void render();
    void loadLevel(int levelNumber);

    SDL_Window* window_{};
    SDL_Renderer* renderer_{};
    bool running_{false};
    bool levelComplete_{false};
    int currentLevel_{1};
    int fireDoorFrame_{0};
    int waterDoorFrame_{0};
    int finishSequenceFrame_{-1};
    b2Vec2 fireboyFinishPosition_{0.0f,0.0f};
    b2Vec2 watergirlFinishPosition_{0.0f,0.0f};
    HazardContactListener hazardListener_;
    GameAssets assets_;
    std::unique_ptr<b2World> world_;
    std::unique_ptr<Level> level_;
    std::unique_ptr<Player> fireboy_;
    std::unique_ptr<Player> watergirl_;
};