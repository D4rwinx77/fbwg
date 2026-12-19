# Character System Investigation Report

Repository: `D4rwinx77/fbwg`  
Branch inspected: `native-cpp-port`  
Main game code: `ORG/fireboy-and-watergirl-forest-temple.min.js`  
Status: investigation notes; no gameplay code changed by this report.

## Project decisions

- The intended maximum is **four playable characters / four local players**.
- The camera should show the **whole level at once**, with all characters visible together. It should not independently follow each character.
- Current work is focused on understanding and extending character creation, visuals, animation, controls, and physics.
- The temporary Greenboy test character has been removed; future characters will be built as proper visual/behavior definitions, not tinted copies.
- No third exit, new win condition, or new level-completion rules are part of the current milestone.
- The user will design a new character's appearance when the project reaches the art/design stage.

## Confirmed asset-loading pipeline

The game loads the character texture atlas using Phaser's JSON-array atlas loader:

```javascript
this.game.load.atlasJSONArray(
    "CharAssets",
    "assets/atlasses/CharAssets.png",
    "assets/atlasses/CharAssets.json"
);
```

Files:
- `ORG/assets/atlasses/CharAssets.png`: packed texture image.
- `ORG/assets/atlasses/CharAssets.json`: frame metadata (frame names and rectangle coordinates/sizes).
- The inspected JSON atlas reports 239 frames and a 2048 x 2048 texture.

These are not 239 independent image files. Each named frame points to a rectangular region in the packed PNG. Phaser exposes those regions by frame name under the texture key `CharAssets`.

Confirmed frame-name families include:
- Fire: `fire_head_idle0000...`, `fire_head_jumping...`, `fire_head_rising...`, `fire_head_falling...`, `fire_legs_idle0000`, `fire_legs_running0000...`, `fire_ice_legs...`, `fire_stairs...`, `fire_glow0000`.
- Water: matching `water_...` families.

## Character class

RequireJS module:
- `States/Level/character`

The Level module imports this class and constructs characters with:
```javascript
new Character(game, x, y, "fb")
new Character(game, x, y, "wg")
```

The constructor currently:
1. Creates a Phaser group/sprite and adds it to `game.layers.chars`.
2. Enables Box2D on the character sprite and clears the default fixtures.
3. Creates custom Box2D fixtures for the body, feet sensor, and portal sensor.
4. Stores the logical character id in `this.data.char`.
5. Chooses the visual prefix: `fb` uses `fire`; every other id currently falls back to `water`.
6. Creates separate sprites for legs, head, and ice-legs animation.
7. Adds those sprites to `bodySprite`, and stores references in `this.bodyParts`:
   - `bodyParts.legs`
   - `bodyParts.head`
   - `bodyParts.ice`
8. Creates a `CharCursors` instance for the character id.

The head animation states include idle, falling, jumping, and rising. The legs have idle and running frames; the ice-legs sprite has a looping animation. The class also includes stair-climbing and death-smoke animations.


## Detailed atlas animation inventory

The atlas metadata was counted directly from `CharAssets.json`. For each original character, the current visual set contains:

| Piece / animation | Fireboy frames | Watergirl frames |
|---|---:|---:|
| Head idle | 19 | 30 |
| Head falling | 5 | 11 |
| Head jumping | 11 | 11 |
| Head rising | 5 | 11 |
| Legs idle | 1 | 1 |
| Legs running | 8 | 8 |
| Ice legs | 3 | 3 |
| Stairs | 30 | 30 |

The head, legs, and ice-legs are separate Phaser sprites. The stairs sequence is a separate animated sprite created when the character uses stairs. Each named frame is a rectangular cutout in the shared atlas PNG; the PNG is a packed sheet, while the JSON maps frame names to their coordinates and dimensions.

Examples of frame dimensions from the atlas (width x height):
- Legs idle/running: 130 x 172 for both characters.
- Fireboy head idle/falling: 130 x 162; jumping: 156 x 130; rising: 106 x 130.
- Watergirl head idle: 130 x 162; falling: 130 x 204; jumping: 174 x 142; rising: 132 x 143.
- Ice legs: Fireboy 72 x 88; Watergirl 66 x 110.
- Stairs: Fireboy 71 x 103; Watergirl 70 x 103.

### Implication for new character artwork

The new characters can follow the same separated-piece approach. A practical source-art layout is transparent PNGs for at least the animated head and legs, plus any character-specific ice/elemental piece and a stairs pose/sequence if that character needs it. The original game's final runtime format is not one PNG per animation frame: it packs named transparent frame images into `CharAssets.png` and indexes them in `CharAssets.json`. We can either maintain separate source PNG files during art production and pack them into an atlas later, or load individual PNGs directly; using the existing atlas pipeline is closer to the original game and keeps the character class consistent.

