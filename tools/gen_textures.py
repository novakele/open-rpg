#!/usr/bin/env python3
"""Procedural first-pass pixel-art tiles & sprites for Open RPG.

Hand-authored-in-code pixel art following docs/art-direction.md: hi-res pixel,
HLD/Dead Cells mood, locked palette, 64px seamless tiles shown at 2x. These are
a first art pass meant to be replaced later by hand-drawn assets at the same
spec. Deterministic (fixed seed) so reruns are stable.

Run:  python3 tools/gen_textures.py        (writes into assets/)
"""
import os, random, math
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

def H(s):  # "#rrggbb" -> (r,g,b)
    s = s.lstrip("#"); return (int(s[0:2],16), int(s[2:4],16), int(s[4:6],16))

GRASS  = [H(c) for c in ("#1d3a1a","#2c5226","#356230","#3f7a3a","#4c8a44","#58974c","#6fae5e","#78c164")]
DIRT   = [H(c) for c in ("#3a2914","#4a3620","#5e4628","#6a4e34","#7c5c3c","#8a6844","#9a7a50","#b89a68")]
STONE  = [H(c) for c in ("#272b33","#2f343d","#3a3e46","#474b55","#5a5e68","#6b6f79","#7a7e88","#868c96")]
TRUNK  = [H(c) for c in ("#2e2013","#412e1c","#5a3f27","#6e4c2d","#815a37")]
CANOPY = [H(c) for c in ("#183a16","#224c1e","#2c5a26","#357030","#3f7a3a","#4c8a44","#58974c","#6fae5e","#78c164")]

TILE = 64

def save(img, *parts):
    p = os.path.join(ROOT, "assets", *parts)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    img.save(p)
    print("wrote", os.path.relpath(p, ROOT), img.size)

def wrap_rect(px, x, y, w, h, col):
    for dy in range(h):
        for dx in range(w):
            px[(x+dx) % TILE, (y+dy) % TILE] = col

def grass():
    rnd = random.Random(11)
    img = Image.new("RGB", (TILE, TILE), GRASS[3]); px = img.load()
    for _ in range(90):                       # value mottling
        wrap_rect(px, rnd.randrange(TILE), rnd.randrange(TILE), 1, 1, rnd.choice([GRASS[2],GRASS[2],GRASS[4]]))
    for _ in range(55):                       # blades (1px wide, 2-4 tall)
        x,y = rnd.randrange(TILE), rnd.randrange(TILE)
        shade = rnd.choice([GRASS[1],GRASS[2],GRASS[5]])
        wrap_rect(px, x, y, 1, rnd.randint(2,4), shade)
        if rnd.random() < 0.5: px[x % TILE, y % TILE] = GRASS[6]   # lit tip
    for _ in range(18):                       # dark flecks
        wrap_rect(px, rnd.randrange(TILE), rnd.randrange(TILE), 1, 1, GRASS[0])
    save(img, "textures", "ground", "grass.png")

def dirt():
    rnd = random.Random(23)
    img = Image.new("RGB", (TILE, TILE), DIRT[4]); px = img.load()
    for _ in range(70):                       # horizontal packed-dirt streaks
        x,y = rnd.randrange(TILE), rnd.randrange(TILE)
        wrap_rect(px, x, y, rnd.randint(2,6), 1, rnd.choice([DIRT[3],DIRT[3],DIRT[5]]))
    for _ in range(22):                       # pebbles w/ top highlight
        x,y = rnd.randrange(TILE), rnd.randrange(TILE)
        wrap_rect(px, x, y, 2, 2, DIRT[2]); wrap_rect(px, x, y, 2, 1, DIRT[6])
    for _ in range(40): px[rnd.randrange(TILE), rnd.randrange(TILE)] = rnd.choice([DIRT[1],DIRT[7]])
    save(img, "textures", "ground", "dirt.png")

