"""
Step 2 - goo colour (GreenBox / GreenBoxLeft / GreenBoxRight) -> original Flash dark green.

Run from the web folder (where index.html is), with GroundAssets.png (the new one) next to index.html:
    python patch_and_diff_step2.py            # patch + diff report
    python patch_and_diff_step2.py --diff     # compare only
    python patch_and_diff_step2.py --revert   # restore original
Needs: pip install pillow numpy
"""
import os, sys, json, shutil
import numpy as np
from PIL import Image, ImageChops
D = os.path.join("assets", "atlasses")
TARGET, JSON_ = os.path.join(D, "GroundAssets.png"), os.path.join(D, "GroundAssets.json")
BACKUP, NEW, REPORT = TARGET + ".orig", "GroundAssets.png", "diff_report_step2.png"
PREFIX = "GreenBox"                       # only frames whose name starts with this may change

def frames():
    fr = json.load(open(JSON_))["frames"]
    it = fr.items() if isinstance(fr, dict) else [(f["filename"], f) for f in fr]
    return [(k, v["frame"]) for k, v in it if k.startswith(PREFIX)]
def box(f): return (f["x"], f["y"], f["x"] + f["w"], f["y"] + f["h"])

if "--revert" in sys.argv:
    if not os.path.exists(BACKUP): sys.exit("No backup: " + BACKUP)
    shutil.copyfile(BACKUP, TARGET); sys.exit("Restored " + TARGET)
for p in (TARGET, JSON_, NEW):
    if not os.path.exists(p): sys.exit("Missing: " + p + "  (run from the web folder)")
if not os.path.exists(BACKUP): shutil.copyfile(TARGET, BACKUP); print("Backup ->", BACKUP)
orig, new = Image.open(BACKUP).convert("RGBA"), Image.open(NEW).convert("RGBA")
if orig.size != new.size: sys.exit("Atlas size differs %s vs %s" % (orig.size, new.size))
fl = frames(); res = orig.copy()
for _, f in fl: res.paste(new.crop(box(f)), box(f)[:2])
ao, ar = np.array(orig), np.array(res)
ch = (ao != ar).any(2); mask = np.zeros(ch.shape, bool)
for _, f in fl: x0, y0, x1, y1 = box(f); mask[y0:y1, x0:x1] = True
print("Frames patched        :", len(fl), "(%s*)" % PREFIX)
print("Atlas size            :", res.size, "(unchanged)")
print("Changed pixels        :", int(ch.sum()))
print("Changed outside frames:", int((ch & ~mask).sum()), "(must be 0)")
print("Alpha channel changed :", int((ao[..., 3] != ar[..., 3]).sum()), "px (must be 0)")
# report: original | new | diff for 3 sample frames
names = [k for k, _ in fl]; pick = [n for n in ("GreenBox0000", "GreenBox0007", "GreenBoxLeft0005") if n in names] or names[:3]
fd = dict(fl); sheet = Image.new("RGB", (3 * 170 + 10, len(pick) * 150 + 10), (60, 60, 60))
for i, n in enumerate(pick):
    b = box(fd[n]); o, w = orig.crop(b), res.crop(b)
    d = np.abs(np.array(o).astype(int) - np.array(w).astype(int)).sum(2); h = (255 * np.clip(d / 200, 0, 1)).astype("uint8")
    hm = Image.fromarray(np.stack([h, h // 3, 255 - h], 2).astype("uint8")).convert("RGBA")
    for j, im in enumerate((o, w, hm)):
        im = im.resize((im.width * 3, im.height * 3), Image.LANCZOS); sheet.paste(im.convert("RGB"), (10 + j * 170, 10 + i * 150))
sheet.save(REPORT); print("Report ->", REPORT, "(original | new | difference)")
if "--diff" in sys.argv: sys.exit("--diff: nothing written")
res.save(TARGET); print("Patched ->", TARGET, "| undo: python patch_and_diff_step2.py --revert")
