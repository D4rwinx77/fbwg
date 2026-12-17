#include "Level.h"
#include "LevelData.h"

#include <cstdint>

namespace {
constexpr float kPixelsPerUnit = 20.0f;
constexpr int kMapWidth = 39;
constexpr int kMapHeight = 29;
constexpr uintptr_t kBlueDiamond = 11u;
constexpr uintptr_t kRedDiamond = 12u;
constexpr uintptr_t kSilverDiamond = 13u;
constexpr uintptr_t kFireboyExit = 21u;
constexpr uintptr_t kWatergirlExit = 22u;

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
}

Level::Level(b2World& world) : world_(&world), collectedDiamonds_(kMapWidth * kMapHeight, false) {
    b2BodyDef groundDef;
    b2Body* ground = world.CreateBody(&groundDef);
    for (int row=0; row<kMapHeight; ++row) {
        for (int col=0; col<kMapWidth; ++col) {
            const int tile=kAdventure1Map[row][col];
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

    // Adventure 1 exit coordinates are read from the original level.as constructor.
    addExit(world,32.0f,4.5f,kFireboyExit);
    addExit(world,35.0f,4.5f,kWatergirlExit);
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

void Level::render(SDL_Renderer* renderer) const {
    const SDL_Color stone{112,96,78,255};
    for (int row=0; row<kMapHeight; ++row) {
        for (int col=0; col<kMapWidth; ++col) {
            const int tile=kAdventure1Map[row][col];
            const int px=static_cast<int>((col-0.5f)*kPixelsPerUnit);
            const int py=static_cast<int>((row-0.5f)*kPixelsPerUnit);
            SDL_Rect rect{px,py,20,20};
            if (tile==1) {
                SDL_SetRenderDrawColor(renderer,stone.r,stone.g,stone.b,255);
                SDL_RenderFillRect(renderer,&rect);
                SDL_SetRenderDrawColor(renderer,139,121,98,255);
                SDL_RenderDrawRect(renderer,&rect);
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
                    SDL_Rect liquid{px,py,20,10};
                    SDL_SetRenderDrawColor(renderer,liquidColor.r,liquidColor.g,liquidColor.b,255);
                    SDL_RenderFillRect(renderer,&liquid);
                } else {
                    SDL_FPoint tri[3];
                    if (tile==51 || tile==61 || tile==71) { tri[0]={static_cast<float>(px),static_cast<float>(py)}; tri[1]={static_cast<float>(px),static_cast<float>(py+10)}; tri[2]={static_cast<float>(px+20),static_cast<float>(py+10)}; }
                    else { tri[0]={static_cast<float>(px+20),static_cast<float>(py)}; tri[1]={static_cast<float>(px),static_cast<float>(py+10)}; tri[2]={static_cast<float>(px+20),static_cast<float>(py+10)}; }
                    SDL_Vertex v[3]{};
                    for (int i=0;i<3;++i) { v[i].position=tri[i]; v[i].color=liquidColor; }
                    SDL_RenderGeometry(renderer,nullptr,v,3,nullptr,0);
                }
            } else if ((tile==1001 || tile==1002 || tile==1003) && !collectedDiamonds_[row*kMapWidth+col]) {
                const SDL_Color color = tile==1001 ? SDL_Color{50,170,250,255} :
                    (tile==1002 ? SDL_Color{245,60,60,255} : SDL_Color{225,230,240,255});
                drawDiamond(renderer,px+10,py+10,color);
            }
        }
    }

    drawExit(renderer,640,static_cast<int>((4.5f+1.26f)*kPixelsPerUnit),SDL_Color{238,76,42,255});
    drawExit(renderer,700,static_cast<int>((4.5f+1.26f)*kPixelsPerUnit),SDL_Color{50,150,235,255});
}