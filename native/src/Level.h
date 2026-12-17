#pragma once

#include <box2d/box2d.h>
#include <SDL.h>
#include <vector>
#include "Assets.h"

class Level {
public:
    explicit Level(b2World& world, int levelNumber = 1);
    const b2Vec2& fireboyStart() const { return fireboyStart_; }
    const b2Vec2& watergirlStart() const { return watergirlStart_; }
    void render(SDL_Renderer* renderer, const GameAssets& assets,
                int fireDoorFrame, int waterDoorFrame) const;
    void collectDiamond(b2Body* diamondBody);
    void handleEvent(const SDL_Event& event, const b2Vec2& fireboy, const b2Vec2& watergirl);
    void update();

private:
    // Reusable mechanism builders (shared by Adventure 1-3).
    b2PrismaticJoint* addSlidePlatform(b2Body* ground, const b2Vec2& position, float halfWidth,
                                       float halfHeight, const b2Vec2& axis, float lowerLimit);
    void addButton(b2Body* ground, float x, float y, b2PrismaticJoint* linked);
    void addLever(b2Body* ground, const b2Vec2& position, b2PrismaticJoint* controlled);
    void buildAdventure2(b2Body* ground);
    void buildAdventure3(b2Body* ground);

    b2World* world_{};
    int levelNumber_{1};
    b2Vec2 fireboyStart_{2.0f,27.0f};
    b2Vec2 watergirlStart_{2.0f,23.0f};
    b2Vec2 fireboyExit_{32.0f,4.5f};
    b2Vec2 watergirlExit_{35.0f,4.5f};
    std::vector<bool> collectedDiamonds_;
    b2Body* movingBox_{};
    b2Body* slidingPlatform_{};
    b2PrismaticJoint* platformJoint_{};
    bool platformEnabled_{false};
    b2Body* leverBody_{};
    b2Vec2 leverPos_{10.0f,19.0f};
    b2PrismaticJoint* leverPlatform_{};
    b2RevoluteJoint* leverJoint_{};
    bool leverArmed_{true};
    float leverTargetAngle_{0.42f};
    struct PusherControl { b2Body* body{}; b2PrismaticJoint* joint{}; b2PrismaticJoint* linkedPlatform{}; float restY{}; bool pressed{}; };
    std::vector<PusherControl> pushers_;
    struct PlatformVisual { b2Body* body{}; float halfWidth{}; float halfHeight{}; b2Vec2 ropeAnchor{0.0f,0.0f}; bool hanging{false}; };
    std::vector<PlatformVisual> extraPlatforms_;
    struct PulleyVisual { b2Body* body{}; b2Vec2 anchor{0.0f,0.0f}; float halfWidth{}; float halfHeight{}; };
    std::vector<PulleyVisual> pulleys_;
    b2Body* pusherPlatform_{};
    b2PrismaticJoint* pusherPlatformJoint_{};
};