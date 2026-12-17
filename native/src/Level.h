#pragma once

#include <box2d/box2d.h>
#include <SDL.h>
#include <vector>

class Level {
public:
    explicit Level(b2World& world);
    void render(SDL_Renderer* renderer) const;
    void collectDiamond(b2Body* diamondBody);
    void handleEvent(const SDL_Event& event, const b2Vec2& fireboy, const b2Vec2& watergirl);

private:
    b2World* world_{};
    std::vector<bool> collectedDiamonds_;
    b2Body* movingBox_{};
    b2Body* slidingPlatform_{};
    b2PrismaticJoint* platformJoint_{};
    bool platformEnabled_{false};
};