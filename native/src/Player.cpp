#include "Player.h"

#include <algorithm>

namespace {
constexpr float kPlayerRadius = 0.5f;
constexpr float kMaxSpeed = 7.0f;
constexpr float kJumpSpeed = 13.5f;
constexpr float kPixelsPerUnit = 20.0f;
}

Player::Player(b2World& world, Kind kind, const b2Vec2& start)
    : world_(&world), kind_(kind) {
    b2BodyDef bodyDef;
    bodyDef.type = b2_dynamicBody;
    bodyDef.position = start;
    bodyDef.fixedRotation = true;
    body_ = world.CreateBody(&bodyDef);

    b2CircleShape bodyShape;
    bodyShape.m_radius = kPlayerRadius;
    b2FixtureDef fixture;
    fixture.shape = &bodyShape;
    fixture.density = 0.6f;
    fixture.friction = 0.0f;
    fixture.restitution = 0.1f;
    body_->CreateFixture(&fixture);

    b2PolygonShape feetShape;
    feetShape.SetAsBox(0.3f, 0.12f, b2Vec2(0.0f, 0.5f), 0.0f);
    b2FixtureDef feetFixture;
    feetFixture.shape = &feetShape;
    feetFixture.isSensor = true;
    body_->CreateFixture(&feetFixture);
}

void Player::handleEvent(const SDL_Event& event) {
    const bool fire = kind_ == Kind::Fireboy;
    const SDL_Keycode leftKey = fire ? SDLK_a : SDLK_LEFT;
    const SDL_Keycode rightKey = fire ? SDLK_d : SDLK_RIGHT;
    const SDL_Keycode jumpKey = fire ? SDLK_w : SDLK_UP;

    if (event.type != SDL_KEYDOWN && event.type != SDL_KEYUP) return;
    const bool pressed = event.type == SDL_KEYDOWN;
    if (event.key.repeat && pressed) return;

    if (event.key.keysym.sym == leftKey) left_ = pressed;
    if (event.key.keysym.sym == rightKey) right_ = pressed;
    if (event.key.keysym.sym == jumpKey) {
        if (pressed && !jumpHeld_) jumpQueued_ = true;
        jumpHeld_ = pressed;
    }
}

void Player::update() {
    b2Vec2 velocity = body_->GetLinearVelocity();
    const float direction = static_cast<float>(right_) - static_cast<float>(left_);

    if (direction != 0.0f) {
        const float forceX = std::clamp(direction * 17.0f, -17.0f, 17.0f);
        body_->ApplyForceToCenter(b2Vec2(forceX, 0.0f), true);
        velocity.x = std::clamp(velocity.x, -kMaxSpeed, kMaxSpeed);
        body_->SetLinearVelocity(velocity);
    } else {
        body_->ApplyForceToCenter(b2Vec2(-velocity.x * 7.0f, 0.0f), true);
    }

    // Ground detection is refined with the native contact listener in the next milestone.
    grounded_ = body_->GetLinearVelocity().y == 0.0f;
    if (jumpQueued_ && grounded_) {
        velocity = body_->GetLinearVelocity();
        velocity.y = -kJumpSpeed;
        body_->SetLinearVelocity(velocity);
    }
    jumpQueued_ = false;
}

void Player::render(SDL_Renderer* renderer) const {
    const b2Vec2 p = body_->GetPosition();
    const int diameter = static_cast<int>(kPlayerRadius * 2.0f * kPixelsPerUnit);
    SDL_Rect rect{
        static_cast<int>(p.x * kPixelsPerUnit) - diameter / 2,
        static_cast<int>(p.y * kPixelsPerUnit) - diameter / 2,
        diameter,
        diameter
    };
    if (kind_ == Kind::Fireboy) SDL_SetRenderDrawColor(renderer, 238, 76, 42, 255);
    else SDL_SetRenderDrawColor(renderer, 50, 150, 235, 255);
    SDL_RenderFillRect(renderer, &rect);
}

void Player::reset(const b2Vec2& position) {
    body_->SetTransform(position, 0.0f);
    body_->SetLinearVelocity(b2Vec2_zero);
    body_->SetAwake(true);
}
