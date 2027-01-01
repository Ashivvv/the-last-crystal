#!/usr/bin/env python3
"""Cek lompatan yang melibatkan platform bergerak DENGAN waktu geraknya.
Mencoba lompat tiap 0,05 dtk selama 60 dtk dan melaporkan waktu tunggu terlama.
Model sederhana: tanpa tambahan kecepatan platform saat melompat.
Jalankan: python3 documentation/uji_waktu.py"""
import re, math, pathlib
ROOT = pathlib.Path(__file__).resolve().parent.parent
KINDS = {"M": (64, 0, 4.0), "N": (96, 0, 3.2), "V": (0, 48, 3.5)}

def pos(p, t):
    c, r, ch = p; dx, dy, period = KINDS[ch]; s = math.sin(t * math.tau / period)
    return c*32+16 + s*dx, r*32+10 + s*dy   # pusat x, permukaan y

def ground_edges(rows, a, b):
    left = max(c for c in range(a+1) if rows[14][c] == "#")
    right = min(c for c in range(b, len(rows[0])) if rows[14][c] == "#")
    return (left+1)*32, right*32

def jump(x, feet, t0, land):
    """Lompat ke kanan; kembalikan True jika mendarat pada target."""
    vy, dt, t = -520.0, 1/60, t0
    for _ in range(120):
        vy = min(vy + 1300*dt, 700); t += dt
        x += 220*dt; new = feet + vy*dt
        x0, x1, top = land(t)
        if vy > 0 and feet <= top + 0.5 <= new + 0.5 and x+11 > x0 and x-11 < x1:
            return True
        feet = new
    return False

def check(label, start, land):
    waits, since = [], 0.0
    for i in range(int(60/0.05)):
        t = i*0.05
        spots = start(t)
        if any(jump(x, y, t, land) for x, y in spots): since = 0.0
        else: since += 0.05
        waits.append(since)
    print(f"  {label:34} tunggu terlama {max(waits):4.1f} dtk  {'OK' if max(waits) <= 8 else 'PERLU DICEK'}")

for n in (1, 2, 3):
    text = (ROOT / f"resources/levels/level_{n}.tres").read_text()
    rows = re.findall(r'"([^"]*)"', text.split("PackedStringArray(")[1])
    movers = sorted((c, r, ch) for r, line in enumerate(rows) for c, ch in enumerate(line) if ch in KINDS)
    print(f"Level {n}: {len(movers)} platform bergerak")
    def on_platform(p):
        def start(t):
            x, y = pos(p, t)
            return [(x + o, y) for o in (59, 30, 0)]
        return start
    def platform_land(p):
        def land(t):
            x, y = pos(p, t); return x-48, x+48, y
        return land
    groups = []
    for p in movers:
        if p[2] == "V": continue   # diuji terpisah di bawah
        edge = ground_edges(rows, p[0], p[0])
        if groups and groups[-1][0] == edge: groups[-1][1].append(p)
        else: groups.append((edge, [p]))
    for (left, right), chain in groups:
        check(f"tanah -> platform {chain[0][0]}", lambda t, l=left: [(l + o, 448.0) for o in (9, -10, -40)], platform_land(chain[0]))
        for a, b in zip(chain, chain[1:]):
            check(f"platform {a[0]} -> platform {b[0]}", on_platform(a), platform_land(b))
        if n == 3 and chain[-1][0] == 91: continue  # menyambung ke platform naik-turun 101
        check(f"platform {chain[-1][0]} -> tanah", on_platform(chain[-1]), lambda t, r=right: (r, r+200, 448.0))

    # Platform naik-turun: (titik awal, tujuan) ditulis sesuai peta.
    for p in movers:
        if p[2] != "V": continue
        c = p[0]
        if n == 3 and c == 101:
            n91 = next(m for m in movers if m[0] == 91)
            check("platform 91 -> platform naik-turun 101", on_platform(n91), platform_land(p))
            check("platform naik-turun 101 -> tanah", on_platform(p), lambda t: (106*32, 108*32, 448.0))
            continue
        if n == 2:   # dari tanah di bawahnya, ke platform (154..156, baris 7)
            origin, x0, x1, top = [(c*32+16-59-d, 448.0) for d in (0, 30)], 154*32, 157*32, 224
        else:        # dari platform (138, baris 11), ke platform retak (148, baris 9)
            origin, x0, x1, top = [(139*32+d, 352.0) for d in (9, -10)], 148*32, 149*32, 288
        check(f"awal -> platform naik-turun {c}", lambda t, o=origin: o, platform_land(p))
        check(f"platform naik-turun {c} -> tujuan", on_platform(p), lambda t, v=(x0, x1, top): v)
