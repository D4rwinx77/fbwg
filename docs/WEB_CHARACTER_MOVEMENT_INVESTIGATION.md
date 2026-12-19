# Web character movement and rig investigation

Scope: `fbwg_full_web_version` only. The native C++ experiment is not part of this design.

## What is confirmed from this repository

- `index.html` boots RequireJS and loads `fireboy-and-watergirl-forest-temple.min.js`.
- `version.js` loads Phaser 2.6, Phaser cache-buster, Spine and storage libraries from CDN.
- `url.txt` points to the actual game runtime hosted separately at `qhya.github.io/3333333/fireboy-and-watergirl/fireboy-and-watergirl-1`. The checked-in JS bundle is the P2 physics library, not the game logic. Therefore the exact original movement constants and input event handlers are not in this repository yet.
- `assets/atlasses/CharAssets.json` contains separate head and legs animation frames. Fireboy: head idle 19, run legs 8, jump head 11, rise head 5, fall head 5; Watergirl: head idle 30, run legs 8, jump head 11, rise head 11, fall head 11. Both have one idle-legs frame. The head frame dimensions vary by animation; legs are 130x172.
- `assets/tilemaps/tilesets/Chars.json` tags character tiles as `fb` and `wg`; it also classifies door and diamond tiles. Those tile entries are not the animated player rig.
- Tiled level object groups contain initial character placements. For example, Forest level 02 has character objects at x=40 and x=120, y=896 (64x64 object rectangles). This is level-object placement data, not proof of the sprite's physics-body size or anchor.

## Important distinction: visual rig vs physics body

The character should have one logical root position `(x,y)`. Rendered pieces are children of that root:

1. legs frame is drawn relative to the root;
2. head frame is drawn relative to the same root, using its own per-frame offset/pivot;
3. flipping left/right changes the rendered rig direction, not the collision body's width or position;
4. the physics body is a separate rectangle/capsule-like shape configured from measurements of the original runtime. Never use the PNG bounding box as the collision body.

This keeps the feet planted while head frames change dimensions, and prevents a head animation from moving the player's collision position.

## Movement and keyboard synchronization model

Use one input state per player, sampled once per simulation update. Do not move a sprite directly inside individual keydown events. Key events only set booleans; the update loop converts the current input state into horizontal velocity and a jump request. The physics world advances all players in the same simulation step, then render positions are copied from physics roots.

Suggested per-player state:

```js
{
  id: "p1",
  characterId: "fire",
  root: { x: 40, y: 896 },
  velocity: { x: 0, y: 0 },
  input: { left: false, right: false, jumpPressed: false },
  facing: 1,
  grounded: false,
  animation: "idle"
}
```

Per update:
- horizontal intent = right - left (-1, 0, +1);
- set horizontal velocity from intent and configured run speed;
- accept jump only on a grounded-to-jump transition; clear the one-shot jump request after consuming it;
- physics applies gravity, resolves platform collisions, and updates the root;
- choose animation from resolved state: airborne rising/falling before run/idle; run when horizontal intent is nonzero; idle otherwise;
- advance animation clocks from simulation delta, not from the number of rendered frames.

For local multiplayer, each player's input is independent but all players share the same simulation tick. For LAN/internet later, transmit input state or input transitions with tick numbers; do not transmit PNG frame changes or raw screen positions as the authoritative game state.

## PNG delivery format for the four characters

Provide transparent PNG files, not a single flattened full-body image. Use the same two-part rig as the original atlas:

- `head/idle_000.png ...`
- `head/jump_000.png ...`
- `head/rise_000.png ...`
- `head/fall_000.png ...`
- `legs/idle_000.png`
- `legs/run_000.png ... run_007.png`

For a first usable custom character, minimum set:
- one idle head;
- one idle legs;
- one run head (can reuse idle head);
- 8 run legs;
- one jump head;
- one rise head;
- one fall head.

PNG rules:
- RGBA with transparent background; no JPG.
- Each frame is a separate PNG, not a screenshot of a sprite sheet.
- Do not trim away transparent margins after alignment. If you do trim, record the trim offset in JSON.
- Keep the character's visual scale consistent with Fireboy/Watergirl.
- Keep feet baseline and horizontal center consistent across every legs frame.
- Keep the neck/shoulder connection consistent across head frames.
- Do not bake shadows, collision boxes, or level backgrounds into the character PNGs.
- Number frames from `000` in playback order.
- Head and legs are separate because the source atlas animates them independently.

Exact canvas dimensions and pivots will be set after measuring the atlas artwork and original runtime render scale. Do not resize the custom art to 130x172 just because the legs atlas frames happen to be that size.

## JSON contract

`character-rig.json` is the initial rig manifest. It defines the four IDs, asset paths, animation frame counts, layer order, proposed existing two-player key bindings, and explicit nulls for physics constants that still require runtime inspection.

The next investigation step is to obtain the actual game runtime source or inspect the running game in-browser. Then measure:
- Phaser world scale and tile size conversion;
- body width/height and body offset;
- gravity, run velocity, jump velocity and acceleration;
- whether input is polled in `update` or via key events;
- exact root-to-head and root-to-legs offsets;
- whether the engine uses P2 body coordinates or sprite coordinates.

Until those measurements are available, the constants stay unset rather than being guessed.
