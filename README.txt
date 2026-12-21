Step 1 - room background + ground tiles only
Replace: fbwg_full_web_version/assets/atlasses/Temples/forest/TempleAssets.png  with the TempleAssets.png here.
Only 2 frames changed (pixel-exact check): BackGround0000 (260,520,256x256) and ForeGround0000 (520,520,256x256).
TempleAssets.json untouched. Atlas size unchanged (1024x2048). Both frames fully opaque.
Revert: git checkout -- fbwg_full_web_version/assets/atlasses/Temples/forest/TempleAssets.png
Sources: GAME/images/1137.png (room bricks), GAME/images/974,971,977,980.png (ground stone / leaf cells).
build_tiles.py + patch_atlas.py regenerate it (paths assume the repo root as cwd).
