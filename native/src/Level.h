#pragma once

#include <box2d/box2d.h>
#include <SDL.h>
#include <vector>

class Level {
public:
    explicit Level(b2World& world);
    void render(SDL_Renderer* renderer) const;

private:
    b2World* world_{};
    std::vector<SDL_Rect> visibleTiles_;
};
