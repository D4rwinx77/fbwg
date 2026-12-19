# Character asset preview

This folder is a small isolated preview harness for the new full-body Soap Girl and Ooze Boy PNGs.

## Setup

Place the supplied PNG files at:

- `characters/soap-girl.png`
- `characters/ooze-boy.png`

Keep their transparent backgrounds. The preview currently draws each complete PNG as one sprite and does not require a body-parts coordinate JSON.

## Run

Open `character-preview.html` in a modern browser. If the browser blocks local image loading from a file URL, run a static server from this directory, for example:

```powershell
py -m http.server 8000
```

Then open `http://localhost:8000/character-preview.html`.

Controls:
- Player 1: A / D to move, W to jump.
- Player 2: Left / Right arrows to move, Up arrow to jump.
- R resets both players.

This is deliberately an isolated visual/input/grounding test. Its simple gravity and movement values are preview-only and are not claimed to match the original Box2D game. The original game integration remains a separate step.
