#pragma once

#include <box2d/box2d.h>
#include <SDL.h>
#include "Assets.h"

class Player {
public:
    enum class Kind { Fireboy, Watergirl };

    Player(b2World& world, Kind kind, const b2Vec2& start);
    void handleEvent(const SDL_Event& event);
    void update();
    void render(SDL_Renderer* renderer, const GameAssets& assets) const;
    void startDeath();
    void freeze() { body_->SetLinearVelocity(b2Vec2_zero); body_->SetEnabled(false); }
    bool deathAnimationFinished() const { return dying_ && deathFrame_ >= 32; }
    void reset(const b2Vec2& position);

    b2Body* body() const { return body_; }
    Kind kind() const { return kind_; }

private:
    b2World* world_{};
    b2Body* body_{};
    b2Fixture* feetFixture_{};
    Kind kind_{};
    bool left_{false};
    bool right_{false};
    bool jumpHeld_{false};
    bool jumpQueued_{false};
    bool grounded_{false};
    bool dying_{false};
    int deathFrame_{0};
    Uint32 animTick_{0};
};
