#include "Level.h"
#include "LevelData.h"

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <cmath>
#include <initializer_list>

namespace {
constexpr float kPixelsPerUnit = 20.0f;
constexpr int kMapWidth = 39;
constexpr int kMapHeight = 29;
constexpr uintptr_t kBlueDiamond = 11u;
constexpr uintptr_t kRedDiamond = 12u;
constexpr uintptr_t kSilverDiamond = 13u;
constexpr uintptr_t kFireboyExit = 21u;
constexpr uintptr_t kWatergirlExit = 22u;

const std::array<std::array<int,39>,29>& mapFor(int level) {
    switch (level) {
        case 2: return kAdventure2Map;
        case 3: return kAdventure3Map;
        default: return kAdventure1Map;
    }
}

struct LevelSetup { b2Vec2 fireStart, waterStart, fireExit, waterExit; };
LevelSetup setupFor(int level) {
    switch (level) {
        case 2: return {{2.0f,25.0f},{4.0f,25.0f},{2.0f,3.5f},{5.0f,3.5f}};
        case 3: return {{5.0f,27.0f},{35.0f,4.0f},{6.0f,21.5f},{8.3f,21.5f}};
        default: return {{2.0f,27.0f},{2.0f,23.0f},{32.0f,4.5f},{35.0f,4.5f}};
    }
}

void addBox(b2Body* body, float x, float y, float halfWidth, float halfHeight) {
    b2PolygonShape shape;
    shape.SetAsBox(halfWidth, halfHeight, b2Vec2(x, y), 0.0f);
    body->CreateFixture(&shape, 0.0f);
}

void addSensor(b2Body* body, float x, float y, float halfWidth, float halfHeight, uintptr_t tag) {
    b2PolygonShape shape;
    shape.SetAsBox(halfWidth, halfHeight, b2Vec2(x, y), 0.0f);
    b2FixtureDef fixture;
    fixture.shape = &shape;
    fixture.isSensor = true;
    fixture.userData.pointer = tag;
    body->CreateFixture(&fixture);
}

void addDiamond(b2World& world, int col, int row, int tile) {
    b2BodyDef bodyDef;
    bodyDef.position.Set(static_cast<float>(col), static_cast<float>(row));
    b2Body* body = world.CreateBody(&bodyDef);

    b2PolygonShape shape;
    shape.SetAsBox(0.42f, 0.42f);
    b2FixtureDef fixture;
    fixture.shape = &shape;
    fixture.isSensor = true;
    fixture.userData.pointer = tile == 1001 ? kBlueDiamond :
        (tile == 1002 ? kRedDiamond : kSilverDiamond);
    body->CreateFixture(&fixture);

    body->GetUserData().pointer = static_cast<uintptr_t>(row * kMapWidth + col + 1);
}

void addExit(b2World& world, float x, float y, uintptr_t tag) {
    b2BodyDef bodyDef;
    bodyDef.position.Set(x, y + 0.66f);
    b2Body* body = world.CreateBody(&bodyDef);

    b2PolygonShape shape;
    shape.SetAsBox(1.0f, 0.3f, b2Vec2(0.0f, 0.6f), 0.0f);
    b2FixtureDef fixture;
    fixture.shape = &shape;
    fixture.isSensor = true;
    fixture.userData.pointer = tag;
    body->CreateFixture(&fixture);
}

void addTriangle(b2Body* body, int tile, int x, int y) {
    const float left = x - 0.5f, right = x + 0.5f;
    const float top = y - 0.5f, bottom = y + 0.5f;
    b2Vec2 vertices[3];
    switch (tile) {
        case -1: vertices[0].Set(left,bottom); vertices[1].Set(left,top); vertices[2].Set(right,bottom); break;
        case -2: vertices[0].Set(left,bottom); vertices[1].Set(right,top); vertices[2].Set(right,bottom); break;
        case -3: vertices[0].Set(left,top); vertices[1].Set(right,top); vertices[2].Set(right,bottom); break;
        default: vertices[0].Set(left,top); vertices[1].Set(right,top); vertices[2].Set(left,bottom); break;
    }
    b2PolygonShape shape;
    shape.Set(vertices, 3);
    body->CreateFixture(&shape, 0.0f);
}

void drawTriangle(SDL_Renderer* renderer, int tile, int x, int y) {
    const float left = (x - 0.5f) * kPixelsPerUnit;
    const float right = (x + 0.5f) * kPixelsPerUnit;
    const float top = (y - 0.5f) * kPixelsPerUnit;
    const float bottom = (y + 0.5f) * kPixelsPerUnit;
    SDL_FPoint p[3];
    switch (tile) {
        case -1: p[0]={left,bottom}; p[1]={left,top}; p[2]={right,bottom}; break;
        case -2: p[0]={left,bottom}; p[1]={right,top}; p[2]={right,bottom}; break;
        case -3: p[0]={left,top}; p[1]={right,top}; p[2]={right,bottom}; break;
        default: p[0]={left,top}; p[1]={right,top}; p[2]={left,bottom}; break;
    }
    SDL_Vertex vertices[3]{};
    for (int i=0;i<3;++i) {
        vertices[i].position=p[i];
        vertices[i].color=SDL_Color{112,96,78,255};
    }
    SDL_RenderGeometry(renderer,nullptr,vertices,3,nullptr,0);
}

void drawFilledCircle(SDL_Renderer* renderer, int cx, int cy, int radius, SDL_Color color) {
    SDL_SetRenderDrawColor(renderer,color.r,color.g,color.b,color.a);
    for (int dy=-radius; dy<=radius; ++dy) {
        const int dx=static_cast<int>(std::sqrt(radius*radius-dy*dy));
        SDL_RenderDrawLine(renderer,cx-dx,cy+dy,cx+dx,cy+dy);
    }
}

void drawDiamond(SDL_Renderer* renderer, int cx, int cy, SDL_Color color) {
    SDL_SetRenderDrawColor(renderer,color.r,color.g,color.b,color.a);
    SDL_RenderDrawLine(renderer,cx,cy-8,cx+6,cy);
    SDL_RenderDrawLine(renderer,cx+6,cy,cx,cy+8);
    SDL_RenderDrawLine(renderer,cx,cy+8,cx-6,cy);
    SDL_RenderDrawLine(renderer,cx-6,cy,cx,cy-8);
    SDL_RenderDrawLine(renderer,cx,cy-8,cx,cy+8);
}

void drawExit(SDL_Renderer* renderer, int x, int y, SDL_Color color) {
    SDL_Rect frame{x-12,y-38,24,44};
    SDL_SetRenderDrawColor(renderer,color.r,color.g,color.b,255);
    SDL_RenderDrawRect(renderer,&frame);
    SDL_Rect opening{x-7,y-32,14,38};
    SDL_RenderDrawRect(renderer,&opening);
    SDL_RenderDrawLine(renderer,x,y-32,x,y+5);
}

void drawPhysicsBox(SDL_Renderer* renderer, const b2Body* body,
                    float halfWidth, float halfHeight, SDL_Color color) {
    const b2Vec2 center = body->GetPosition();
    const float angle = body->GetAngle();
    const float c = std::cos(angle), s = std::sin(angle);
    const b2Vec2 local[4] = {
        {-halfWidth,-halfHeight},{halfWidth,-halfHeight},
        {halfWidth,halfHeight},{-halfWidth,halfHeight}
    };
    SDL_FPoint points[4];
    for (int i=0;i<4;++i) {
        const float x=center.x + local[i].x*c - local[i].y*s;
        const float y=center.y + local[i].x*s + local[i].y*c;
        points[i]={x*kPixelsPerUnit,y*kPixelsPerUnit};
    }
    SDL_Vertex vertices[6]{};
    const int order[6]={0,1,2,0,2,3};
    for(int i=0;i<6;++i) {
        vertices[i].position=points[order[i]];
        vertices[i].color=color;
    }
    SDL_RenderGeometry(renderer,nullptr,vertices,6,nullptr,0);
    SDL_SetRenderDrawColor(renderer,35,35,38,255);
    for(int i=0;i<4;++i) {
        const SDL_FPoint a=points[i], b=points[(i+1)%4];
        SDL_RenderDrawLineF(renderer,a.x,a.y,b.x,b.y);
    }
}
}

