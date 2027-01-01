#!/usr/bin/env python3
"""Membuat dekorasi, lapisan parallax, dan tekstur partikel ORISINAL (PIL).
Jalankan: python3 documentation/alat/buat_dekorasi.py"""
from PIL import Image, ImageDraw, ImageFilter
import pathlib, random, math
OUT = pathlib.Path(__file__).resolve().parents[2] / "assets/sprites/decor"
OUT.mkdir(parents=True, exist_ok=True)
S = 3
INK = (22, 18, 34, 255)

class Art:
    def __init__(s, w, h):
        s.w, s.h = w, h
        s.im = Image.new("RGBA", (w*S, h*S)); s.d = ImageDraw.Draw(s.im)
    def poly(s, pts, c, line=True):
        p = [(x*S, y*S) for x, y in pts]
        s.d.polygon(p, fill=c)
        if line: s.d.line(p+[p[0]], fill=INK, width=2*S, joint="curve")
    def oval(s, x0, y0, x1, y1, c, line=True):
        s.d.ellipse([x0*S, y0*S, x1*S, y1*S], fill=c, outline=INK if line else None, width=2*S)
    def stroke(s, pts, c, w):
        s.d.line([(x*S, y*S) for x, y in pts], fill=c, width=w*S, joint="curve")
    def save(s, name, blur=0):
        im = s.im.resize((s.w, s.h), Image.LANCZOS)
        if blur: im = im.filter(ImageFilter.GaussianBlur(blur))
        im.save(OUT/f"{name}.png")

r = random.Random(3)
def leaf_blade(a, x, y, ang, length, c):
    ex, ey = x+math.cos(ang)*length, y+math.sin(ang)*length
    nx, ny = -math.sin(ang)*length*.16, math.cos(ang)*length*.16
    mx, my = (x+ex)/2, (y+ey)/2
    a.poly([(x, y), (mx+nx, my+ny), (ex, ey), (mx-nx, my-ny)], c)

a = Art(56, 44)
for i in range(9): leaf_blade(a, 28, 43, math.pi*(1.08+i*.105), r.uniform(20, 30), (50+i*6, 120+i*7, 62, 255))
a.save("fern")
a = Art(34, 36)
for x, y, rx, col in ((10, 24, 9, (80, 220, 200, 255)), (23, 14, 10, (110, 235, 215, 255))):
    a.poly([(x-3, y), (x+3, y), (x+4, 35), (x-4, 35)], (215, 225, 200, 255))
    a.poly([(x-rx, y+2), (x-rx*.7, y-6), (x, y-10), (x+rx*.7, y-6), (x+rx, y+2)], col)
    a.oval(x-3, y-6, x+1, y-3, (235, 255, 250, 255), False)
a.save("mushroom_glow")
a = Art(90, 30)
for pts, w in (([(2, 29), (20, 14), (38, 24), (52, 10), (70, 22), (88, 29)], 7), ([(30, 29), (46, 18), (62, 29)], 5)):
    a.stroke(pts, INK, w+3); a.stroke(pts, (104, 74, 48, 255), w)
a.save("root")
def column(name, w, h, base, moss=None, runes=None, broken=True):
    a = Art(w, h)
    top = [(10, 22), (w*.45, 8), (w*.6, 20), (w-10, 14)] if broken else [(10, 16), (w-10, 16)]
    a.poly(top+[(w-10, h-10), (10, h-10)], base)
    a.poly([(3, h-12), (w-3, h-12), (w-3, h-1), (3, h-1)], tuple(min(255, v+18) for v in base[:3])+(255,))
    if not broken: a.poly([(2, 2), (w-2, 2), (w-6, 17), (6, 17)], (214, 178, 96, 255))
    for x in (w*.36, w*.64): a.stroke([(x, 26), (x, h-16)], (0, 0, 0, 50), 3)
    for y in range(40, h-20, 30): a.stroke([(11, y), (w-11, y+r.randint(-2, 2))], (0, 0, 0, 80), 1)
    if moss:
        for _ in range(14):
            x, y = r.uniform(8, w-14), r.choice([r.uniform(16, 30), r.uniform(h-30, h-12)]); a.oval(x, y, x+9, y+6, moss, False)
    if runes:
        for y in range(34, h-30, 22):
            cx = w/2
            a.stroke(r.choice([[(cx-5, y), (cx, y+10), (cx+5, y)], [(cx-5, y+10), (cx, y), (cx+5, y+10), (cx-5, y+10)],
                               [(cx, y), (cx, y+11), (cx+6, y+5)]]), runes, 2)
    a.save(name)
