#include "Game.h"

int main(int, char**) {
    Game game;
    if (!game.initialize()) return 1;
    game.run();
    game.shutdown();
    return 0;
}
