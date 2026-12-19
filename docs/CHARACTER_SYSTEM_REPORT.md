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
- Character selection must enforce **unique character choices**: no two active players may select the same character.
- Every selected character must have its **own matching exit door**. A player completes their route by reaching the door assigned to that character; the level's completion policy must account for every selected player reaching their own door.
- The four selectable character identities are Fireboy, Watergirl, Soad Girl, and Ooze Boy. With unique selection, the maximum is four players, and a two- or three-player session uses a unique subset of those characters.
- The two planned additional characters are named **Soad Girl** and **Ooze Boy**. These are the approved display names; suggested stable code ids are `soadgirl` and `oozeboy` (not yet implemented).
- The user is designing the artwork for both new characters as separated transparent pieces.
- No third exit, new win condition, or new level-completion rules are part of the current milestone.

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

The new characters should follow the same separated-piece approach. Keep each animation frame as an individual transparent PNG during art production, then pack them into the existing runtime atlas (`CharAssets.png` + `CharAssets.json`). The atlas packer decides the final rectangle coordinates; artists should not manually arrange frames into a single 2048 x 2048 canvas unless we explicitly choose a hand-packed workflow. See the source-art checklist below for frame families and naming.

The user is designing the artwork for **Soad Girl** and **Ooze Boy**. No artwork files have been integrated into the repository yet.


## New character artwork handoff: Soad Girl and Ooze Boy

Use these display names exactly:
- **Soad Girl** — suggested code id: `soadgirl`.
- **Ooze Boy** — suggested code id: `oozeboy`.

The ids are proposals for future implementation, not yet present in game code.

### Recommended source-art file structure

Keep every animation frame as its own transparent PNG. Use one folder per character:

```text
character_art/
├── soadgirl/
│   ├── head/
│   │   ├── idle/
│   │   ├── falling/
│   │   ├── jumping/
│   │   └── rising/
│   ├── legs/
│   │   ├── idle/
│   │   └── running/
│   ├── ice_legs/          # optional, if this character needs it
│   └── stairs/            # climbing sequence
└── oozeboy/
    ├── head/
    │   ├── idle/
    │   ├── falling/
    │   ├── jumping/
    │   └── rising/
    ├── legs/
    │   ├── idle/
    │   └── running/
    ├── ice_legs/          # optional, if this character needs it
    └── stairs/            # climbing sequence
```

### Frame naming convention

Use four-digit, zero-padded frame numbers, matching the existing atlas naming style:

```text
soadgirl_head_idle0000.png
soadgirl_head_idle0001.png
soadgirl_head_falling0000.png
soadgirl_head_jumping0000.png
soadgirl_head_rising0000.png
soadgirl_legs_idle0000.png
soadgirl_legs_running0000.png
soadgirl_ice_legs0000.png
soadgirl_stairs0000.png

oozeboy_head_idle0000.png
oozeboy_head_falling0000.png
oozeboy_head_jumping0000.png
oozeboy_head_rising0000.png
oozeboy_legs_idle0000.png
oozeboy_legs_running0000.png
oozeboy_ice_legs0000.png
oozeboy_stairs0000.png
```

Repeat the relevant numbered files for each frame in an animation. The original code currently expects these animation families: head idle/falling/jumping/rising; legs idle/running; optional ice legs; and a separate stairs sequence. The death-smoke animation is shared and does not need to be redrawn for each character unless a custom effect is desired.

### Canvas, alignment, and packing rules

- Every PNG must have a transparent background (RGBA).
- Keep a consistent character pivot: the visual center of the assembled character should align with local origin `(0, 0)`, because the current head, legs, and ice sprites are all created at local `(0, 0)` with `anchor.set(0.5)`.
- Keep the head and legs artwork positioned consistently relative to that pivot across all frames. Do not crop each frame tightly in a way that makes the character visibly jump around between frames. If frame bounds vary, preserve consistent transparent padding / registration.
- Keep the legs frames the same canvas size and baseline; keep head frames registered to the same head pivot. The visible pixels may vary, but the pivot must not drift.
- Do not combine head and legs into one flattened image; they are separate animated sprites.
- Do not put all frames on one manually composed sheet yet. The current game uses a JSON atlas: each PNG becomes a named frame, and the atlas packer writes its rectangle into `CharAssets.json`.
- Existing atlas is 2048 x 2048, but that is the current atlas size, not a requirement that each character's source sheet be 2048 x 2048.

