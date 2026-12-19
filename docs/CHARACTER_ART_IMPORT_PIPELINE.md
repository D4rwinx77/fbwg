# Character Art Import Pipeline

This document describes how new separated PNG character artwork will be inspected, grouped, and converted for the native C++ game.

## Goal

The artist should be able to export PNG pieces into one drop folder. They should not have to manually create a deep folder tree or rename every frame before the first inspection.

The pipeline has two stages:

1. **Inventory and visual inspection** — automatically inspect every PNG, record metadata, and generate numbered contact sheets.
2. **Semantic grouping and game-data generation** — after the images have been visually identified, assign each image to a character part, animation state, and frame, then generate the native animation data.

The first stage is implemented as `tools/inspect_character_art.py`. The second stage is intentionally kept separate: image dimensions and alpha bounds cannot reliably tell whether an image is a head, leg, or a particular animation pose. That assignment must be based on the actual visual content, not a misleading size-only guess.

## 1. Drop the exported PNGs

For example, put all Soad Girl PNG exports anywhere under one folder:

```text
art_drop/
  image001.png
  export/
    frame_02.png
    frame_03.png
  another_export/
    image-final.png
```

No need to sort them into head/legs/state folders. Meaningful filenames are helpful but not required.

## 2. Run the inspector

From the repository root:

```powershell
python tools/inspect_character_art.py .\art_drop --character soadgirl
```

For Ooze Boy:

```powershell
python tools/inspect_character_art.py .\art_drop --character oozeboy
```

The tool creates `art_drop/_inspection/` containing:

- `manifest.draft.json`: every image, its relative path, SHA-256, dimensions, aspect ratio, transparent-pixel bounding box, and any filename-based role/state hints.
- `contact_sheet_01.jpg`, etc.: numbered thumbnails of every image, with the image index and original filename.

The index number is the stable reference used when reviewing the sheets. Original files are not modified or moved.

## 3. Group images from visual evidence

Use the contact sheets to identify which image is which. The final manifest will assign each image:

- `role`: `head`, `legs`, or another separate visual layer.
- `state`: `idle`, `falling`, `jumping`, `airborne_sideways`, or `running`.
- `frame`: zero-based frame order within that animation.
- `x`, `y`: layer position relative to the character origin.
- `ox`, `oy`: pivot/source origin inside the PNG, in source pixels.
- `head`: true only for the head layer, so the game can apply head rotation.

The inspector can infer simple role/state hints from filenames, but those hints are not treated as truth. A file named `image001.png` is still fully inventoried and visible in the contact sheet. Once the artwork is supplied, the assistant can inspect the sheets and prepare the semantic grouping; the user does not need to manually classify each PNG.

## 4. Preserve registration and scale

The important part is not that every frame has identical pixel dimensions. The important part is that each frame keeps a consistent character pivot:

- Head frames must align around the same head pivot.
- Leg frames must keep the same baseline.
- Transparent padding should be preserved when it carries alignment information.
- Do not flatten head and legs into one image; separate layers let the game animate them independently.

The manifest stores offsets explicitly, so the importer does not have to guess alignment from the cropped image bounds.

## 5. Native runtime path

The existing native renderer already supports layered character animation through:

- `CharPart`: PNG path and source origin.
- `CharLayer`: layer pivot/position, head-rotation flag, and ordered frame list.
- `CharState`: root offset and its layers.
- `GameAssets::getPart()`: cached SDL texture lookup.
- `Player::render()`: chooses the animation state and draws each layer.

The current `tools/gen_character_anim.py` creates these structures from SWF timelines for the original Fireboy and Watergirl. New PNG artwork does not contain SWF timeline/depth information, so it needs the visual-inspection + manifest route instead.

The next integration step is a manifest-to-C++ generator that emits the same `CharPart` / `CharLayer` / `CharState` data. The runtime can then render the new character using the same layered drawing code rather than a separate sprite implementation.

## Current status

- [x] PNG inventory, alpha-bound inspection, filename hints, and contact-sheet generation.
- [ ] Inspect actual Soad Girl / Ooze Boy PNG exports and assign semantic groups.
- [ ] Finalize per-layer pivots and frame order.
- [ ] Generate native animation data from the reviewed manifest.
- [ ] Connect generated character definitions to the generic player renderer.
- [ ] Verify visual alignment and animation timing in-game.

No Soad Girl or Ooze Boy artwork has been committed yet, so their actual frame grouping and pivots cannot be completed until the image files are available.