def cobble():
    # Paved cobbles: a tidy 4x4 grid of small square stones (12px, 4px grout),
    # each beveled — lit top/left edge, shadowed bottom/right — with per-stone
    # value variation. Grid aligns to 64 so it tiles seamlessly.
    T = TILE
    img = Image.new("RGB", (T, T), H("#2b3038")); px = img.load()   # grout
    rnd = random.Random(5)
    st = [H(c) for c in ("#474b55","#5a5e68","#6b6f79","#7a7e88","#868c96","#9aa0ab")]
    cell, pad = 16, 2
    s = cell - 2 * pad                                   # 12px stone
    clamp = lambda i: max(0, min(len(st) - 1, i))
    for gy in range(0, T, cell):
        for gx in range(0, T, cell):
            base = rnd.randint(0, 2)                     # this stone's value
            for dy in range(s):
                for dx in range(s):
                    cx, cy = min(dx, s-1-dx), min(dy, s-1-dy)
                    if cx + cy < 2:                      # clip corners -> rounded
                        continue
                    lf = ((s-1-dx) + (s-1-dy)) / (2*(s-1))
                    idx = base + int(lf * 3)
                    if dx == 0 or dy == 0:   idx = base + 5     # top/left highlight
                    elif dx == s-1 or dy == s-1: idx = base - 1 # bottom/right shadow
                    px[gx + pad + dx, gy + pad + dy] = st[clamp(idx)]
    save(img, "textures", "ground", "cobble.png")

def tree():
    W, Hh = 64, 96
    img = Image.new("RGBA", (W, Hh), (0,0,0,0)); px = img.load()
    cx = W/2
    # contact shadow
    for y in range(Hh):
        for x in range(W):
            if ((x-cx)/22)**2 + ((y-90)/5)**2 <= 1.0: px[x,y] = (0,0,0,70)
    # trunk (tapered, left dark / right light)
    for y in range(58, 90):
        half = 4 - (y-58)//12
        for x in range(int(cx-half), int(cx+half)+1):
            t = (x-(cx-half))/max(1,(2*half))
            px[x,y] = TRUNK[1] if t<0.33 else (TRUNK[2] if t<0.66 else TRUNK[4])
    # canopy mask from overlapping blobs
    blobs = [(cx,34,24),(cx-16,46,16),(cx+16,46,16),(cx,18,17),(cx-11,24,14),(cx+11,24,14)]
    def inside(x,y): return any(((x-bx)/r)**2+((y-by)/r)**2 <= 1.0 for bx,by,r in blobs)
    rnd = random.Random(7)
    for y in range(Hh):
        for x in range(W):
            if not inside(x,y): continue
            # light factor: up-left bright -> down-right dark, quantized into bands
            lf = (1-(x/W))*0.5 + (1-(y/72))*0.5 + rnd.uniform(-0.06,0.06)
            idx = 2 + int(lf*6)                       # into CANOPY[2..8]
            px[x,y] = CANOPY[max(2, min(8, idx))]
    # dark outline where canopy meets transparency
    edge = []
    for y in range(Hh):
        for x in range(W):
            if inside(x,y):
                if not all(inside(x+a,y+b) for a,b in ((1,0),(-1,0),(0,1),(0,-1)) if 0<=x+a<W and 0<=y+b<Hh):
                    edge.append((x,y))
    for x,y in edge: px[x,y] = CANOPY[0]
    save(img, "sprites", "tree.png")

# --- Ground props (lit, shadow-casting, base-anchored) — these give the flat
# plane depth. Anchored at ground line y = height-4 (where the shadow sits). ---

def _ellipse(px, W, Hh, cx, cy, rx, ry, col):
    for y in range(Hh):
        for x in range(W):
            if ((x-cx)/rx)**2 + ((y-cy)/ry)**2 <= 1.0:
                px[x, y] = col