### Initial animation frame targets

For a first working pass, use these as practical targets based on the existing characters (not strict requirements):
- Head idle: 8–12 frames.
- Head falling: 4–5 frames.
- Head jumping: 6–8 frames.
- Head rising: 4–5 frames.
- Legs idle: 1 frame.
- Legs running: 6–8 frames.
- Ice legs: 3–5 frames only if needed.
- Stairs: 8–12 frames if the character needs a custom climbing sequence.

These are suggested starting counts, not exact copies of the original frame counts. We can adjust after seeing the finished art and checking the animation timing.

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

The temporary third-character prototype and its T/F/H override were removed. Only the original `fb` and `wg` players are currently constructed.

Touch-control setup has special handling for only `fb` and `wg`. Four-player input will need a deliberate control-layout design; simply adding more ids is not enough.

## Level integration and current player setup

RequireJS module:
- `States/Level/Level`

The level parses the Tiled `Chars` object group and creates the original characters and doors from object properties. Original player ids are `fb` and `wg`.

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


## Native C++ character-piece extraction and grouping

The native port already has an automated grouping pipeline for the original SWF characters. The useful source is `tools/gen_character_anim.py`; it should be treated as the reference for how separated art is assembled, rather than manually sorting hundreds of extracted PNGs.

### What the original SWF says

- `GAME/scripts/FireBoy.as` declares `mc_1` through `mc_5` on symbol 1058.
- `GAME/scripts/WaterGirl.as` declares the same five MovieClip layers on symbol 560.
- `GAME/symbolClass/symbols.csv` maps symbol 1058 to `FireBoy` and 560 to `WaterGirl`.
- The exported standalone character sprites are in `GAME/char`; animated sub-symbol frames are in `GAME/sprites/DefineSprite_<id>/`.

### How the generator groups pieces

`tools/gen_character_anim.py` parses the SWF display lists directly:

1. It opens the root FireBoy / WaterGirl symbol.
2. It finds child display-list entries named `mc_1` through `mc_5`, which are the five character states.
3. For each state, it reads the first frame's display-list depths. Each depth becomes a separate visual layer.
4. If a layer references an animated sprite symbol, it collects every frame from that sprite directory (the animated head).
5. Otherwise, it walks the matching frame/depth through the state timeline and rasterizes each vector shape into an individual PNG (the body/legs animation).
6. It preserves the SWF transform offsets and writes the ordered paths, offsets, layer type, and frame counts into `native/src/CharacterAnimData.h`.
7. `Assets.cpp` loads each unique part once; `Player.cpp` selects one of the five states and draws its layers using the stored offsets and pivot.

The generated data uses `CharPart`, `CharLayer`, and `CharState`. A part stores a PNG path plus its source origin; a layer stores whether it is the head, its local transform, and its frame sequence; a state stores the root transform and its layers.

### Important finding for the new custom PNG pieces

The generator is currently **SWF-driven**, not a general-purpose folder importer. It can automatically understand original Flash MovieClips because their timeline, symbol IDs, display-list depths, and transforms are encoded in the SWF. A folder of custom PNGs does not contain that structural information.

For Soad Girl and Ooze Boy, the simple reliable route is therefore:
- Keep each exported PNG as a separate file.
- Group files by character, body part, animation name, and frame number using a predictable filename/folder convention.
- Generate a small manifest (or generated C++ data) from those names, with explicit per-part offsets/pivots and animation frame order.
- Load the generated part list through the same `GameAssets::getPart()` path.

This avoids requiring the user to manually build a sprite atlas or requiring the model to guess which PNG belongs to which animation. The visual grouping can be automated from filenames; only the initial semantic assignment (which files are head/legs/etc.) and pivot values need to be known.

No new character assets or runtime code were changed as part of this investigation.


## Native C++ four-player expansion: current coupling points

