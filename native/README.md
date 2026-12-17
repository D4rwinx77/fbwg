# Fireboy & Watergirl — Native C++ port

This is a native Windows game port. It does **not** embed Flash, a browser, or an emulator.

## Current milestone

- SDL2 window and input loop
- Box2D 2.4 physics world
- Two controllable player bodies with grounded jumping
- Adventure 1 terrain, water/fire/black hazards and respawning
- Character-specific diamonds and collection counters
- Character-specific exit sensors and a two-player completion condition
- Dynamic pushable crate from the original Adventure 1 setup
- Lever-operated vertical sliding platform (press E near the lever)
- Original-world scale: 20 screen pixels per physics unit
- Original gravity: (0, 26), fixed simulation step: 1/26 s

This is an incremental native recreation. The current player and environment visuals are still placeholders; original sprites/animation clips, the complete switch/pusher mechanics, menus, and the remaining stages are still being ported from `GAME/scripts/level.as` and the exported assets.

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
- E: toggle the Adventure 1 lever when standing near it
- Escape: quit

## Source mapping

- `GAME/scripts/level.as`: level construction, physics tuning and per-frame movement
- `GAME/scripts/ContactListener.as`: ground contacts, hazards, finish triggers and diamonds
- `GAME/scripts/Game.as`: menus, stage selection and progress