column("ruin_column", 46, 96, (128, 136, 120, 255), moss=(92, 150, 74, 255))
column("temple_pillar", 48, 160, (124, 98, 76, 255), runes=(120, 230, 255, 255), broken=False)
a = Art(44, 40)
a.poly([(8, 39), (6, 14), (20, 3), (36, 10), (38, 39)], (112, 122, 108, 255))
a.stroke([(22, 13), (15, 22), (22, 30), (29, 22), (22, 13)], (135, 235, 200, 255), 2)
a.save("rune_stone")
a = Art(58, 24)  # batu bulat pipih: sengaja tidak runcing agar tidak mirip duri
a.oval(2, 8, 30, 26, (66, 62, 104, 255)); a.oval(22, 3, 52, 27, (80, 76, 124, 255)); a.oval(44, 13, 57, 26, (58, 54, 94, 255))
a.save("cave_rock")
a = Art(72, 30)
a.poly([(2, 29), (6, 16), (24, 14), (28, 29)], (128, 102, 78, 255)); a.poly([(26, 29), (34, 6), (48, 10), (46, 29)], (146, 118, 88, 255))
a.poly([(48, 29), (52, 18), (68, 20), (70, 29)], (112, 90, 70, 255)); a.save("temple_rubble")

# ---------- tekstur partikel & cahaya ----------
def radial(name, size, power):
    im = Image.new("RGBA", (size, size))
    for y in range(size):
        for x in range(size):
            d = math.hypot(x+.5-size/2, y+.5-size/2)/(size/2)
            im.putpixel((x, y), (255, 255, 255, int(255*max(0, 1-d)**power)))
    im.save(OUT/f"{name}.png")
radial("glow", 96, 1.8); radial("dot", 12, .8)
a = Art(14, 9); a.poly([(0, 5), (5, 0), (13, 3), (8, 8)], (255, 255, 255, 255), False); a.save("leaf")
a = Art(4, 10); a.oval(0, 2, 4, 10, (255, 255, 255, 255), False); a.poly([(2, 0), (0, 6), (4, 6)], (255, 255, 255, 255), False); a.save("drop")

# ---------- lapisan parallax 960x300, bisa diulang mendatar ----------
W, H = 960, 300
def strip(name, paint, blur=1.2):
    a = Art(W, H); rr = random.Random(name)
    for off in (-W, 0, W):
        rr.seed(name); paint(a, rr, off)
    a.save(name, blur)
def soft(a, pts, c): a.poly(pts, c, False)
def mid_forest(a, r, o):
    for i in range(22):  # rumpun semak rendah
        x = o+i*44+r.randint(-14, 14); s = r.randint(30, 62); a.oval(x-s, H-s, x+s, H+s, (30, 66, 52, 200), False)
    for x in (o+210, o+690):  # lengkungan reruntuhan
        for p in (x, x+78): soft(a, [(p, H), (p, 180), (p+18, 172), (p+18, H)], (60, 82, 74, 210))
        soft(a, [(x, 182), (x+20, 148), (x+48, 138), (x+76, 148), (x+96, 182), (x+74, 182), (x+48, 160), (x+20, 182)], (60, 82, 74, 210))
def near_forest(a, r, o):
    for i in range(26):
        x = o+i*37+r.randint(-10, 10); s = r.randint(18, 44); a.oval(x-s, H-s, x+s, H+s, (14, 36, 30, 225), False)
    for i in range(8):
        x = o+i*120+r.randint(-20, 20); a.stroke([(x, H), (x+18, H-46), (x+44, H-30), (x+70, H)], (38, 30, 26, 225), 8)
def mid_cave(a, r, o):
    for i in range(9):
        x = o+i*107+r.randint(-20, 20); h = r.randint(60, 150); w = r.randint(30, 52)
        soft(a, [(x-w, H), (x-w*.7, H-h*.7), (x-w*.3, H-h), (x+w*.4, H-h*.9), (x+w*.8, H-h*.5), (x+w, H)], (30, 24, 62, 220))
def mid_temple(a, r, o):
    soft(a, [(o, H-60), (o+W, H-60), (o+W, H), (o, H)], (46, 30, 44, 200))
    for i in range(6):
        x = o+i*160+40; h = r.choice([250, 230, 160])
        soft(a, [(x, H), (x, H-h), (x+34, H-h-(0 if h > 200 else 20)), (x+34, H)], (74, 50, 62, 220))
        if h > 200: soft(a, [(x-10, H-h), (x+44, H-h), (x+44, H-h-14), (x-10, H-h-14)], (112, 80, 66, 220))
        for y in range(H-h+24, H-70, 34): a.stroke([(x+11, y), (x+17, y+11), (x+24, y)], (240, 190, 100, 150), 2)
def near_temple(a, r, o):
    for i in range(14):
        x = o+i*69+r.randint(-14, 14); w, h = r.randint(22, 48), r.randint(18, 54)
        soft(a, [(x, H), (x+4, H-h), (x+w, H-h+r.randint(-8, 14)), (x+w+5, H)], (38, 24, 34, 230))
strip("mid_forest", mid_forest); strip("near_forest", near_forest, .8)
strip("mid_cave", mid_cave); strip("mid_temple", mid_temple); strip("near_temple", near_temple, .8)