Level::Level(b2World& world, int levelNumber)
    : world_(&world), levelNumber_(levelNumber),
      collectedDiamonds_(kMapWidth * kMapHeight, false) {
    const LevelSetup setup = setupFor(levelNumber_);
    fireboyStart_ = setup.fireStart;
    watergirlStart_ = setup.waterStart;
    fireboyExit_ = setup.fireExit;
    watergirlExit_ = setup.waterExit;
    const auto& map = mapFor(levelNumber_);
    b2BodyDef groundDef;
    b2Body* ground = world.CreateBody(&groundDef);
    for (int row=0; row<kMapHeight; ++row) {
        for (int col=0; col<kMapWidth; ++col) {
            const int tile=map[row][col];
            if (tile==1) addBox(ground,static_cast<float>(col),static_cast<float>(row),0.5f,0.5f);
            else if (tile>=-4 && tile<=-1) addTriangle(ground,tile,col,row);
            else if (tile==5 || tile==6 || tile==7) {
                const uintptr_t hazard = tile==5 ? 1u : (tile==6 ? 2u : 3u);
                addSensor(ground,static_cast<float>(col),static_cast<float>(row)-0.25f,0.5f,0.25f,hazard);
                addBox(ground,static_cast<float>(col),static_cast<float>(row)+0.25f,0.5f,0.25f);
            } else if (tile==51 || tile==52 || tile==61 || tile==62 || tile==71 || tile==72) {
                const uintptr_t hazard = (tile==51 || tile==52) ? 1u : ((tile==61 || tile==62) ? 2u : 3u);
                addSensor(ground,static_cast<float>(col),static_cast<float>(row)-0.25f,0.5f,0.25f,hazard);
                addBox(ground,static_cast<float>(col),static_cast<float>(row)+0.25f,0.5f,0.25f);
                const int slope = (tile==51 || tile==61 || tile==71) ? -1 : -2;
                addTriangle(ground,slope,col,row);
            } else if (tile==1001 || tile==1002 || tile==1003) {
                addDiamond(world,col,row,tile);
            }
        }
    }

    // Exit locations and player starts come from the selected original Adventure map.
    addExit(world,fireboyExit_.x,fireboyExit_.y,kFireboyExit);
    addExit(world,watergirlExit_.x,watergirlExit_.y,kWatergirlExit);

    if (levelNumber_ == 2) { buildAdventure2(ground); return; }
    if (levelNumber_ == 3) { buildAdventure3(ground); return; }

    // Adventure 1 mechanisms are built only for the first stage.

    b2BodyDef boxDef;
    boxDef.type = b2_dynamicBody;
    boxDef.position.Set(20.0f,8.0f);
    boxDef.linearDamping = 2.0f;
    boxDef.angularDamping = 2.0f;
    movingBox_ = world.CreateBody(&boxDef);
    b2PolygonShape boxShape;
    boxShape.SetAsBox(0.95f,0.95f);
    b2FixtureDef boxFixture;
    boxFixture.shape = &boxShape;
    boxFixture.density = 0.3f;
    boxFixture.friction = 0.05f;
    boxFixture.restitution = 0.0f;
    movingBox_->CreateFixture(&boxFixture);

    b2BodyDef platformDef;
    platformDef.type = b2_dynamicBody;
    platformDef.position.Set(2.5f,15.0f);
    slidingPlatform_ = world.CreateBody(&platformDef);
    b2PolygonShape platformShape;
    platformShape.SetAsBox(2.0f,0.4f);
    b2FixtureDef platformFixture;
    platformFixture.shape = &platformShape;
    platformFixture.density = 0.1f;
    platformFixture.friction = 0.3f;
    slidingPlatform_->CreateFixture(&platformFixture);

    b2PrismaticJointDef jointDef;
    jointDef.Initialize(slidingPlatform_,ground,
                        slidingPlatform_->GetWorldCenter(),b2Vec2(0.0f,1.0f));
    jointDef.lowerTranslation = -3.0f;
    jointDef.upperTranslation = 0.0f;
    jointDef.enableLimit = true;
    jointDef.motorSpeed = 2.0f;
    jointDef.maxMotorForce = 500.0f;
    jointDef.enableMotor = false;
    platformJoint_ = static_cast<b2PrismaticJoint*>(world.CreateJoint(&jointDef));

    // Adventure 1's second slide platform is driven by either of two floor pushers.
    b2BodyDef pusherPlatformDef;
    pusherPlatformDef.type = b2_dynamicBody;
    pusherPlatformDef.position.Set(35.5f,12.0f);
    pusherPlatform_ = world.CreateBody(&pusherPlatformDef);
    b2PolygonShape pusherPlatformShape;
    pusherPlatformShape.SetAsBox(2.0f,0.4f);
    b2FixtureDef pusherPlatformFixture;
    pusherPlatformFixture.shape = &pusherPlatformShape;
    pusherPlatformFixture.density = 0.1f;
    pusherPlatformFixture.friction = 0.3f;
    pusherPlatform_->CreateFixture(&pusherPlatformFixture);

    b2PrismaticJointDef pusherPlatformJointDef;
    pusherPlatformJointDef.Initialize(pusherPlatform_,ground,
        pusherPlatform_->GetWorldCenter(),b2Vec2(0.0f,1.0f));
    pusherPlatformJointDef.lowerTranslation = -3.0f;
    pusherPlatformJointDef.upperTranslation = 0.0f;
    pusherPlatformJointDef.enableLimit = true;
    pusherPlatformJointDef.motorSpeed = 2.0f;
    pusherPlatformJointDef.maxMotorForce = 500.0f;
    pusherPlatformJointDef.enableMotor = true;
    pusherPlatformJoint_ = static_cast<b2PrismaticJoint*>(world.CreateJoint(&pusherPlatformJointDef));

    const auto createPusher = [&world,this,ground](float x,float y) {
        b2BodyDef pusherDef;
        pusherDef.type = b2_dynamicBody;
        pusherDef.position.Set(x,y);
        pusherDef.linearDamping = 0.5f;
        b2Body* pusher = world.CreateBody(&pusherDef);

        b2PolygonShape plateShape;
        plateShape.SetAsBox(0.5f,0.4f,b2Vec2(0.0f,0.6f),0.0f);
        b2FixtureDef plateFixture;
        plateFixture.shape = &plateShape;
        plateFixture.density = 0.001f;
        plateFixture.friction = 0.0f;
        plateFixture.filter.groupIndex = -8;
        pusher->CreateFixture(&plateFixture);

        b2PolygonShape leftSide;
        b2Vec2 leftVertices[3] = {
            b2Vec2(-1.0f,1.0f),b2Vec2(-0.5f,0.2f),b2Vec2(-0.5f,1.0f)
        };
        leftSide.Set(leftVertices,3);
        b2FixtureDef sideFixture;
        sideFixture.shape = &leftSide;
        sideFixture.density = 0.001f;
        sideFixture.friction = 0.0f;
        sideFixture.filter.groupIndex = -8;
        pusher->CreateFixture(&sideFixture);

        b2PolygonShape rightSide;
        b2Vec2 rightVertices[3] = {
            b2Vec2(0.5f,0.2f),b2Vec2(1.0f,1.0f),b2Vec2(0.5f,1.0f)
        };
        rightSide.Set(rightVertices,3);
        sideFixture.shape = &rightSide;
        pusher->CreateFixture(&sideFixture);

        b2PrismaticJointDef pusherJointDef;
        pusherJointDef.Initialize(pusher,ground,pusher->GetWorldCenter(),b2Vec2(0.0f,1.0f));
        pusherJointDef.lowerTranslation = -1.0f/3.0f;
        pusherJointDef.upperTranslation = 0.35f;
        pusherJointDef.enableLimit = true;
        pusherJointDef.motorSpeed = 2.0f;
        pusherJointDef.maxMotorForce = 1.0f;
        pusherJointDef.enableMotor = true;
        auto* pusherJoint = static_cast<b2PrismaticJoint*>(world.CreateJoint(&pusherJointDef));
        pushers_.push_back({pusher,pusherJoint,nullptr,y,false});
    };

    createPusher(29.5f,10.0f);
    createPusher(10.5f,14.0f);

    addLever(ground,b2Vec2(10.0f,19.0f),platformJoint_);

    // The original Adventure 1 switch starts in its right-hand position.
    // The first lift is already enabled but rests at its upper travel limit.
    platformEnabled_ = false;
    platformJoint_->EnableMotor(true);
    platformJoint_->SetMotorSpeed(2.0f);
}

