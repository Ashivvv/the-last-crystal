#!/usr/bin/env python3
"""Membuat peta Level 4 dan 5. Menimpa level_4/5 .tres dan .tscn."""
import pathlib
ROOT = pathlib.Path(__file__).resolve().parents[2]

def grid(W, H): return [['.']*W for _ in range(H)]
def fill(g, a, n, r0, r1, ch):
    for r in range(r0, r1+1):
        for c in range(a, a+n): g[r][c] = ch
def put(g, ch, c, r): g[r][c] = ch

# ---------- Level 4: Hutan Kristal Terkutuk ----------
a = grid(186, 17); fill(a, 0, 186, 14, 16, '#')
pit  = lambda c, n: fill(a, c, n, 14, 16, '.')
plat = lambda c, r, n: fill(a, c, n, r, r, '=')
cr   = lambda c, r, n: fill(a, c, n, r, r, 'X')
def on(ch, *cols, r=13):
    for c in cols: put(a, ch, c, r)
on('P', 2); on('c', 5, 6, 7, r=12); on('s', 10); pit(14, 3); on('c', 15, r=11)
pit(22, 12); cr(24, 14, 2); cr(29, 14, 2); on('c', 25, 30, r=12); on('F', 39)
fill(a, 44, 12, 13, 13, '^'); plat(42, 12, 2); plat(47, 11, 2); plat(52, 12, 2); plat(48, 9, 2)
on('K', 49, r=8); on('c', 47, 53, r=9); on('m', 60); on('F', 66)
pit(68, 11); on('M', 73); on('c', 71, 75, r=11); on('G', 82); on('^', 86, 87); on('g', 92)
plat(95, 12, 2); plat(98, 10, 2); fill(a, 100, 10, 9, 13, '#'); fill(a, 100, 7, 12, 13, 'H')
on('C', 106); on('c', 103, 104); on('m', 105, r=8); on('F', 114)
pit(118, 20); on('N', 123); on('V', 133, r=12); on('w', 128, r=8); on('c', 123, 133, r=9); on('F', 141)
pit(145, 16); cr(147, 13, 2); cr(152, 12, 1); cr(156, 11, 2); plat(159, 9, 2); on('K', 160, r=8); on('F', 165)
fill(a, 169, 8, 13, 13, '^'); plat(171, 12, 1); plat(174, 11, 1); on('K', 174, r=9); on('T', 178); on('E', 182)

# ---------- Level 5: Benteng Kristal Langit ----------
b = grid(178, 30)
def isle(c, n, r): fill(b, c, n, r, r+1, '#')
def at(ch, c, r): put(b, ch, c, r)
def wind(c, r0, r1): fill(b, c, 2, r0, r1, 'U')
isle(0, 12, 24); at('P', 2, 23)
for c in (5, 6, 7): at('c', c, 22)
isle(15, 6, 23); at('c', 18, 21); isle(24, 5, 21); at('c', 26, 19)
fill(b, 32, 2, 20, 20, 'X'); isle(37, 8, 20); at('F', 38, 19); at('m', 43, 19)
wind(47, 9, 22); at('c', 46, 15); at('c', 49, 12)
isle(50, 8, 13); at('F', 52, 12); at('b', 61, 9)
at('N', 63, 13); at('c', 63, 10)
isle(69, 6, 13); at('g', 72, 12)
at('Y', 77, 11); at('c', 77, 6)
isle(80, 6, 9); at('F', 81, 8)
fill(b, 83, 2, 7, 7, '='); fill(b, 87, 3, 5, 5, '='); at('C', 88, 4); at('K', 89, 4)
fill(b, 89, 2, 9, 9, 'X'); fill(b, 94, 2, 8, 8, 'X')
isle(99, 8, 8); at('F', 100, 7); at('w', 109, 6); at('K', 105, 7)
fill(b, 110, 2, 10, 10, 'X'); fill(b, 114, 2, 12, 12, 'X')
isle(118, 7, 13); at('F', 119, 12); at('c', 122, 12)
wind(127, 5, 16); at('c', 126, 9)
isle(130, 4, 9); at('^', 132, 8)
at('M', 139, 9); at('v', 139, 5); at('c', 139, 7)
isle(145, 5, 9); at('F', 146, 8)
fill(b, 153, 1, 8, 8, 'X'); fill(b, 157, 1, 7, 7, 'X'); at('K', 157, 5)
isle(161, 17, 7); at('g', 166, 6); at('G', 169, 6); at('L', 172, 6); at('E', 175, 6)

for n, theme, title, g in ((4, "cursed", "Level 4 - Hutan Kristal Terkutuk", a), (5, "sky", "Level 5 - Benteng Kristal Langit", b)):
    rows = ", ".join('"%s"' % ''.join(r) for r in g)
    (ROOT / f"resources/levels/level_{n}.tres").write_text(f'''[gd_resource type="Resource" format=3]

[ext_resource type="Script" path="res://scripts/levels/level_data.gd" id="1"]

[resource]
script = ExtResource("1")
title = "{title}"
theme = "{theme}"
rows = PackedStringArray({rows})
''')
    scene = (ROOT / "scenes/levels/level_1.tscn").read_text()
    (ROOT / f"scenes/levels/level_{n}.tscn").write_text(scene.replace("level_1.tres", f"level_{n}.tres").replace('name="Level1"', f'name="Level{n}"'))
    # Checkpoint harus jauh dari musuh darat.
    for r, line in enumerate(g):
        for c, ch in enumerate(line):
            if ch == 'F':
                near = [x for x in range(max(0, c-4), c+5) if x < len(line) and line[x] in 'smg']
                assert not near, (n, c, near)