def _rounded(px, W, Hh, blobs, pal, rim, seed=0, noise=0.07):
    # Fill the union of circles, shaded top-left-bright into pal (dark->light),
    # with a dark rim where it meets transparency — reads as a lit volume.
    rnd = random.Random(seed)
    def inside(x, y): return any((x-bx)**2 + (y-by)**2 <= r*r for bx, by, r in blobs)
    for y in range(Hh):
        for x in range(W):
            if not inside(x, y):
                continue
            if not all((0 <= x+dx < W and 0 <= y+dy < Hh and inside(x+dx, y+dy))
                       for dx, dy in ((1,0),(-1,0),(0,1),(0,-1))):
                px[x, y] = rim
                continue
            lf = ((W-1-x)/W + (Hh-1-y)/Hh)/2 + rnd.uniform(-noise, noise)
            px[x, y] = pal[max(0, min(len(pal)-1, int(lf*(len(pal)-1))))]

def rock():
    W, Hh = 26, 22
    img = Image.new("RGBA", (W, Hh), (0,0,0,0)); px = img.load()
    _ellipse(px, W, Hh, 13, 18, 11, 3.2, (0,0,0,90))
    pal = [H(c) for c in ("#3a3e46","#474b55","#5a5e68","#6b6f79","#7a7e88","#868c96","#9aa0ab")]
    _rounded(px, W, Hh, [(13,11,9),(9,13,6),(18,12,6),(13,7,6)], pal, H("#1c1f25"), seed=3)
    save(img, "sprites", "props", "rock.png")

def bush():
    W, Hh = 42, 32
    img = Image.new("RGBA", (W, Hh), (0,0,0,0)); px = img.load()
    _ellipse(px, W, Hh, 21, 28, 18, 3.4, (0,0,0,85))
    pal = [H(c) for c in ("#224c1e","#2c5a26","#357030","#3f7a3a","#4c8a44","#58974c")]
    _rounded(px, W, Hh, [(21,17,13),(10,21,9),(32,21,9),(15,13,9),(29,13,9),(21,11,9)], pal, H("#163a16"), seed=8)
    save(img, "sprites", "props", "bush.png")

def grass_tuft():
    W, Hh = 18, 14
    img = Image.new("RGBA", (W, Hh), (0,0,0,0)); px = img.load()
    _ellipse(px, W, Hh, 9, 10, 7, 2, (0,0,0,70))
    rnd = random.Random(2)
    greens = [H(c) for c in ("#2c5226","#356230","#3f7a3a","#4c8a44","#58974c","#6fae5e")]
    for i in range(8):
        bx = 2 + i*2 + rnd.randint(-1,1); top = 2 + rnd.randint(0,3)
        col = rnd.choice(greens[:4])
        for y in range(top, 11):
            if 0 <= bx < W: px[bx, y] = col
        if 0 <= bx < W: px[bx, top] = greens[rnd.randint(4,5)]   # lit tip
    save(img, "sprites", "props", "grass_tuft.png")

def flowers():
    W, Hh = 18, 15
    img = Image.new("RGBA", (W, Hh), (0,0,0,0)); px = img.load()
    _ellipse(px, W, Hh, 9, 11, 7, 2, (0,0,0,70))
    rnd = random.Random(9)
    greens = [H(c) for c in ("#2c5226","#356230","#3f7a3a","#4c8a44")]
    for i in range(7):
        bx = 2 + i*2 + rnd.randint(-1,1); top = 4 + rnd.randint(0,2)
        for y in range(top, 12):
            if 0 <= bx < W: px[bx, y] = rnd.choice(greens)
    for hx, hy, c in [(5,4,H("#e86a6a")),(9,3,H("#f2d05c")),(13,5,H("#f4f4f4")),(11,6,H("#e86a6a"))]:
        for dx, dy in ((1,0),(-1,0),(0,1),(0,-1),(0,0)):
            x, y = hx+dx, hy+dy
            if 0 <= x < W and 0 <= y < Hh: px[x, y] = c
        px[hx, hy] = H("#fff6c8")                         # bright center
    save(img, "sprites", "props", "flowers.png")

if __name__ == "__main__":
    # All of these ground tiles, the tree, AND the scatter props are now sourced
    # from PixelLab (see docs/art-direction.md). Running this would clobber them,
    # so __main__ is intentionally a no-op; the functions are kept for reference /
    # fallback only.
    pass