b2PrismaticJoint* Level::addSlidePlatform(b2Body* ground, const b2Vec2& position, float halfWidth,
                                          float halfHeight, const b2Vec2& axis, float lowerLimit) {
    b2BodyDef def;
    def.type = b2_dynamicBody;
    def.position = position;
    b2Body* body = world_->CreateBody(&def);
    b2PolygonShape shape;
    shape.SetAsBox(halfWidth,halfHeight);
    b2FixtureDef fixture;
    fixture.shape = &shape;
    fixture.density = 0.1f;
    fixture.friction = 0.3f;
    body->CreateFixture(&fixture);
    extraPlatforms_.push_back({body,halfWidth,halfHeight,b2Vec2(0.0f,0.0f),false});
    b2PrismaticJointDef joint;
    joint.Initialize(body,ground,body->GetWorldCenter(),axis);
    joint.lowerTranslation = lowerLimit;
    joint.upperTranslation = 0.0f;
    joint.enableLimit = true;
    joint.maxMotorForce = 500.0f;
    joint.motorSpeed = 2.0f;
    joint.enableMotor = true;
    return static_cast<b2PrismaticJoint*>(world_->CreateJoint(&joint));
}

void Level::addButton(b2Body* ground, float x, float y, b2PrismaticJoint* linked) {
    b2BodyDef def;
    def.type = b2_dynamicBody;
    def.position.Set(x,y);
    def.linearDamping = 0.5f;
    b2Body* body = world_->CreateBody(&def);
    b2PolygonShape plate;
    plate.SetAsBox(0.5f,0.4f,b2Vec2(0.0f,0.6f),0.0f);
    b2FixtureDef plateFixture;
    plateFixture.shape = &plate;
    plateFixture.density = 0.001f;
    plateFixture.friction = 0.0f;
    plateFixture.filter.groupIndex = -8;
    body->CreateFixture(&plateFixture);
    b2PolygonShape left;
    const b2Vec2 lv[3] = {b2Vec2(-1.0f,1.0f),b2Vec2(-0.5f,0.2f),b2Vec2(-0.5f,1.0f)};
    left.Set(lv,3);
    b2FixtureDef side;
    side.shape = &left; side.density = 0.001f; side.friction = 0.0f; side.filter.groupIndex = -8;
    body->CreateFixture(&side);
    b2PolygonShape right;
    const b2Vec2 rv[3] = {b2Vec2(0.5f,0.2f),b2Vec2(1.0f,1.0f),b2Vec2(0.5f,1.0f)};
    right.Set(rv,3);
    side.shape = &right;
    body->CreateFixture(&side);
    b2PrismaticJointDef joint;
    // Same as the original CreatePusher: axis (0,1) with the ground as body B, so sinking
    // is negative translation (down to -1/3) and the motor lifts it back to +0.1.
    joint.Initialize(body,ground,body->GetWorldCenter(),b2Vec2(0.0f,1.0f));
    joint.lowerTranslation = -1.0f/3.0f;
    joint.upperTranslation = 0.1f;
    joint.enableLimit = true;
    joint.motorSpeed = 1.0f;
    joint.maxMotorForce = 1.0f;
    joint.enableMotor = true;
    auto* button = static_cast<b2PrismaticJoint*>(world_->CreateJoint(&joint));
    pushers_.push_back({body,button,linked,y,false});
}

