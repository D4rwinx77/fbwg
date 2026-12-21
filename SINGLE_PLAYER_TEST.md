# Standalone Single-Player Test

This branch includes a minimal test map at `data/single_test.json`.

## Start it

1. Run the game normally and wait until the menu has finished loading.
2. Open the browser Developer Console.
3. Run one of these commands:

```js
__fbwgStartSingleTest("fb") // Fireboy
__fbwgStartSingleTest("wg") // Watergirl
```

The test scene uses the normal Level runtime with a dedicated flat map. It contains no puzzle devices, diamonds, or tutorial triggers. Only the selected character and matching door should be instantiated.

## Controls

- Fireboy: Arrow keys
- Watergirl: WASD
- R: restart the test level
- P: pause

## What this checks

- One-character spawn and matching door
- Character movement and jumping
- Ground collision and camera tracking
- Character death / game-over path
- Matching door opening / level-complete path
- Retry and level cleanup

The map uses test level ID `0` so it does not occupy a real campaign level's progress slot.

**Status:** static JSON and JavaScript checks have passed. Browser runtime behavior still needs to be tested.
