# Fireboy & Watergirl — Native C++ port

This is a native Windows game port. It does **not** embed Flash, a browser, or an emulator.

## Current milestone

- SDL2 window and input loop
- Box2D 2.4 physics world
- Two controllable player bodies
- Original-world scale: 20 screen pixels per physics unit
- Original gravity: (0, 26), fixed simulation step: 1/26 s

The first commit is the playable engine foundation, not a complete recreation yet. Original stage geometry, sprites/animation clips, hazards, switches, collectibles, doors, and menus will be ported incrementally from `GAME/scripts/level.as` and the exported assets.

## Build (Windows, Visual Studio 2022 or Build Tools)

Install CMake and Git, then from this directory:

```powershell
cmake -S . -B build -A x64
cmake --build build --config Release
.\build\Release\FireboyNative.exe
```

CMake downloads SDL2 and Box2D at configure time. An internet connection is required for the first configure.

## Controls

- Fireboy: A / D to move, W to jump
- Watergirl: Left / Right to move, Up to jump
- Escape: quit

## Source mapping

- `GAME/scripts/level.as`: level construction, physics tuning and per-frame movement
- `GAME/scripts/ContactListener.as`: ground contacts, hazards, finish triggers and diamonds
- `GAME/scripts/Game.as`: menus, stage selection and progress