void Level::addLever(b2Body* ground, const b2Vec2& position, b2PrismaticJoint* controlled) {
    // The original lever is a real hinged body: players push it to switch a platform.
    leverPos_ = position;
    leverPlatform_ = controlled;
    b2BodyDef leverDef;
    leverDef.type = b2_dynamicBody;
    leverDef.position = position;
    leverDef.angularDamping = 2.0f;
    leverBody_ = world_->CreateBody(&leverDef);
    b2PolygonShape leverShape;
    leverShape.SetAsBox(0.25f,0.75f);
    b2FixtureDef leverFixture;
    leverFixture.shape = &leverShape;
    leverFixture.density = 0.1f;
    leverFixture.friction = 0.1f;
    leverBody_->CreateFixture(&leverFixture);
    b2RevoluteJointDef joint;
    joint.Initialize(leverBody_,ground,b2Vec2(position.x,position.y + 0.6f));
    joint.lowerAngle = -0.2f * b2_pi;
    joint.upperAngle = 0.2f * b2_pi;
    joint.enableLimit = true;
    joint.enableMotor = true;
    joint.motorSpeed = 2.0f;
    joint.maxMotorTorque = 1.0f;
    leverJoint_ = static_cast<b2RevoluteJoint*>(world_->CreateJoint(&joint));
}

void Level::buildAdventure2(b2Body* ground) {
    // Original hanging platforms: suspended six units below their ceiling anchors,
    // like CreateHangingPlatform(..., "down") in the Flash source.
    for (const b2Vec2& anchor : {b2Vec2(12.0f,7.0f), b2Vec2(26.0f,7.0f)}) {
        b2BodyDef hangingDef;
        hangingDef.type = b2_dynamicBody;
        hangingDef.position.Set(anchor.x,anchor.y+6.0f);
        hangingDef.linearDamping = 0.15f;
        b2Body* hanging = world_->CreateBody(&hangingDef);
        b2PolygonShape hangingShape;
        hangingShape.SetAsBox(2.0f,0.5f);
        b2FixtureDef hangingFixture;
        hangingFixture.shape = &hangingShape;
        hangingFixture.density = 1.5f;
        hangingFixture.friction = 0.3f;
        hanging->CreateFixture(&hangingFixture);
        b2DistanceJointDef rope;
        rope.Initialize(hanging,ground,hanging->GetWorldCenter(),anchor);
        rope.collideConnected = true;
        world_->CreateJoint(&rope);
        extraPlatforms_.push_back({hanging,2.0f,0.5f,anchor,true});
    }
    b2PrismaticJoint* verticalLift =
        addSlidePlatform(ground,b2Vec2(19.0f,18.5f),2.0f,0.5f,b2Vec2(0.0f,-1.0f),-4.5f);
    b2PrismaticJoint* horizontalLift =
        addSlidePlatform(ground,b2Vec2(23.5f,5.0f),0.5f,2.5f,b2Vec2(-1.0f,0.0f),-4.5f);
    // Four pressure buttons: two per lift.
    addButton(ground,30.5f,20.0f,verticalLift);
    addButton(ground,7.5f,20.0f,verticalLift);
    addButton(ground,28.5f,4.0f,horizontalLift);
    addButton(ground,9.5f,4.0f,horizontalLift);
}

