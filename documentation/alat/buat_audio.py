#!/usr/bin/env python3
"""Membuat semua musik, ambience, dan efek suara ORISINAL (sintesis, tanpa sampel).
Butuh numpy dan ffmpeg. Jalankan: python3 documentation/alat/buat_audio.py"""
import numpy as np, subprocess, wave, pathlib, tempfile, os
SR = 32000
ROOT = pathlib.Path(__file__).resolve().parents[2] / "assets/audio"
rng = np.random.default_rng(7)
hz = lambda n: 440.0 * 2 ** ((n - 69) / 12)

def env(n, attack, release, decay=0.0):
    e = np.ones(n)
    a, r = min(int(attack*SR), n), min(int(release*SR), n)
    if decay: e *= np.exp(-np.arange(n)/SR*decay)
    if a: e[:a] *= np.linspace(0, 1, a)
    if r: e[-r:] *= np.linspace(1, 0, r)
    return e

def tone(note, dur, kind):
    t = np.arange(int(dur*SR))/SR; f = hz(note); p = 2*np.pi*f*t
    if kind == "pluck":
        return (np.sin(p) + .5*np.sin(2*p)*np.exp(-t*6) + .25*np.sin(3*p)*np.exp(-t*9)) * env(len(t), .004, .05, 4)
    if kind == "bell":
        return (np.sin(p) + .45*np.sin(2.76*p)*np.exp(-t*3) + .2*np.sin(5.4*p)*np.exp(-t*7)) * env(len(t), .003, .1, 1.8)
    if kind == "flute":
        v = p + .12*np.sin(2*np.pi*5*t)
        return (np.sin(v) + .18*np.sin(2*v) + .03*rng.standard_normal(len(t))) * env(len(t), .07, .12)
    if kind == "pad":
        x = sum(np.sin(2*np.pi*f*d*t) + .3*np.sin(4*np.pi*f*d*t) for d in (.996, 1.0, 1.004))
        return x/3 * env(len(t), dur*.3, dur*.35)
    if kind == "brass":
        x = sum(np.sin(k*(p + .08*np.sin(2*np.pi*5.5*t)))/k for k in range(1, 7))
        return x*.7 * env(len(t), .09, .2)
    if kind == "bass":
        return (np.sin(p) + .3*np.sin(2*p)) * env(len(t), .01, .08, 1.2)

def drum(kind):
    t = np.arange(int(.9*SR))/SR
    if kind == "timpani":
        return np.sin(2*np.pi*(70*t + 25*(1-np.exp(-t*18))/18))*np.exp(-t*4.5) + .15*rng.standard_normal(len(t))*np.exp(-t*30)
    if kind == "kick":
        return np.sin(2*np.pi*(55*t + 60*(1-np.exp(-t*30))/30))*np.exp(-t*12)
    return np.diff(rng.standard_normal(len(t)+1))*np.exp(-t*45)*.5  # shaker

def add(buf, x, at, gain):
    i = int(at*SR) % len(buf)
    idx = (np.arange(len(x)) + i) % len(buf)  # ekor nada berputar ke awal: loop mulus
    np.add.at(buf, idx, x*gain)

def echo(buf, delay, fb, times=3):
    out = buf.copy()
    for k in range(1, times+1): out += np.roll(buf, int(delay*SR*k)) * fb**k
    return out

def song(bpm, chords, melody, lead, arp=None, pad=.10, bass=.16, drums=None, lead_gain=.20, rev=.28):
    beat = 60/bpm; total = len(chords)*4*beat
    buf = np.zeros(int(total*SR))
    for bar, ch in enumerate(chords):
        t0 = bar*4*beat
        for n in ch: add(buf, tone(n, 4*beat+.6, "pad"), t0, pad)
        for b in (0, 2): add(buf, tone(ch[0]-12, 2*beat, "bass"), t0+b*beat, bass)
        if arp:
            seq = [ch[0]+12, ch[1]+12, ch[2]+12, ch[1]+12]*2
            for i, n in enumerate(seq): add(buf, tone(n, beat*1.5, arp), t0+i*beat/2, .075)
        for kind, pos, g in (drums or []): add(buf, drum(kind), t0+pos*beat, g)
    at = 0.0
    for note, length in melody:
        if note: add(buf, tone(note, length*beat*1.05, lead), at*beat, lead_gain)
        at += length
    return echo(buf, beat*.75, rev)

