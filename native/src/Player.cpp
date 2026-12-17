#include "Player.h"
#include "CharacterAnimData.h"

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
    if (!body_->IsEnabled() || dying_) return;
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
    if (!body_->IsEnabled() && !dying_) return;
    if (dying_) {
        deathFrame_ = std::min(deathFrame_ + 1, 32);
        return;
    }

    ++animTick_;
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

void Player::render(SDL_Renderer* renderer, const GameAssets& assets) const {
    const b2Vec2 p = body_->GetPosition();
    if (dying_) {
        SDL_Texture* deathSprite = assets.getAnimated(
            GameAsset::DeathFire, static_cast<Uint32>(deathFrame_));
        if (deathSprite) {
            int sourceWidth = 0;
            int sourceHeight = 0;
            SDL_QueryTexture(deathSprite, nullptr, nullptr, &sourceWidth, &sourceHeight);
            const float scale = std::min(
                42.0f / static_cast<float>(std::max(sourceWidth, 1)),
                42.0f / static_cast<float>(std::max(sourceHeight, 1)));
            const int width = std::max(1, static_cast<int>(sourceWidth * scale));
            const int height = std::max(1, static_cast<int>(sourceHeight * scale));
            const int cx = static_cast<int>(p.x * kPixelsPerUnit);
            const int cy = static_cast<int>(p.y * kPixelsPerUnit);
            SDL_Rect destination{cx - width / 2, cy - height / 2, width, height};
            SDL_RenderCopy(renderer, deathSprite, nullptr, &destination);
        }
        return;
    }
    const b2Vec2 velocity = body_->GetLinearVelocity();
    const bool fire = kind_ == Kind::Fireboy;

    // Original animation: pick one of the five clips (mc_1..mc_5) like level.as does.
    {
        constexpr float kRadToDeg = 57.29578f;
        int state = 0;          // 0 idle, 1 falling, 2 jumping up, 3 airborne sideways, 4 running
        bool flip = false;
        float headRotation = 0.0f;
        const float vx = velocity.x;
        const float vy = velocity.y;
        if (!grounded_) {
            if (vx < -2.0f) {
                state = 3; flip = true;
                headRotation = -std::atan2(vy, vx) * kRadToDeg - 180.0f;
            } else if (vx > 2.0f) {
                state = 3;
                headRotation = std::atan2(vy, vx) * kRadToDeg;
            } else if (vy < -3.0f) {
                state = 2;
            } else if (vy > 3.0f) {
                state = 1;
            } else if (right_) {
                state = 4;
            } else if (left_) {
                state = 4; flip = true;
            }
        } else if (right_) {
            state = 4;
        } else if (left_) {
            state = 4; flip = true;
        }

        const CharState& cs = (fire ? fire_states : water_states)[state];
        const float cx = p.x * kPixelsPerUnit + cs.tx;
        const float cy = p.y * kPixelsPerUnit + cs.ty;
        bool drewAny = false;
        for (int l = 0; l < cs.layerCount; ++l) {
            const CharLayer& layer = cs.layers[l];
            const CharPart& part = layer.parts[animTick_ % static_cast<Uint32>(layer.count)];
            SDL_Texture* texture = assets.getPart(part.path);
            if (!texture) continue;
            int w = 0, h = 0;
            SDL_QueryTexture(texture, nullptr, nullptr, &w, &h);
            const float localLeft = layer.x - part.ox;
            const float localTop = layer.y - part.oy;
            SDL_FRect dst{
                flip ? cx - (localLeft + static_cast<float>(w)) * kCharScale
                     : cx + localLeft * kCharScale,
                cy + localTop * kCharScale,
                static_cast<float>(w) * kCharScale,
                static_cast<float>(h) * kCharScale};
            SDL_FPoint pivot{
                (flip ? static_cast<float>(w) - part.ox : part.ox) * kCharScale,
                part.oy * kCharScale};
            const double angle = layer.head ? (flip ? -headRotation : headRotation) : 0.0;
            SDL_RenderCopyExF(renderer, texture, nullptr, &dst, angle, &pivot,
                              flip ? SDL_FLIP_HORIZONTAL : SDL_FLIP_NONE);
            drewAny = true;
        }
        if (drewAny) return;
    }

    SDL_Texture* originalSprite = assets.get(fire ? GameAsset::Fireboy : GameAsset::Watergirl);
    if (originalSprite) {
        const bool walking = grounded_ && std::abs(velocity.x) > 0.45f;
        const float time = static_cast<float>(SDL_GetTicks()) / 1000.0f;
        const int bob = walking ? static_cast<int>(std::abs(std::sin(time * 26.0f)) * 2.0f) : 0;
        const int cx = static_cast<int>(p.x * kPixelsPerUnit);
        const int cy = static_cast<int>(p.y * kPixelsPerUnit) - bob;
        int sourceWidth = 0;
        int sourceHeight = 0;
        SDL_QueryTexture(originalSprite, nullptr, nullptr, &sourceWidth, &sourceHeight);
        const float sourceW = static_cast<float>(std::max(sourceWidth, 1));
        const float sourceH = static_cast<float>(std::max(sourceHeight, 1));
        const float scale = std::min(30.0f / sourceW, 40.0f / sourceH);
        const int drawWidth = std::max(1, static_cast<int>(sourceW * scale));
        const int drawHeight = std::max(1, static_cast<int>(sourceH * scale));
        SDL_Rect destination{
            cx - drawWidth / 2,
            cy - drawHeight / 2,
            drawWidth,
            drawHeight
        };
        const SDL_RendererFlip flip = velocity.x < -0.2f
            ? SDL_FLIP_HORIZONTAL : SDL_FLIP_NONE;
        SDL_RenderCopyEx(renderer, originalSprite, nullptr, &destination, 0.0,
                         nullptr, flip);
        return;
    }
    const SDL_Color main = fire ? SDL_Color{226,76,43,255} : SDL_Color{52,145,220,255};
    const SDL_Color shade = fire ? SDL_Color{115,39,31,255} : SDL_Color{25,75,135,255};
    const SDL_Color highlight = fire ? SDL_Color{255,190,76,255} : SDL_Color{125,225,255,255};
    const SDL_Color outline{30,27,29,255};

    const bool walking = grounded_ && std::abs(velocity.x) > 0.45f;
    const float time = static_cast<float>(SDL_GetTicks()) / 1000.0f;
    const float phase = time * (walking ? 13.0f : 3.0f);
    const float swing = walking ? std::sin(phase) : 0.0f;
    const int bob = walking ? static_cast<int>(std::abs(std::sin(phase * 2.0f)) * 2.0f) : 0;
    const int cx = static_cast<int>(p.x * kPixelsPerUnit);
    const int cy = static_cast<int>(p.y * kPixelsPerUnit) - bob;
    const bool airborne = !grounded_;
    const int legSpread = airborne ? 5 : static_cast<int>(std::abs(swing) * 4.0f);
    const int legDrop = airborne ? 7 : 10;
    const int leftLegX = cx - 3 - static_cast<int>(swing * 3.0f);
    const int rightLegX = cx + 3 + static_cast<int>(swing * 3.0f);

    // Animated legs: alternate stride while running and tuck slightly in the air.
    SDL_SetRenderDrawColor(renderer,outline.r,outline.g,outline.b,255);
    SDL_RenderDrawLine(renderer,cx-3,cy+2,leftLegX-legSpread/2,cy+legDrop);
    SDL_RenderDrawLine(renderer,cx+3,cy+2,rightLegX+legSpread/2,cy+legDrop);
    SDL_SetRenderDrawColor(renderer,shade.r,shade.g,shade.b,255);
    SDL_RenderDrawLine(renderer,cx-3,cy+3,leftLegX-legSpread/2,cy+legDrop-1);
    SDL_RenderDrawLine(renderer,cx+3,cy+3,rightLegX+legSpread/2,cy+legDrop-1);

    // Torso and a small highlight.
    SDL_SetRenderDrawColor(renderer,main.r,main.g,main.b,255);
    SDL_Rect torso{cx-6,cy-8,12,14};
    SDL_RenderFillRect(renderer,&torso);
    SDL_SetRenderDrawColor(renderer,outline.r,outline.g,outline.b,255);
    SDL_RenderDrawRect(renderer,&torso);
    SDL_SetRenderDrawColor(renderer,highlight.r,highlight.g,highlight.b,255);
    SDL_RenderDrawLine(renderer,cx-4,cy-6,cx+3,cy-6);

    // Arms swing opposite to the legs while walking.
    const int armSwing = walking ? static_cast<int>(swing * 4.0f) : (airborne ? 3 : 0);
    SDL_SetRenderDrawColor(renderer,outline.r,outline.g,outline.b,255);
    SDL_RenderDrawLine(renderer,cx-5,cy-5,cx-8-armSwing,cy+1);
    SDL_RenderDrawLine(renderer,cx+5,cy-5,cx+8+armSwing,cy+1);
    SDL_SetRenderDrawColor(renderer,main.r,main.g,main.b,255);
    SDL_RenderDrawLine(renderer,cx-5,cy-4,cx-8-armSwing,cy);
    SDL_RenderDrawLine(renderer,cx+5,cy-4,cx+8+armSwing,cy);

    // Head and elemental crest.
    drawFilledCircle(renderer,cx,cy-12,6,outline);
    drawFilledCircle(renderer,cx,cy-12,5,
        fire ? SDL_Color{255,183,130,255} : SDL_Color{225,239,255,255});
    SDL_SetRenderDrawColor(renderer,highlight.r,highlight.g,highlight.b,255);
    if (fire) {
        SDL_RenderDrawLine(renderer,cx-3,cy-17,cx-1,cy-22);
        SDL_RenderDrawLine(renderer,cx-1,cy-22,cx+2,cy-17);
        SDL_RenderDrawLine(renderer,cx+1,cy-17,cx+4,cy-20);
    } else {
        SDL_RenderDrawLine(renderer,cx-4,cy-17,cx,cy-21);
        SDL_RenderDrawLine(renderer,cx,cy-21,cx+4,cy-17);
        SDL_RenderDrawLine(renderer,cx-2,cy-18,cx+2,cy-18);
    }

    SDL_SetRenderDrawColor(renderer,outline.r,outline.g,outline.b,255);
    SDL_RenderDrawPoint(renderer,cx-2,cy-12);
    SDL_RenderDrawPoint(renderer,cx+2,cy-12);
}
void Player::startDeath() {
    if (dying_) return;
    dying_ = true;
    deathFrame_ = 0;
    body_->SetLinearVelocity(b2Vec2_zero);
    body_->SetEnabled(false);
}

void Player::reset(const b2Vec2& position) {
    body_->SetEnabled(true);
    dying_ = false;
    deathFrame_ = 0;
    body_->SetTransform(position, 0.0f);
    body_->SetLinearVelocity(b2Vec2_zero);
    body_->SetAwake(true);
}