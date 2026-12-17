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
    void update();

private:
    b2World* world_{};
    std::vector<bool> collectedDiamonds_;
    b2Body* movingBox_{};
    b2Body* slidingPlatform_{};
    b2PrismaticJoint* platformJoint_{};
    bool platformEnabled_{false};
    b2Body* leverBody_{};
    b2RevoluteJoint* leverJoint_{};
    bool leverArmed_{true};
    float leverTargetAngle_{0.42f};
    struct PusherControl { b2Body* body{}; b2PrismaticJoint* joint{}; float restY{}; bool pressed{}; };
    std::vector<PusherControl> pushers_;
    b2Body* pusherPlatform_{};
    b2PrismaticJoint* pusherPlatformJoint_{};
};