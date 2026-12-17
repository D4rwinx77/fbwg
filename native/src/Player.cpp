#include "Player.h"

#include <algorithm>
#include <cmath>
#include <cstdint>

namespace {
void drawFilledCircle(SDL_Renderer* renderer, int cx, int cy, int radius, SDL_Color color) {
    SDL_SetRenderDrawColor(renderer,color.r,color.g,color.b,color.a);
    for (int dy=-radius; dy<=radius; ++dy) {
        const int dx=static_cast<int>(std::sqrt(radius*radius-dy*dy));
        SDL_RenderDrawLine(renderer,cx-dx,cy+dy,cx+dx,cy+dy);
    }
}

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
    body_->GetUserData().pointer = reinterpret_cast<uintptr_t>(this);

    b2CircleShape bodyShape;
    bodyShape.m_radius = kPlayerRadius;
    b2FixtureDef fixture;
    fixture.shape = &bodyShape;
    fixture.density = 0.6f;
    fixture.friction = 0.0f;
    fixture.restitution = 0.1f;
    b2Filter playerFilter;
    playerFilter.categoryBits = 0x0002;
    playerFilter.maskBits = 0x0001;
    fixture.filter = playerFilter;
    body_->CreateFixture(&fixture);

    b2PolygonShape feetShape;
    feetShape.SetAsBox(0.3f, 0.12f, b2Vec2(0.0f, 0.5f), 0.0f);
    b2FixtureDef feetFixture;
    feetFixture.shape = &feetShape;
    feetFixture.isSensor = true;
    feetFixture.filter = playerFilter;
    feetFixture_ = body_->CreateFixture(&feetFixture);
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

    grounded_ = false;
    for (b2ContactEdge* edge = body_->GetContactList(); edge; edge = edge->next) {
        b2Contact* contact = edge->contact;
        if (!contact->IsTouching()) continue;

        b2Fixture* fixtureA = contact->GetFixtureA();
        b2Fixture* fixtureB = contact->GetFixtureB();
        b2Fixture* other = nullptr;
        if (fixtureA == feetFixture_) other = fixtureB;
        else if (fixtureB == feetFixture_) other = fixtureA;

        if (other && !other->IsSensor()) {
            grounded_ = true;
            break;
        }
    }
    if (jumpQueued_ && grounded_) {
        velocity = body_->GetLinearVelocity();
        velocity.y = -kJumpSpeed;
        body_->SetLinearVelocity(velocity);
    }
    jumpQueued_ = false;
}

void Player::render(SDL_Renderer* renderer) const {
    const b2Vec2 p = body_->GetPosition();
    const int cx = static_cast<int>(p.x * kPixelsPerUnit);
    const int cy = static_cast<int>(p.y * kPixelsPerUnit);
    const bool fire = kind_ == Kind::Fireboy;
    const SDL_Color main = fire ? SDL_Color{226,76,43,255} : SDL_Color{52,145,220,255};
    const SDL_Color shade = fire ? SDL_Color{115,39,31,255} : SDL_Color{25,75,135,255};
    const SDL_Color highlight = fire ? SDL_Color{255,190,76,255} : SDL_Color{125,225,255,255};
    const SDL_Color outline{30,27,29,255};

    // Small hand-drawn character silhouette instead of the temporary physics circle.
    SDL_SetRenderDrawColor(renderer,outline.r,outline.g,outline.b,255);
    SDL_Rect legsOutline{cx-7,cy+1,14,9};
    SDL_RenderFillRect(renderer,&legsOutline);
    SDL_SetRenderDrawColor(renderer,shade.r,shade.g,shade.b,255);
    SDL_RenderDrawLine(renderer,cx-4,cy+4,cx-6,cy+10);
    SDL_RenderDrawLine(renderer,cx+4,cy+4,cx+6,cy+10);

    SDL_SetRenderDrawColor(renderer,main.r,main.g,main.b,255);
    SDL_Rect torso{cx-6,cy-7,12,13};
    SDL_RenderFillRect(renderer,&torso);
    SDL_SetRenderDrawColor(renderer,highlight.r,highlight.g,highlight.b,255);
    SDL_RenderDrawLine(renderer,cx-4,cy-5,cx+3,cy-5);

    SDL_SetRenderDrawColor(renderer,outline.r,outline.g,outline.b,255);
    SDL_RenderDrawLine(renderer,cx-5,cy-5,cx-9,cy+1);
    SDL_RenderDrawLine(renderer,cx+5,cy-5,cx+9,cy+1);
    SDL_SetRenderDrawColor(renderer,main.r,main.g,main.b,255);
    SDL_RenderDrawLine(renderer,cx-5,cy-4,cx-8,cy);
    SDL_RenderDrawLine(renderer,cx+5,cy-4,cx+8,cy);

    // Head and colored crest.
    drawFilledCircle(renderer,cx,cy-11,6,outline);
    drawFilledCircle(renderer,cx,cy-11,5,fire ? SDL_Color{255,183,130,255} : SDL_Color{225,239,255,255});
    SDL_SetRenderDrawColor(renderer,highlight.r,highlight.g,highlight.b,255);
    if (fire) {
        SDL_RenderDrawLine(renderer,cx-3,cy-16,cx-1,cy-21);
        SDL_RenderDrawLine(renderer,cx-1,cy-21,cx+2,cy-16);
        SDL_RenderDrawLine(renderer,cx+1,cy-16,cx+4,cy-19);
    } else {
        SDL_RenderDrawLine(renderer,cx-4,cy-16,cx,cy-20);
        SDL_RenderDrawLine(renderer,cx,cy-20,cx+4,cy-16);
        SDL_RenderDrawLine(renderer,cx-2,cy-17,cx+2,cy-17);
    }

    SDL_SetRenderDrawColor(renderer,outline.r,outline.g,outline.b,255);
    SDL_RenderDrawPoint(renderer,cx-2,cy-11);
    SDL_RenderDrawPoint(renderer,cx+2,cy-11);
}

void Player::reset(const b2Vec2& position) {
    body_->SetTransform(position, 0.0f);
    body_->SetLinearVelocity(b2Vec2_zero);
    body_->SetAwake(true);
}