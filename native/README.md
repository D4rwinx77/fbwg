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
- Two-position physical lever switch: push it across centre to move the FIRST vertical bar down/up
- Two weight-sensitive pressure plates linked to the second vertical platform
- Procedural Forest Temple backdrop, beveled stone tiles and mechanical switch details
- Procedural character animation: alternating run cycle, arm swing, idle stance and airborne pose
- Original-world scale: 20 screen pixels per physics unit
- Original gravity: (0, 26), fixed simulation step: 1/26 s

This is an incremental native recreation. The switch and lever physics are now implemented with Box2D, while the current visuals are procedural approximations. Original sprites/animation clips, menus, and the remaining stages are still to be ported from `GAME/scripts/level.as` and the exported assets.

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
- Push the hinged lever with either character to toggle its platform
- Stand on either pressure plate to move the second platform
- Escape: quit

## Source mapping

- `GAME/scripts/level.as`: level construction, physics tuning and per-frame movement
- `GAME/scripts/ContactListener.as`: ground contacts, hazards, finish triggers and diamonds
- `GAME/scripts/Game.as`: menus, stage selection and progress


## Adventure progression

Adventure 1 and the original Adventure 2 tile layout are included. After both characters reach their exits, press **N** to load Adventure 2. Level 2 uses its own start/exit coordinates, diamonds, hazards, hanging platforms, and sliding-platform collision bodies.


Adventure 2 now renders its own extracted tile map, includes physically suspended rope platforms, and has four pressure buttons linked in pairs to the two sliding platforms.