def save(name, x, peak=.8):
    if (ROOT/f"{name}.ogg").exists(): return   # jangan timpa audio yang sudah ada
    x = x/np.max(np.abs(x))*peak
    ROOT.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as f: tmp = f.name
    with wave.open(tmp, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x*32767).astype("<i2").tobytes())
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", tmp, "-c:a", "libvorbis", "-q:a", "3", str(ROOT/f"{name}.ogg")], check=True)
    os.remove(tmp)

# ---------- Musik ----------
Dm,Bb,F,C,Gm,A = [50,53,57],[46,50,53],[53,57,60],[48,52,55],[43,46,50],[45,49,52]
G,D,Em,Am,E = [43,47,50],[50,54,57],[52,55,59],[45,48,52],[40,44,47]
# Tema utama "The Last Crystal": motif D-A-G-F.
theme = [(74,2),(81,2),(79,1.5),(77,.5),(76,2), (77,1),(79,1),(81,2),(76,4),
         (74,2),(81,2),(82,1.5),(81,.5),(79,2), (77,1),(76,1),(73,2),(74,4)]
save("music_menu", song(76, [Dm,Bb,F,C,Dm,Gm,A,Dm], theme, "flute", arp="pluck", pad=.11))
forest = [(79,1),(83,.5),(81,.5),(79,1),(74,1), (76,1.5),(78,.5),(79,2), (78,1),(81,1),(78,1),(74,1), (76,3),(0,1),
          (83,1),(81,.5),(79,.5),(81,1),(76,1), (79,1.5),(76,.5),(72,2), (74,1),(78,1),(81,1),(78,1), (79,3),(0,1)]
save("music_forest", song(104, [G,C,D,Em,Em,C,D,G]*2, forest+[(n+0, l) for n,l in forest], "flute", arp="pluck",
     pad=.07, drums=[("kick",0,.25),("kick",2,.18)]+[("shaker",i+.5,.10) for i in range(4)]))
cave = [(0,2),(81,2), (84,1),(83,1),(0,2), (0,1),(77,1),(76,2), (80,3),(0,1),
        (0,2),(88,2), (86,1),(84,1),(0,2), (0,2),(82,2), (81,4)]
save("music_cave", song(66, [Am,Am,F,E,Am,Dm,Bb,Am], cave, "bell", pad=.12, bass=.12, lead_gain=.17, rev=.5))
temple = theme[:]
save("music_temple", song(92, [Dm,Bb,F,C,Dm,Gm,A,Dm], [(n-12 if n else 0, l) for n,l in temple], "brass", arp="pluck",
     pad=.14, bass=.2, lead_gain=.19, drums=[("timpani",0,.45),("timpani",2.5,.22),("timpani",3,.3)], rev=.33))

# ---------- Ambience (16 detik, loop) ----------
def noise(seconds, smooth):
    n = int(seconds*SR); spec = np.fft.rfft(rng.standard_normal(n))
    f = np.fft.rfftfreq(n, 1/SR); spec *= 1/(1+(f/smooth)**2); spec[f < 30] = 0
    x = np.fft.irfft(spec, n); return x/np.max(np.abs(x))
def wind(smooth, gain):
    t = np.arange(16*SR)/SR
    return noise(16, smooth)*(.6+.4*np.sin(2*np.pi*t/8))*gain
a = wind(500, .18)
for _ in range(14):  # kicau burung
    at, base = rng.uniform(0, 16), rng.uniform(2200, 3600)
    for k in range(rng.integers(2, 5)):
        t = np.arange(int(.09*SR))/SR
        add(a, np.sin(2*np.pi*(base*t + rng.uniform(-3000, 6000)*t*t))*env(len(t), .01, .04), at+k*.12, .09)
save("amb_forest", a, .5)
a = wind(160, .3)
for _ in range(16):  # tetesan air
    t = np.arange(int(.18*SR))/SR; f = rng.uniform(700, 1500)
    drop = np.sin(2*np.pi*(f*t + 2500*t*t))*np.exp(-t*28)
    at = rng.uniform(0, 16); g = rng.uniform(.1, .35)
    for k in range(4): add(a, drop, at+k*.23, g*.45**k)
