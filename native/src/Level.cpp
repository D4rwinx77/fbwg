#include "Level.h"

namespace {
constexpr float kPixelsPerUnit = 20.0f;
}

Level::Level(b2World& world) : world_(&world) {
    // Temporary collision test room. Replaced by the exact Adventure 1 LevelArray
    // once the ActionScript tile map has been normalized into native level data.
    b2BodyDef groundDef;
    b2Body* ground = world.CreateBody(&groundDef);

    b2PolygonShape floorShape;
    floorShape.SetAsBox(19.0f, 0.5f, b2Vec2(19.0f, 28.0f), 0.0f);
    ground->CreateFixture(&floorShape, 0.0f);

    b2PolygonShape leftWall;
    leftWall.SetAsBox(0.5f, 14.0f, b2Vec2(0.5f, 14.0f), 0.0f);
    ground->CreateFixture(&leftWall, 0.0f);

    b2PolygonShape rightWall;
    rightWall.SetAsBox(0.5f, 14.0f, b2Vec2(37.5f, 14.0f), 0.0f);
    ground->CreateFixture(&rightWall, 0.0f);

    visibleTiles_.push_back({0, 550, 760, 20});
    visibleTiles_.push_back({0, 0, 20, 560});
    visibleTiles_.push_back({740, 0, 20, 560});
}

void Level::render(SDL_Renderer* renderer) const {
    SDL_SetRenderDrawColor(renderer, 92, 64, 42, 255);
    for (const SDL_Rect& tile : visibleTiles_) SDL_RenderFillRect(renderer, &tile);
}
