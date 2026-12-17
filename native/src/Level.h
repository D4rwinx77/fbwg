#pragma once

#include <box2d/box2d.h>
#include <SDL.h>
#include <vector>

class Level {
public:
    explicit Level(b2World& world);
    void render(SDL_Renderer* renderer) const;
    void collectDiamond(b2Body* diamondBody);

private:
    b2World* world_{};
    std::vector<bool> collectedDiamonds_;
};