void Level::buildAdventure3(b2Body* ground) {
    // CreatePulley(anchors (2,1.5)/(28,1.5), half-sizes (0.3,1.5), bodies (2,27)/(28,5)):
    // two 3x0.6 platforms on one rope over two ceiling pulleys, 1:1 ratio.
    const auto makePulleyPlatform = [this](const b2Vec2& pos) {
        b2BodyDef def;
        def.type = b2_dynamicBody;
        def.position = pos;
        def.fixedRotation = true;
        b2Body* body = world_->CreateBody(&def);
        b2PolygonShape shape;
        // 3.0 wide in a 3.0-wide shaft would wedge against the walls under Box2D 2.4's
        // collision skin (the original used Box2D 2.0), so the body is 0.08 narrower
        // than its drawn size.
        shape.SetAsBox(1.46f,0.3f);
        b2FixtureDef fixture;
        fixture.shape = &shape;
        fixture.density = 0.7f;
        fixture.friction = 0.1f;
        body->CreateFixture(&fixture);
        return body;
    };
    b2Body* leftPlatform = makePulleyPlatform(b2Vec2(2.0f,27.0f));
    b2Body* rightPlatform = makePulleyPlatform(b2Vec2(28.0f,5.0f));
    const b2Vec2 groundA(2.0f,1.5f), groundB(28.0f,1.5f);
    b2PulleyJointDef pulley;
    pulley.Initialize(leftPlatform,rightPlatform,groundA,groundB,
                      leftPlatform->GetWorldCenter(),rightPlatform->GetWorldCenter(),1.0f);
    world_->CreateJoint(&pulley);
    pulleys_.push_back({leftPlatform,groundA,1.5f,0.3f});
    pulleys_.push_back({rightPlatform,groundB,1.5f,0.3f});

    // Pushable crate.
    b2BodyDef boxDef;
    boxDef.type = b2_dynamicBody;
    boxDef.position.Set(33.0f,4.0f);
    boxDef.linearDamping = 2.0f;
    boxDef.angularDamping = 2.0f;
    movingBox_ = world_->CreateBody(&boxDef);
    b2PolygonShape boxShape;
    boxShape.SetAsBox(0.95f,0.95f);
    b2FixtureDef boxFixture;
    boxFixture.shape = &boxShape;
    boxFixture.density = 0.3f;
    boxFixture.friction = 0.05f;
    movingBox_->CreateFixture(&boxFixture);

    // Button-driven bar (7,3.5) and lever-driven bar (10,22); both 1x3.2 vertical bars
    // (original: SetAsOrientedBox(param3, param2*0.8)) that retract upward by 3 units.
    b2PrismaticJoint* buttonBar =
        addSlidePlatform(ground,b2Vec2(7.0f,3.5f),0.5f,1.6f,b2Vec2(0.0f,1.0f),-3.0f);
    addButton(ground,32.5f,13.0f,buttonBar);
    b2PrismaticJoint* leverBar =
        addSlidePlatform(ground,b2Vec2(10.0f,22.0f),0.5f,1.6f,b2Vec2(0.0f,1.0f),-3.0f);
    addLever(ground,b2Vec2(4.0f,3.0f),leverBar);
}

void Level::handleEvent(const SDL_Event&, const b2Vec2&, const b2Vec2&) {
    // The lever is activated physically by player contact; no key shortcut is needed.
}

void Level::update() {
    bool anyPusherPressed = false;
    for (auto& pusher : pushers_) {
        const float displacement = pusher.body->GetPosition().y - pusher.restY;
        pusher.pressed = displacement > 0.25f;
        anyPusherPressed = anyPusherPressed || pusher.pressed;

        // A weighted button sinks; after release its small motor raises it.
        pusher.joint->SetMotorSpeed(1.0f);
        pusher.joint->SetMaxMotorForce(pusher.pressed ? 0.1f : 1.0f);
    }

    // Each pair of buttons shares one platform. Either button can activate it.
    for (auto& pusher : pushers_) {
        if (!pusher.linkedPlatform) continue;
        const bool groupPressed = std::any_of(pushers_.begin(),pushers_.end(),
            [&pusher](const PusherControl& other) {
                return other.linkedPlatform == pusher.linkedPlatform && other.pressed;
            });
        pusher.linkedPlatform->EnableMotor(true);
        pusher.linkedPlatform->SetMotorSpeed(groupPressed ? -2.0f : 2.0f);
    }

    // Adventure 1's two pushers share a single lift.
    if (pusherPlatformJoint_) {
        pusherPlatformJoint_->EnableMotor(true);
        pusherPlatformJoint_->SetMotorSpeed(anyPusherPressed ? -2.0f : 2.0f);
    }

    if (leverJoint_) {
        const float angle = leverJoint_->GetJointAngle();

        // Crossing the centre toggles the two-position switch exactly once.
        if (leverArmed_ && angle < -0.16f && !platformEnabled_) {
            platformEnabled_ = true;
            leverArmed_ = false;
        } else if (leverArmed_ && angle > 0.16f && platformEnabled_) {
            platformEnabled_ = false;
            leverArmed_ = false;
        }

        // Re-arm only after the lever has settled near its selected side.
        if (!leverArmed_ &&
            std::abs(angle - leverTargetAngle_) < 0.12f) {
            leverArmed_ = true;
        }

        // Snap the lever gently to one of its two stable positions.
        leverTargetAngle_ = platformEnabled_ ? -0.42f : 0.42f;
        const float motorSpeed = std::clamp(
            (leverTargetAngle_ - angle) * 7.0f, -3.0f, 3.0f);
        leverJoint_->SetMotorSpeed(motorSpeed);

        // This switch controls the FIRST sliding bar: down in one state,
        // up in the other. Box2D's positive axis points with world gravity.
        if (leverPlatform_) {
            leverPlatform_->EnableMotor(true);
            leverPlatform_->SetMotorSpeed(platformEnabled_ ? -2.0f : 2.0f);
        }
    }
}

