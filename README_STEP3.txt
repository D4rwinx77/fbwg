FBWG Step 3 - Ground edge warp patch

Files:
- patch_edges.py: applies the Step 3 JavaScript patch.

How to use:
1. Copy patch_edges.py into the web game folder containing:
   fireboy-and-watergirl-forest-temple.min.js
2. Open PowerShell/Terminal in that folder.
3. Preview only:
   python patch_edges.py --diff
4. Apply:
   python patch_edges.py
5. Undo:
   python patch_edges.py --revert
6. Change strength:
   python patch_edges.py --amp 2.2
   python patch_edges.py --amp 0

The script creates:
fireboy-and-watergirl-forest-temple.min.js.orig

Important:
- The original JavaScript file is not included in this package.
- The script expects exactly one occurrence of its target hook.
- Test the game visually and check performance after patching.
