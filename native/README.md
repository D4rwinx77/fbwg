# Fireboy & Watergirl — Native C++ port

This is a native C++ game port for Windows and Linux. It does **not** embed Flash, a browser, or an emulator.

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
- Original extracted Fireboy, Watergirl, stone block, hazard, diamond, exit, platform, crate, button and lever artwork loaded through SDL_image\n- Procedural Forest Temple backdrop with original stone tile variants
- Animated original water, fire and black hazard sprites, including diagonal hazard tiles (10–15 extracted frames each)
- Animated Fireboy and Watergirl finish-door sprites (22 extracted frames each)
- Original 49-frame death effect, played for either character before respawning
- Original Fireboy and Watergirl stair-exit animations after both doors finish opening
- Character sprite rendering preserves the original artwork aspect ratio
- Original-world scale: 20 screen pixels per physics unit
- Original gravity: (0, 26), fixed simulation step: 1/26 s

This is an incremental native recreation. Original extracted PNG artwork is now used for characters, terrain, hazards, diamonds, exits and interactive mechanisms. Character movement still uses the native physics controller; the full original menu/level flow remains future work.

## Build (Windows, Visual Studio 2022 or Build Tools)

Install CMake and Git, then from this directory:

```powershell
cmake -S . -B build -A x64
cmake --build build --config Release
.\build\Release\FireboyNative.exe
```

CMake downloads SDL2, SDL2_image and Box2D at configure time. An internet connection is required for the first configure.

## Build (Linux)

Install the build tools and clone the project:

```bash
sudo apt update
sudo apt install git cmake build-essential
git clone -b native-cpp-port https://github.com/D4rwinx77/fbwg.git
cd fbwg/native
cmake -S . -B build
cmake --build build -j$(nproc)
./build/FireboyNative
```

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