void Level::collectDiamond(b2Body* diamondBody) {
    if (!diamondBody) return;
    const uintptr_t encodedIndex = diamondBody->GetUserData().pointer;
    if (encodedIndex == 0 || encodedIndex > collectedDiamonds_.size()) return;
    const std::size_t index = static_cast<std::size_t>(encodedIndex - 1);
    if (collectedDiamonds_[index]) return;
    collectedDiamonds_[index] = true;
    world_->DestroyBody(diamondBody);
}

void Level::render(SDL_Renderer* renderer, const GameAssets& assets,
                   int fireDoorFrame, int waterDoorFrame) const {
    const auto& map = mapFor(levelNumber_);
    const bool caveLevel = levelNumber_ == 2;
    SDL_SetRenderDrawColor(renderer,caveLevel ? 17 : 20,
        caveLevel ? 25 : 31,caveLevel ? 37 : 29,255);
    SDL_Rect backdrop{0,0,780,580};
    SDL_RenderFillRect(renderer,&backdrop);
    for (int x=0; x<780; x+=80) {
        SDL_SetRenderDrawColor(renderer,caveLevel ? 24 : 25,
            caveLevel ? 36 : 40,caveLevel ? 52 : 35,255);
        SDL_RenderDrawLine(renderer,x,0,x+18,580);
        SDL_SetRenderDrawColor(renderer,caveLevel ? 29 : 30,
            caveLevel ? 43 : 47,caveLevel ? 61 : 39,255);
        SDL_RenderDrawLine(renderer,x+5,0,x+23,580);
    }
    const SDL_Color stone = caveLevel ? SDL_Color{91,101,116,255} : SDL_Color{105,91,72,255};
    for (int row=0; row<kMapHeight; ++row) {
        for (int col=0; col<kMapWidth; ++col) {
            const int tile=map[row][col];
            const int px=static_cast<int>((col-0.5f)*kPixelsPerUnit);
            const int py=static_cast<int>((row-0.5f)*kPixelsPerUnit);
            SDL_Rect rect{px,py,20,20};
            if (tile==1) {
                const int variant = (col * 7 + row * 3 + (caveLevel ? 2 : 0)) % 5;
                const GameAsset groundAssets[5] = {
                    GameAsset::Ground1, GameAsset::Ground2, GameAsset::Ground3,
                    GameAsset::Ground4, GameAsset::Ground5
                };
                SDL_Texture* stoneTexture = assets.get(groundAssets[variant]);
                if (stoneTexture) SDL_RenderCopy(renderer,stoneTexture,nullptr,&rect);
                else {
                    SDL_SetRenderDrawColor(renderer,stone.r,stone.g,stone.b,255);
                    SDL_RenderFillRect(renderer,&rect);
                    SDL_SetRenderDrawColor(renderer,55,49,42,255);
                    SDL_RenderDrawRect(renderer,&rect);
                    SDL_SetRenderDrawColor(renderer,145,126,98,255);
                    SDL_RenderDrawLine(renderer,px+2,py+2,px+17,py+2);
                    SDL_RenderDrawLine(renderer,px+2,py+2,px+2,py+17);
                    SDL_SetRenderDrawColor(renderer,75,65,52,255);
                    SDL_RenderDrawLine(renderer,px+3,py+17,px+17,py+17);
                    SDL_RenderDrawLine(renderer,px+17,py+3,px+17,py+17);
                }
            } else if (tile>=-4 && tile<=-1) {
                drawTriangle(renderer,tile,col,row);
            } else if (tile==5 || tile==6 || tile==7 || tile==51 || tile==52 || tile==61 || tile==62 || tile==71 || tile==72) {
                const bool water = tile==5 || tile==51 || tile==52;
                const bool black = tile==7 || tile==71 || tile==72;
                const SDL_Color liquidColor = water ? SDL_Color{35,135,220,255} : (black ? SDL_Color{25,25,32,255} : SDL_Color{230,75,30,255});
                SDL_Rect base{px,py+10,20,10};
                SDL_SetRenderDrawColor(renderer,stone.r,stone.g,stone.b,255);
                SDL_RenderFillRect(renderer,&base);
                if (tile==5 || tile==6 || tile==7) {
                    const GameAsset hazardAsset = water ? GameAsset::WaterHazard :
                        (black ? GameAsset::BlackHazard : GameAsset::FireHazard);
                    SDL_Texture* hazardTexture = assets.getAnimated(
                        hazardAsset, SDL_GetTicks() / 75u);
                    if (hazardTexture) {
                        SDL_Rect hazardRect{px,py,20,20};
                        SDL_RenderCopy(renderer,hazardTexture,nullptr,&hazardRect);
                    } else {
                        SDL_Rect liquid{px,py,20,10};
                        SDL_SetRenderDrawColor(renderer,liquidColor.r,liquidColor.g,liquidColor.b,255);
                        SDL_RenderFillRect(renderer,&liquid);
                    }
                } else {
                    const GameAsset triangleAsset = water ? GameAsset::WaterHazardTriangle :
                        (black ? GameAsset::BlackHazardTriangle : GameAsset::FireHazardTriangle);
                    SDL_Texture* triangleTexture = assets.getAnimated(
                        triangleAsset, SDL_GetTicks() / 75u);
                    const bool flip = tile==52 || tile==62 || tile==72;
                    if (triangleTexture) {
                        SDL_Rect triangleRect{px,py,20,20};
                        SDL_RenderCopyEx(renderer,triangleTexture,nullptr,&triangleRect,
                            0.0,nullptr,flip ? SDL_FLIP_HORIZONTAL : SDL_FLIP_NONE);
                    } else {
                        SDL_FPoint tri[3];
                        if (!flip) { tri[0]={static_cast<float>(px),static_cast<float>(py)}; tri[1]={static_cast<float>(px),static_cast<float>(py+10)}; tri[2]={static_cast<float>(px+20),static_cast<float>(py+10)}; }
                        else { tri[0]={static_cast<float>(px+20),static_cast<float>(py)}; tri[1]={static_cast<float>(px),static_cast<float>(py+10)}; tri[2]={static_cast<float>(px+20),static_cast<float>(py+10)}; }
                        SDL_Vertex v[3]{};
                        for (int i=0;i<3;++i) { v[i].position=tri[i]; v[i].color=liquidColor; }
                        SDL_RenderGeometry(renderer,nullptr,v,3,nullptr,0);
                    }
                }
            } else if ((tile==1001 || tile==1002 || tile==1003) && !collectedDiamonds_[row*kMapWidth+col]) {
                const SDL_Color color = tile==1001 ? SDL_Color{50,170,250,255} :
                    (tile==1002 ? SDL_Color{245,60,60,255} : SDL_Color{225,230,240,255});
                const GameAsset diamondAsset = tile==1001 ? GameAsset::BlueDiamond :
                    (tile==1002 ? GameAsset::RedDiamond : GameAsset::SilverDiamond);
                SDL_Texture* diamondTexture = assets.get(diamondAsset);
                if (diamondTexture) {
                    const int pulse = static_cast<int>(std::sin(SDL_GetTicks()*0.006f)*2.0f);
                    SDL_Rect diamondRect{px+1,py+1-pulse,18,18+pulse*2};
                    SDL_RenderCopy(renderer,diamondTexture,nullptr,&diamondRect);
                } else drawDiamond(renderer,px+10,py+10,color);
            }
        }
    }

    const int fireExitX=static_cast<int>(fireboyExit_.x*kPixelsPerUnit);
    const int fireExitY=static_cast<int>((fireboyExit_.y+1.26f)*kPixelsPerUnit);
    const int waterExitX=static_cast<int>(watergirlExit_.x*kPixelsPerUnit);
    const int waterExitY=static_cast<int>((watergirlExit_.y+1.26f)*kPixelsPerUnit);
    if (assets.get(GameAsset::FinishBoy)) {
        SDL_Rect dst{fireExitX-16,fireExitY-46,32,46};
        SDL_RenderCopy(renderer,assets.getFrame(GameAsset::FinishBoy,
            static_cast<std::size_t>(std::max(fireDoorFrame, 0))),nullptr,&dst);
    } else drawExit(renderer,fireExitX,fireExitY,SDL_Color{238,76,42,255});
    if (assets.get(GameAsset::FinishGirl)) {
        SDL_Rect dst{waterExitX-16,waterExitY-46,32,46};
        SDL_RenderCopy(renderer,assets.getFrame(GameAsset::FinishGirl,
            static_cast<std::size_t>(std::max(waterDoorFrame, 0))),nullptr,&dst);
    } else drawExit(renderer,waterExitX,waterExitY,SDL_Color{50,150,235,255});

    for (const auto& platform : extraPlatforms_) {
        if (platform.hanging) {
            const b2Vec2 end=platform.body->GetPosition();
            SDL_SetRenderDrawColor(renderer,170,150,115,255);
            SDL_RenderDrawLineF(renderer,platform.ropeAnchor.x*kPixelsPerUnit,
                platform.ropeAnchor.y*kPixelsPerUnit,end.x*kPixelsPerUnit,end.y*kPixelsPerUnit);
        }
        const b2Vec2 p=platform.body->GetPosition();
        SDL_Rect dst{static_cast<int>((p.x-platform.halfWidth)*kPixelsPerUnit),
                     static_cast<int>((p.y-platform.halfHeight)*kPixelsPerUnit),
                     static_cast<int>(platform.halfWidth*2*kPixelsPerUnit),
                     static_cast<int>(platform.halfHeight*2*kPixelsPerUnit)};
        if (assets.get(GameAsset::Platform)) SDL_RenderCopy(renderer,assets.get(GameAsset::Platform),nullptr,&dst);
        else drawPhysicsBox(renderer,platform.body,platform.halfWidth,platform.halfHeight,SDL_Color{150,158,169,255});
    }
    // Pulley ropes, wheels and platforms (Adventure 3).
    if (pulleys_.size() == 2) {
        SDL_SetRenderDrawColor(renderer,170,150,115,255);
        const b2Vec2 a=pulleys_[0].anchor, b=pulleys_[1].anchor;
        SDL_RenderDrawLineF(renderer,a.x*kPixelsPerUnit,a.y*kPixelsPerUnit,b.x*kPixelsPerUnit,b.y*kPixelsPerUnit);
        for (const auto& pl : pulleys_) {
            const b2Vec2 p=pl.body->GetPosition();
            SDL_RenderDrawLineF(renderer,pl.anchor.x*kPixelsPerUnit,pl.anchor.y*kPixelsPerUnit,
                p.x*kPixelsPerUnit,(p.y-pl.halfHeight)*kPixelsPerUnit);
            drawFilledCircle(renderer,static_cast<int>(pl.anchor.x*kPixelsPerUnit),
                static_cast<int>(pl.anchor.y*kPixelsPerUnit),5,SDL_Color{120,110,95,255});
            SDL_Rect dst{static_cast<int>((p.x-pl.halfWidth)*kPixelsPerUnit),
                         static_cast<int>((p.y-pl.halfHeight)*kPixelsPerUnit),
                         static_cast<int>(pl.halfWidth*2*kPixelsPerUnit),
                         static_cast<int>(pl.halfHeight*2*kPixelsPerUnit)};
            if (assets.get(GameAsset::Platform)) SDL_RenderCopy(renderer,assets.get(GameAsset::Platform),nullptr,&dst);
            else drawPhysicsBox(renderer,pl.body,pl.halfWidth,pl.halfHeight,SDL_Color{150,158,169,255});
        }
    }
    if (movingBox_) {
        const b2Vec2 p=movingBox_->GetPosition();
        SDL_Rect dst{static_cast<int>((p.x-0.95f)*kPixelsPerUnit),
                     static_cast<int>((p.y-0.95f)*kPixelsPerUnit),38,38};
        if (assets.get(GameAsset::MovingBox)) SDL_RenderCopyEx(renderer,assets.get(GameAsset::MovingBox),nullptr,&dst,
            -movingBox_->GetAngle()*180.0/b2_pi,nullptr,SDL_FLIP_NONE);
        else drawPhysicsBox(renderer,movingBox_,0.95f,0.95f,SDL_Color{153,112,67,255});
    }
    auto drawPlatform = [&](const b2Body* body, float halfWidth, float halfHeight) {
        if (!body) return;
        const b2Vec2 p=body->GetPosition();
        SDL_Rect dst{static_cast<int>((p.x-halfWidth)*kPixelsPerUnit),
                     static_cast<int>((p.y-halfHeight)*kPixelsPerUnit),
                     static_cast<int>(halfWidth*2*kPixelsPerUnit),
                     static_cast<int>(halfHeight*2*kPixelsPerUnit)};
        if (assets.get(GameAsset::Platform)) SDL_RenderCopy(renderer,assets.get(GameAsset::Platform),nullptr,&dst);
        else drawPhysicsBox(renderer,body,halfWidth,halfHeight,SDL_Color{150,158,169,255});
    };
    drawPlatform(slidingPlatform_,2.0f,0.4f);
    drawPlatform(pusherPlatform_,2.0f,0.4f);
    for (const auto& pusher : pushers_) {
        const b2Vec2 pos = pusher.body->GetPosition();
        const int cx=static_cast<int>(pos.x*kPixelsPerUnit);
        const int top=static_cast<int>((pos.y+0.2f)*kPixelsPerUnit);
        if (assets.get(GameAsset::Button)) {
            SDL_Rect buttonDst{cx-15,top-2,30,26};
            SDL_RenderCopy(renderer,assets.get(GameAsset::Button),nullptr,&buttonDst);
            if (pusher.pressed) {
                SDL_SetRenderDrawColor(renderer,100,245,135,220);
                SDL_RenderDrawRect(renderer,&buttonDst);
            }
        } else {
            SDL_SetRenderDrawColor(renderer,42,39,34,255);
            SDL_Rect housing{cx-15,top+4,30,18};
            SDL_RenderFillRect(renderer,&housing);
            SDL_SetRenderDrawColor(renderer,112,104,88,255);
            SDL_RenderDrawRect(renderer,&housing);
            SDL_Rect plate{cx-10,top,20,7};
            SDL_SetRenderDrawColor(renderer,pusher.pressed ? 230 : 178,
                pusher.pressed ? 174 : 150,pusher.pressed ? 72 : 92,255);
            SDL_RenderFillRect(renderer,&plate);
            SDL_SetRenderDrawColor(renderer,235,211,145,255);
            SDL_RenderDrawLine(renderer,cx-8,top+1,cx+8,top+1);
            drawFilledCircle(renderer,cx,top+14,3,
                pusher.pressed ? SDL_Color{90,230,120,255} : SDL_Color{90,80,62,255});
        }
    }

    // Hinged lever and stone mounting plate.
    const int lx=static_cast<int>(leverPos_.x*kPixelsPerUnit);
    const int ly=static_cast<int>((leverPos_.y+0.6f)*kPixelsPerUnit);
    if (leverBody_) {
    SDL_Rect mount{lx-18,ly-8,36,16};
    if (assets.get(GameAsset::LeverBase)) SDL_RenderCopy(renderer,assets.get(GameAsset::LeverBase),nullptr,&mount);
    else {
        SDL_SetRenderDrawColor(renderer,54,48,39,255);
        SDL_RenderFillRect(renderer,&mount);
        SDL_SetRenderDrawColor(renderer,190,160,100,255);
        SDL_RenderDrawRect(renderer,&mount);
    }
    if (leverBody_) {
        SDL_Rect leverDst{lx-8,ly-28,16,30};
        if (assets.get(GameAsset::Lever))
            SDL_RenderCopyEx(renderer,assets.get(GameAsset::Lever),nullptr,&leverDst,
                -leverBody_->GetAngle()*180.0/b2_pi,nullptr,SDL_FLIP_NONE);
        else drawPhysicsBox(renderer,leverBody_,0.25f,0.75f,
            platformEnabled_ ? SDL_Color{235,190,92,255} : SDL_Color{170,145,100,255});
    }
    drawFilledCircle(renderer,lx,ly,4,SDL_Color{225,190,110,255});
    }
}