The user plans to create the new character appearance at the art stage. No new artwork has been requested or generated yet.

## Movement and animation

The character's `update()` method reads the cursor state and applies Box2D forces/impulses. It handles:
- Horizontal movement and acceleration.
- Jumping and jump restrictions.
- Ground-contact detection through the feet sensor.
- Ice movement/friction.
- Water/ice movement sounds.
- Head rotation/facing and animation-state selection.
- Legs animation and render ordering.
- Ice-legs visibility/animation.

Important: movement and character visuals are currently coupled to the logical character id in several places. This must be separated carefully before adding new character identities.

## Element / hazard identity

Current code is explicitly hard-coded for two logical ids:
- `fb` is treated as Fireboy.
- `wg` is treated as Watergirl.

Examples:
- Visual prefix selection: `fb` => `fire`, otherwise => `water`.
- `liquidTouched()` kills on liquid type 7 for both, type 6 for `wg`, and type 5 for `fb`.
- `setFriction()` has separate ice behavior for `fb` and `wg`.
- Jump and ice-step sounds are selected using `fb` / `wg`.

Therefore, using `"wg"` as Greenboy's identity reuses Watergirl's elemental/gameplay behavior; changing only the tint does not create a truly independent character type.

## Controls

RequireJS module:
- `States/Level/CharCursors`

Current keyboard mappings:
- Watergirl id `wg`: W / A / D.
- Fireboy/default branch: Arrow Up / Left / Right.
- Prototype id `gp`: T / F / H.

The third-character prototype currently constructs the character with id `"wg"`, then manually replaces its cursor keys with T/F/H. The `gp` mapping branch exists, but the current spawned prototype does not use it because its id is still `"wg"`.

Touch-control setup has special handling for only `fb` and `wg`. Four-player input will need a deliberate control-layout design; simply adding more ids is not enough.

## Level integration and current prototype

RequireJS module:
- `States/Level/Level`

The level parses the Tiled `Chars` object group and creates the original characters and doors from object properties. Original player ids are `fb` and `wg`.

The experimental third player is currently added directly in `createCharObjects()` at approximately `(160, 896)`, using `"wg"` as its logical id. Its legs and head are tinted green (`65280`), and T/F/H keys are assigned manually.

The original level remains a two-player game (`fb` and `wg`). The previous Greenboy experiment was removed in commit `9ad816ba5a2df7b9e3d9281def3c0a4f3e84e010`. Existing completion, touch-control, and tutorial code remains two-player-oriented.

## Camera observation

RequireJS module:
- `States/Level/CameraManager`

The current camera manager calculates its view from the positions of `pers1` and `pers2`, then adjusts scale and position to keep them in view. It also calculates an initial minimum scale based on the complete level dimensions, but its normal update subsequently frames the two original characters.

This differs from the desired project behavior: a stable whole-level view that keeps up to four players visible together. Camera work is a separate future task; the current focus remains the character system.

## Suggested architecture for a four-character system

Before adding more gameplay behavior, refactor toward data-driven character definitions rather than scattering `fb` / `wg` checks through the class.

A future definition/configuration per character should describe:
- Stable character id (for example `fb`, `wg`, `gp`, and a fourth id).
- Atlas frame prefix / visual asset set.
- Controls (left, right, jump).
- Element or hazard immunity rules.
- Ice friction and movement parameters.
- Jump/run tuning.
- Sound mapping.
- Optional special abilities.

The Character class should consume a definition and create its sprites, physics body, animations, and cursors from that definition. Level should create a list of players from level data/configuration rather than hard-code `pers1` through `pers4` throughout the game.

This is a design direction only; it has not been implemented.

## Next investigation steps

1. Trace every reference to `pers1`, `pers2`, `"fb"`, and `"wg"` in the level, UI, hazards, camera, and devices.
2. Inspect the complete atlas frame inventory and identify all reusable visual parts.
3. Map the full character animation lifecycle and the exact conditions for each animation.
4. Design a data-driven character definition while preserving current Fireboy and Watergirl behavior.
5. Only then prepare the character art integration point for the user's custom design.
6. After the character system supports four players, separately implement the requested whole-level camera behavior.

## Source files inspected

- `ORG/fireboy-and-watergirl-forest-temple.min.js`
- `ORG/assets/atlasses/CharAssets.png`
- `ORG/assets/atlasses/CharAssets.json`

The report was updated after removing the temporary Greenboy experiment. No art assets were changed.
