# Soap Girl and Ooze Boy runtime test

Branch: `native-cpp-port`

## What changed

- The game preloader now loads `assets/atlasses/NewCharAssets.png` with `atlasJSONHash`.
- The complete `NewCharAssets.json` contains all 235 supplied frames and points to `NewCharAssets.png`.
- The existing `fb` player renders `soapgirl_full_pose_001.png`.
- The existing `wg` player renders `oozeboy_full_pose_001.png`.
- The original Fireboy/Watergirl body-part sprites are hidden, while their original Box2D body, feet sensor, movement, collision and elemental identity are retained.
- Keyboard mapping:
  - Soap Girl / existing `fb` slot: F left, T jump, H right.
  - Ooze Boy / existing `wg` slot: J left, I jump, L right.

## Pull and run

```powershell
git switch native-cpp-port
git pull --ff-only origin native-cpp-port
cd .\fbwg_full_web_version
py -m http.server 8000
```

Open `http://localhost:8000`.

If you use a different static server, serve the contents of `fbwg_full_web_version` as the web root so the relative `assets/` paths resolve.

## Current visual limitation

The runtime currently uses the first full-body frame for each character as a static sprite. It does not yet switch through the other full-pose/head/limb frames for running or jumping. Physics and collision still come from the original two character definitions. The new sprites have not yet been verified in a live browser session; please report any console or network error from the first run.