save("amb_cave", a, .55)
a = wind(280, .22)
for _ in range(7): add(a, tone(int(rng.choice([86,89,93,98])), 2.5, "bell"), rng.uniform(0, 16), .05)
t = np.arange(16*SR)/SR
a += .05*np.sin(2*np.pi*73.4375*t)*(.6+.4*np.sin(2*np.pi*t/4))
save("amb_temple", a, .5)

# ---------- Efek suara ----------
def sweep(f0, f1, dur, decay=8, harm=.2):
    t = np.arange(int(dur*SR))/SR
    ph = 2*np.pi*(f0*t + (f1-f0)*t*t/(2*dur))
    return (np.sin(ph)+harm*np.sin(2*ph))*env(len(t), .005, dur*.3, decay)
def hiss(dur, smooth, decay):
    x = noise(dur, smooth); return x*env(len(x), .003, dur*.3, decay)
def seq(notes, step, dur, kind):
    out = np.zeros(int((step*len(notes)+dur)*SR))
    for i, n in enumerate(notes):
        x = tone(n, dur, kind); j = int(i*step*SR); out[j:j+len(x)] += x
    return out
def mix(a, b):
    n = max(len(a), len(b)); return np.pad(a, (0, n-len(a))) + np.pad(b, (0, n-len(b)))
save("step_1", hiss(.09, 700, 40), .35)
save("step_2", hiss(.09, 1000, 45), .3)
save("jump", sweep(260, 560, .16, 6), .5)
save("land", mix(hiss(.14, 350, 25), sweep(110, 60, .12, 20)), .6)
save("coin", seq([88, 95], .06, .22, "bell"), .55)
save("crystal", seq([81, 85, 88, 93], .07, .7, "bell"), .65)
save("checkpoint", seq([72, 76, 79, 84], .11, .5, "pluck"), .65)
save("portal", mix(sweep(180, 900, .9, 1.5, .4), seq([74, 81, 86], .18, .8, "bell")), .7)
save("click", sweep(900, 600, .05, 40), .4)
save("pause", seq([76, 69], .07, .18, "pluck"), .5)
save("unpause", seq([69, 76], .07, .18, "pluck"), .5)
save("win", seq([74, 78, 81, 86, 85, 86], .16, .9, "brass"), .7)
save("gameover", seq([69, 65, 62, 57, 50], .28, 1.0, "flute"), .7)
save("hurt", sweep(420, 110, .28, 5, .5), .6)
save("stomp", mix(sweep(220, 70, .14, 15), hiss(.1, 600, 30)), .65)
save("crumble", hiss(.55, 420, 5), .6)
# dengung portal (loop mulus: jumlah gelombang bulat dalam 2 detik)
t = np.arange(2*SR)/SR
save("portal_hum", (np.sin(2*np.pi*220*t)+.6*np.sin(2*np.pi*331*t)+.3*np.sin(2*np.pi*440.5*t))*(.7+.3*np.sin(2*np.pi*1.5*t)), .35)

# ---------- Level 4 dan 5 ----------
rng = np.random.default_rng(45)
cursed = [(76,2),(75,1),(71,1), (72,3),(0,1), (76,1),(79,1),(78,2), (75,3),(0,1),
          (83,2),(82,1),(79,1), (78,1.5),(76,.5),(72,2), (71,1),(75,1),(78,2), (76,4)]
save("music_cursed", song(80, [Em,[48,52,55],Am,[47,51,54],Em,Am,[47,51,54],Em], cursed, "bell", arp="pluck",
     pad=.13, bass=.17, drums=[("timpani",0,.22),("shaker",2,.08),("shaker",3.5,.06)], lead_gain=.16, rev=.42))
summit = [(74,1),(78,1),(81,2), (83,1.5),(81,.5),(78,2), (79,1),(83,1),(86,2), (85,3),(0,1),
          (86,1),(85,1),(81,2), (83,1),(81,1),(79,2), (78,1),(79,1),(81,1),(85,1), (86,4)]
save("music_sky", song(116, [D,[47,50,54],G,A,D,G,A,D], summit, "brass", arp="pluck", pad=.12, bass=.2,
     drums=[("timpani",0,.4),("kick",2,.2),("timpani",3.5,.2)]+[("shaker",i+.5,.09) for i in range(4)], lead_gain=.18))
a = wind(900, .28)
for _ in range(5): add(a, tone(int(rng.choice([93,98,100])), 2.0, "bell"), rng.uniform(0, 16), .03)
save("amb_sky", a, .5)
