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
    img = Image.new("RGB", (TILE, TILE), STONE[1]); px = img.load()   # grout bg
    sw, sh = 32, 16
    for row in range(TILE // sh):
        off = (sw // 2) if row % 2 else 0
        body = STONE[5] if row % 2 else STONE[4]
        for col in range(-1, TILE // sw + 1):
            x = col * sw + off + 1; y = row * sh + 1; w = sw - 2; h = sh - 2
            for dy in range(h):
                for dx in range(w):
                    # trim corners for a rounded stone
                    if (dx in (0,) and dy in (0,h-1)) or (dx in (w-1,) and dy in (0,h-1)):
                        continue
                    c = body
                    if dy < 2: c = STONE[7]          # top highlight
                    elif dy >= h-2: c = STONE[0]      # bottom shadow
                    px[(x+dx) % TILE, (y+dy) % TILE] = c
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

if __name__ == "__main__":
    grass(); dirt(); cobble(); tree()
