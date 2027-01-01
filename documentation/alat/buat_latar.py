#!/usr/bin/env python3
"""Latar Level 4 (turunan latar hutan) dan Level 5 (baru, orisinal). Butuh PIL."""
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance
import pathlib, random
A = pathlib.Path(__file__).resolve().parents[2] / "assets/sprites"
r = random.Random(5)
# Level 4: hutan diwarnai ungu + rumpun kristal bercahaya dari aset asli.
src = Image.open(A/"bg/bg_level_1_hutan.png").convert("RGB")
grey = ImageEnhance.Color(src).enhance(.45)
tinted = Image.merge("RGB", [c.point(lambda v, m=m, k=k: int(min(255, v*m+k))) for c, m, k in zip(grey.split(), (.52, .36, .68), (10, 4, 22))]).convert("RGBA")
crystal = Image.open(A/"props/klaster_kristal_biru.png").convert("RGBA")
w, h = tinted.size
for x, y, s in ((.08,.80,1.3), (.22,.62,.6), (.48,.70,.5), (.67,.58,.7), (.9,.78,1.5)):
    c = crystal.resize((int(crystal.width*s), int(crystal.height*s)))
    c = Image.merge("RGBA", [ch.point(lambda v, m=m: int(min(255, v*m))) for ch, m in zip(c.split(), (1.1, .55, 1.15, .8))])
    halo = c.filter(ImageFilter.GaussianBlur(14))
    pos = (int(x*w-c.width/2), int(y*h-c.height/2))
    tinted.alpha_composite(halo, pos); tinted.alpha_composite(c.filter(ImageFilter.GaussianBlur(1.2)), pos)
tinted.convert("RGB").save(A/"bg/bg_level_4_terkutuk.png")

def island(d, cx, cy, w, col, top):
    d.polygon([(cx-w, cy), (cx-w*.55, cy+w*.55), (cx-w*.1, cy+w), (cx+w*.3, cy+w*.5), (cx+w, cy)], fill=col)
    d.ellipse([cx-w, cy-w*.16, cx+w, cy+w*.16], fill=top)
def castle(d, cx, cy, s, col, glow):
    for dx, hh in ((-s, s*1.3), (-s*.3, s*2.0), (s*.45, s*1.5)):
        d.rectangle([cx+dx, cy-hh, cx+dx+s*.42, cy], fill=col)
        d.polygon([(cx+dx-s*.08, cy-hh), (cx+dx+s*.21, cy-hh-s*.55), (cx+dx+s*.5, cy-hh)], fill=col)
        d.ellipse([cx+dx+s*.14, cy-hh+s*.2, cx+dx+s*.28, cy-hh+s*.45], fill=glow)
W, H = 1344, 756
sky = Image.new("RGB", (W, H)); d = ImageDraw.Draw(sky)
stops = [(0, (52, 78, 160)), (.55, (132, 178, 232)), (1, (250, 220, 190))]
for y in range(H):
    t = y/(H-1); (a, ca), (b, cb) = (stops[0], stops[1]) if t < .55 else (stops[1], stops[2])
    d.line([(0, y), (W, y)], fill=tuple(int(ca[i]+(cb[i]-ca[i])*(t-a)/(b-a)) for i in range(3)))
sky = sky.convert("RGBA")
def clouds(n, ymin, ymax, alpha, blur):
    layer = Image.new("RGBA", (W, H)); c = ImageDraw.Draw(layer)
    for _ in range(n):
        x, y = r.randint(-60, W), r.randint(ymin, ymax)
        for _ in range(7):
            rx, ry = r.randint(30, 90), r.randint(16, 36)
            ox, oy = x+r.randint(-90, 90), y+r.randint(-14, 14)
            c.ellipse([ox-rx, oy-ry, ox+rx, oy+ry], fill=(255, 250, 245, alpha))
    sky.alpha_composite(layer.filter(ImageFilter.GaussianBlur(blur)))
clouds(8, 80, 330, 90, 10)
far = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(far)
for x, y, s in ((190, 400, 90), (640, 300, 60), (1080, 360, 120), (900, 520, 50)):
    island(d, x, y, s, (100, 112, 168, 255), (150, 170, 190, 255))
    castle(d, x, y, s*.42, (116, 122, 176, 255), (170, 240, 255, 255))
sky.alpha_composite(far.filter(ImageFilter.GaussianBlur(1.5)))
clouds(12, 560, 740, 150, 14)
sky.convert("RGB").save(A/"bg/bg_level_5_langit.png")
strip = Image.new("RGBA", (960, 300)); d = ImageDraw.Draw(strip)
for x, y, s in ((90, 150, 46), (360, 90, 30), (600, 190, 58), (840, 120, 36)):
    island(d, x, y, s, (84, 88, 140, 190), (150, 160, 190, 190)); castle(d, x, y, s*.4, (96, 100, 150, 190), (190, 245, 255, 220))
strip.filter(ImageFilter.GaussianBlur(1)).save(A/"decor/mid_sky.png")
