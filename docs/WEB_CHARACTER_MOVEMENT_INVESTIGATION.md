# Web character movement and rig investigation

Scope: `fbwg_full_web_version` only. No Native C++ or `GAME/` work.

## Runtime source located

The external runtime URL in `url.txt` is mirrored in the public repository `qhya/3333333`, at:

`fireboy-and-watergirl/fireboy-and-watergirl-1/fireboy-and-watergirl-forest-temple.min.js`

This is the actual game bundle, not merely the P2 physics library. The source was inspected in the minified bundle. The findings below are extracted from its character class.

## Original visual rig

The original character class builds a root sprite and adds separate child sprites:

- legs: `{fire|water}_legs_idle0000`, with `running` frames 0000–0007 at 30 FPS;
- head: `idle` frames 0000–0029, `falling` 0000–0004, `jumping` 0000–0010, `rising` 0000–0004, at 30 FPS;
- ice legs: frames 0000–0004 at 10 FPS;
- each head/legs child uses `anchor.set(.5)`;
- the head and legs are children of the same `bodySprite` root. The source also creates a separate physics body and a feet sensor; the artwork bounds are not the collision body.

The head animation frame counts in the runtime are generic ranges (30 idle, 5 falling, 11 jumping, 5 rising). The actual atlas contains fewer frames for some Fireboy/Watergirl variants, so the source atlas and runtime naming should both be checked before using a frame range for a custom character.

## Original movement values found in runtime

The character class prototype defines:

| Property | Runtime value |
|---|---:|
| feetFriction | 0.5 |
| r1 | 0.48 |
| r2 | 0.2 |
| dr | 0.03 |
| y1 | 0.2 |
| y2 | -0.9 |
| jumpImpulse | 1 |
| jumpVelocity | 15.5 |
| jumpIceVelocity | 10 |
| runForce | 50 |
| floatForce | 30 |
| defaultMaxSpeed | 8.5 |
| waterIceMaxSpeed | 2 |
| absoluteMaxSpeed | 40 |

The body constructor creates a portal sensor (circle radius 0.1), two sensor/fixture structures using r1/r2/y1/y2, and a polygon fixture using the same geometry values. These are Box2D world units, not PNG pixels. The engine converts between pixels and meters through Phaser's Box2D `mpx/pxm` helpers. Exact body pixel dimensions therefore require the runtime's configured pixels-per-meter value and the complete body construction context.

Movement is sampled in the character `update()` method from `cursors.left/right/up.isDown`. Horizontal movement uses ground-contact normals and applies forces; jumping is gated by feet contacts / ground normal, applies an impulse, then sets or clamps vertical velocity. This is not a simple direct sprite translation.

## New character asset decision

The requested art direction is now **one complete full-body PNG per character**, not separate head and legs. The two generated assets are intended as static full-body sprites:

- `characters/soap-girl.png`
- `characters/ooze-boy.png`

They retain transparent RGBA backgrounds and use one root sprite each. Do not apply the original head/legs animation offsets to these sprites. The current manifest marks them as one-frame idle assets; run/jump/fall animation frames still need to be authored.

## What is and is not ready

Confirmed from runtime source: original character render hierarchy, animation frame ranges, anchor values, physics tuning constants, and the update-loop movement model.

Still needs verification before claiming equivalent gameplay: Phaser Box2D pixels-per-meter configuration, complete world/body construction and exact pixel-space collision dimensions, original cursor key mapping implementation, and visual scale/feet baseline of the new full-body PNGs. Original movement constants are a baseline only; Soap Girl and Ooze Boy have not been play-tested.

## Integration plan

Keep the new sprites as single full-body textures, create a per-character definition that maps their sprite texture and original baseline physics settings, then route the existing player-selection / character-construction path to the new definitions. Preserve the original physics body independently of sprite image dimensions. Add actual run/jump/fall art later without changing the collision body.
