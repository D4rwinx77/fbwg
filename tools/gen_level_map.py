#!/usr/bin/env python3
"""Extract an adventure tile map from GAME/scripts/level.as as a C++ array.

Usage: gen_level_map.py <adventure-number>   (prints C++ to stdout)
_loc11_ = blue diamond (1001), _loc12_ = red diamond (1002) in the original.
"""
import re, sys

def extract(num):
    src = open('GAME/scripts/level.as', encoding='utf-8').read()
    start = src.index('else if(param1 == "adventure")')
    m = re.search(r'if\(param2 == %d\)\s*\{\s*this\.LevelArray = (.*?)\);\s*this\.CreateGround' % num,
                  src[start:], re.S)
    body = m.group(1).replace('_loc11_', '1001').replace('_loc12_', '1002')
    rows = re.findall(r'newArray\(([\d,\-]+)\)', re.sub(r'\s+', '', body))
    return [[int(v) for v in r.split(',')] for r in rows]

if __name__ == '__main__':
    n = int(sys.argv[1]); rows = extract(n)
    assert all(len(r) == 39 for r in rows) and len(rows) == 29, (len(rows), {len(r) for r in rows})
    print(f"// Adventure {n} map extracted from GAME/scripts/level.as (tools/gen_level_map.py).")
    print(f"inline constexpr std::array<std::array<int,39>,29> kAdventure{n}Map{{{{")
    for r in rows:
        print("    std::array<int,39>{" + ",".join(map(str, r)) + "},")
    print("}};")
