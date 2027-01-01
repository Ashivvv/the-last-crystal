#!/usr/bin/env python3
"""Uji jalur level (tanpa Godot): python3 documentation/uji_level.py [nomor]
Disimulasikan: tanah, platform, duri, jurang, platform retak, platform bergerak
(hanya di dua posisi ujung). TIDAK disimulasikan: musuh, api, stalaktit, waktu tunggu."""
import re, sys, pathlib
ROOT = pathlib.Path(__file__).resolve().parent.parent
DT, SPEED, JUMP, GRAV, MAXFALL = 1/60, 220.0, -520.0, 1300.0, 700.0
MOVING = {"M": (64, 0), "N": (96, 0), "V": (0, 48), "Y": (0, 96)}

def run(n):
    text = (ROOT / f"resources/levels/level_{n}.tres").read_text()
    rows = re.findall(r'"([^"]*)"', text.split("PackedStringArray(")[1])
    W, H = len(rows[0]), len(rows)
    assert all(len(r) == W for r in rows)
    solid, one, spikes, targets, movers, wind = set(), {}, set(), {}, [], set()
    saws = set()
    for r, line in enumerate(rows):
        for c, ch in enumerate(line):
            if ch == "#": solid.add((c, r))
            elif ch in "=X": one.setdefault(r*32, set()).add(c)
            elif ch == "^": spikes.add((c, r))
            elif ch == "G": saws.add((c, r))
            elif ch == "U": wind.add((c, r))
            elif ch in "cCKLFE": targets[(ch, c, r)] = (c*32+6, r*32+4, c*32+26, r*32+32)
            elif ch in MOVING:
                dx, dy = MOVING[ch]
                movers.append([(c*32+16+s*dx, r*32+10+s*dy) for s in (-1, 1)])
            elif ch == "P": start = (c*32+16.0, (r+1)*32-20.0)
            if ch == "F": assert rows[r+1][c] == "#", "checkpoint tidak di atas tanah"
    def cells(x0, y0, x1, y1):
        for c in range(int(x0//32), int((x1-0.001)//32)+1):
            for r in range(int(y0//32), int((y1-0.001)//32)+1):
                yield c, r
    def blocked(x, y):
        return [k for k in cells(x-11, y-20, x+11, y+20) if k in solid or k[0] < 0 or k[0] >= W]
    def move(x, y, first, later, switch, jump, third=None):
        vy, touched = (JUMP if jump else 0.0), set()
        for i in range(240):
            d = first if i < switch else later
            if third:  # maju, diam menunggu angin, lalu gerak lagi
                d = first if i < switch else (0 if i < third[0] else third[1])
            vy = min(vy + GRAV*DT, MAXFALL)
            if wind and vy > -300 and any(k in wind for k in cells(x-11, y-20, x+11, y+20)):
                vy = max(vy - 2600*DT, -300)
            if d:
                nx = x + d*SPEED*DT
                hit = blocked(nx, y)
                if hit: nx = min(k[0] for k in hit)*32-11 if d > 0 else max(k[0] for k in hit)*32+43
                x = nx
            ny, landed, on = y + vy*DT, False, None
            hit = blocked(x, ny)
            if hit:
                if vy > 0: ny, landed = min(k[1] for k in hit)*32-20, True
                else: ny = max(k[1] for k in hit)*32+52
                vy = 0.0
            if vy > 0:
                feet, nfeet = y+20, ny+20
                top = (int(nfeet+0.01)//32)*32
                if top in one and feet <= top+0.01 <= nfeet+0.01:
                    if any(c in one[top] for c in range(int((x-11)//32), int((x+10.999)//32)+1)):
                        ny, vy, landed = top-20, 0.0, True
                for m, ends in enumerate(movers):
                    for e, (cx, t) in enumerate(ends):
                        if x-11 < cx+48 and x+11 > cx-48 and feet <= t+0.01 <= ny+20+0.01:
                            ny, vy, landed, on = t-20, 0.0, True, (m, e)
            y = ny
            if y > H*32+64: return "mati", touched, None
            for c, r in cells(x-11, y-20, x+11, y+20):
                if (c, r) in saws and x+11 > c*32+4 and x-11 < c*32+28 and y+20 > r*32+10:
                    return "mati", touched, None
            for c, r in cells(x-11, y-20, x+11, y+20):
                if (c, r) in spikes and x+11 > c*32+3 and x-11 < c*32+29 and y+20 > r*32+20:
                    return "mati", touched, None
            for c, r in cells(x-11, y-20, x+11, y+20):
                for ch in "cCKLFE":
                    b = targets.get((ch, c, r))
                    if b and x-11 < b[2] and x+11 > b[0] and y-20 < b[3] and y+20 > b[1]:
                        touched.add((ch, c, r))
            if landed and (jump or i >= 7): return (x, y), touched, on
        return None, touched, None
    key = lambda p: (round(p[0]/10), round(p[1]))
    first_key = key(start)
    seen, queue, edges, reached, deadly, goal = {first_key}, [(start, None)], {}, set(), set(), set()
    while queue:
        (x, y), on = queue.pop()
        k = key((x, y))
        out = edges.setdefault(k, set())
        nexts = []
        # Pola tiga tahap hanya berguna di dekat angin.
        near_wind = any(abs(x - (c*32+16)) < 130 and y/32 >= r-3 and y/32 <= r+3 for c, r in wind)
        if near_wind:
            for first in (-1, 1):
                for switch in (6, 12, 18, 26):
                    for wait in (50, 80, 110):
                        for last in (-1, 1):
                            for jump in (False, True):
                                end, touched, land = move(x, y, first, 0, switch, jump, (wait, last))
                                reached |= touched
                                if any(t[0] == "E" for t in touched): goal.add(key((x, y)))
                                if end == "mati": deadly.add(key((x, y)))
                                elif end: nexts.append((end, land))
        if on:  # ikut platform ke ujung lain
            m, e = on
            cx0, t0 = movers[m][e]; cx1, t1 = movers[m][1-e]
            nexts.append(((x+cx1-cx0, t1-20), (m, 1-e)))
        for first in (-1, 0, 1):
            for later in (-1, 0, 1):
                for switch in (4, 10, 18, 30, 45):
                    for jump in (False, True):
                        end, touched, land = move(x, y, first, later, switch, jump)
                        reached |= touched
                        if any(t[0] == "E" for t in touched): goal.add(k)
                        if end == "mati": deadly.add(k)
                        elif end: nexts.append((end, land))
        for end, land in nexts:
            nk = key(end); out.add(nk)
            if nk not in seen:
                seen.add(nk); queue.append((end, land))
    def back(sources):
        rev = {}
        for a, bs in edges.items():
            for b in bs: rev.setdefault(b, set()).add(a)
        found, stack = set(sources), list(sources)
        while stack:
            for p in rev.get(stack.pop(), ()):
                if p not in found: found.add(p); stack.append(p)
        return found
    stuck = seen - back(goal) - back(deadly)
    missing = sorted(set(targets) - reached)
    print(f"Level {n}: {len(targets)-len(missing)}/{len(targets)} target terjangkau, {len(stuck)} posisi buntu", f"GAGAL {missing}" if missing else "", flush=True)

for n in ([int(sys.argv[1])] if len(sys.argv) > 1 else (1, 2, 3, 4, 5)):
    run(n)