The native port is a separate implementation from the Phaser/RequireJS version. Its current player count is also hard-coded to two, but the coupling points are different:

- `Player::Kind` has only `Fireboy` and `Watergirl`.
- `Player::handleEvent()` selects A/D/W for Fireboy and arrows for every non-Fireboy player.
- `Player::render()` selects only `fire_states` or `water_states`; the new characters cannot be rendered by this enum without adding a visual definition.
- `Game` owns exactly two `unique_ptr<Player>` members, calls both directly in event/update/render/shutdown, and stores two fixed finish positions.
- `HazardContactListener` stores separate death flags and exit-contact counts for Fireboy and Watergirl. It also hard-codes the elemental diamond rules.
- `Level` exposes exactly two start positions and two exit positions. Its current event signature accepts two player positions.
- The current door animation and completion sequence is explicitly a Fireboy-door + Watergirl-door sequence.

### Safe refactor boundary

The lowest-risk order for a four-player native expansion is:

1. Introduce a `CharacterDefinition` / player configuration that separates stable identity, visual animation set, controls, hazard immunity, and optional exit role.
2. Keep the existing Fireboy and Watergirl definitions behavior-identical, and make their current enum-based behavior pass through those definitions.
3. Replace the two owned player pointers in `Game` with an ordered player collection; centralize event, update, render, respawn, and cleanup loops.
4. Replace per-character death booleans with player-specific death requests (or a collection keyed by player identity).
5. Preserve the existing two exit/door rules as the default level policy. Do not invent extra exits or change the win condition while adding character slots.
6. Add Soad Girl and Ooze Boy as selectable visual/controls definitions only after their PNG frames and pivots are supplied and grouped.
7. Add a character-selection phase that rejects duplicate character assignments and records the selected character for each player.
8. Extend level data so each selected character has a distinct matching start/door assignment; generalize exit-contact tracking and the finish sequence to iterate over the selected players rather than assuming exactly Fireboy + Watergirl.

This keeps the current two-player level behavior stable while preparing the code to host up to four local player objects. The fourth-player exit/finish policy remains deliberately unchanged until the project owner defines how the extra players participate in the existing finish condition.

No native gameplay source was changed in this investigation; the report documents the current coupling and the safe refactor sequence.


## Confirmed selection and exit rules

The project owner confirmed that **duplicate character picks are not allowed**. Each active player must choose a different character from the four available identities. This means sessions can contain one to four players, with no repeated character identity.

Each selected character must also have an individual matching door/exit. The finish system must therefore track the selected roster and require every selected player to reach their own assigned door before the session completes. The old fixed Fireboy + Watergirl door sequence is not the final design; it is only the legacy behavior to preserve until the generalized selected-player exit system is implemented.

For example:
- 2 players: two different characters, each with their own matching door.
- 3 players: three different characters, each with their own matching door.
- 4 players: all four characters, each with their own matching door.

This rule affects character selection, level object data, door visuals/identifiers, collision/contact tracking, HUD/finish state, and level completion logic.


## PNG character-art inspection pipeline

A first-stage importer tool now exists at `tools/inspect_character_art.py`. It accepts a single drop folder of PNGs (including nested subfolders), inventories every readable image, records dimensions/aspect ratio/transparent alpha bounds/SHA-256, adds conservative filename-based role and animation-state hints, and creates numbered contact sheets plus `manifest.draft.json`. It does not move or rename source artwork.

Usage:
```powershell
python tools/inspect_character_art.py .\art_drop --character soadgirl
python tools/inspect_character_art.py .\art_drop --character oozeboy
```

The contact sheets are the bridge between raw images and semantic grouping. Pixel dimensions alone cannot reliably distinguish a head from legs or infer animation order. Once the user's artwork is supplied, inspect the contact sheets and prepare the reviewed manifest (role, state, frame order, layer offset, and pivot) without asking the user to manually sort every image.

Pipeline details and current milestones are documented in `docs/CHARACTER_ART_IMPORT_PIPELINE.md`.

Current implementation status: inspection/contact-sheet generation is implemented; manifest-to-C++ generation and runtime registration are still pending. No custom character PNGs have been supplied or integrated yet.
