# World design — notes & decision log

Living design doc for Open RPG's world (the "open exploration" pillar). We talk
it through here; every decision gets logged so a later session (or a tired
future us) can see not just *what* we chose but *why*. This is design notes, not
a spec — it changes as we learn.

## How to use this doc

- **Decision log** is append-only and dated. Each entry: the decision, a one-line
  why, and (if relevant) what it rules out.
- **Open questions** is the working agenda — what we're still deciding.
- **Established (from the brief)** are the constraints we're designing inside;
  they come from `CLAUDE.md`, not from this session's choices.

## Established (from the brief — our guardrails)

- **One seamless, handcrafted world. No forced route, no procgen.** Go anywhere.
- **2D angled top-down** (Warcraft III / Diablo look), Y-sorted for depth.
- **Power ladder by geography:** calm near the central hub, more dangerous the
  farther out you go. Soft readiness gates, not walls.
- **SOL reference DNA** (from the original map, as inspiration not content):
  central spawn hub; creeps L1–7 → mini-bosses L12 → elites L20 → endgame bosses
  L30; a "Divine Ascension" long-term ceiling; ~76 shops/NPCs dotted around.
- **Pillars:** mercenary combat · open exploration · save/load. Everything in the
  world should serve one of these.
- **Current world (greybox):** a flat green plain, a central pillared sanctuary
  (fountain heal spot, square safe zone), a job board, scattered bandit camps
  (grunts + a leader) that respawn, dropped gear, a starter weapon. That's it.

## Open questions (today's agenda)

1. **Identity / tone** — what does this world *feel* like? (frontier? haunted?
   grab-bag fantasy like SOL? something of our own?)
2. **Shape / structure** — how is the space organized around the hub? Regions?
   How many, and what distinguishes them?
3. **What's out there to find** — landmarks, NPCs/shops, mini-bosses, secrets:
   what makes going somewhere worth it?
4. **Who lives here** — factions/inhabitants beyond bandits.

## Decision log

### 2026-12-20

- **World identity: recreate SOL's actual world** (layout, not assets). We rebuild
  it in greybox from the original map's geometry. *Why:* the designer wants SOL's
  real place, and we have the map data to do it faithfully. Rules out an
  invented/original setting for now.
- **Build order: paths & trees first.** *Why:* in WC3 the forest's trees (with
  collision) are the negative-space that *forms* the paths — placing them
  recreates most of the navigable layout at once. Roads (terrain tiles) layer on
  after.
- **Source data confirmed extractable:** `war3map.doo` (2,435 doodads, ~1,500
  trees) parses clean; `war3map.w3e` (terrain/road tiles) extracted. Map is
  ~23.6k×23.6k WC3 units. Original `.w3x`/assets stay out of the repo (fan/Blizz
  content); only derived placement data + our own greybox shapes go in. Credit
  SOL as the inspiration.

### 2026-12-20 (cont.) — spawn-region prototype built

- **Scale approach: prototype first, lock later.** Built the spawn region at 1:1
  so we judge scale in-engine before committing the full map.
- **Spawn = WC3 (−256, 384)** (from the map's start location). Transform to Godot:
  `gx = wc3x + 256`, `gy = 384 − wc3y` (recenter on spawn, flip Y). First SOL
  bandit sits ~1,651 units out (matches earlier measurement).
- **Tree classification:** a doodad is a tree if its 4-char id has 2nd char `T`
  and 3rd char in `t l w c s` (the WC3 tree families: Ttw/Ttc/Tlt/Ttr/…). 1,393
  of 2,435 doodads are trees; the rest (fences `ZPfw`, shrubs `ZPsh`, rocks
  `LOsm`, ferns…) are decorative — scatter them later, no collision.
- **Built:** `scenes/tree.tscn` (greybox tree, solid), `scripts/world_builder.gd`
  (loads `data/sol_trees_spawn.json`, instances trees into the Y-sorted world),
  and the data file (`data/sol_trees.json`) holds **all 1,393 map trees** at 1:1
  (hub clearing is sparse by design — only 26 within 2000px — thickening to
  419 within 6000px). Removed the old placeholder trees/rock and the fake path
  stripe; widened the ground to ±13000 to cover the whole map.
- **Still open:** confirm scale after walking it; then expand trees to the whole
  map region-by-region. Dirt **roads** come next from `war3map.w3e`.

### 2026-12-20 (cont.) — scale locked at 1:1; player was the problem, not the clearing

- Checked our spawn clearing against SOL: distances are **1:1 faithful** (clearing
  radius 692 units ≈ 5.4 tiles; tree spacing 64–128 = ½–1 tile) and move speed
  (320) ≈ a WC3 hero, so crossing the clearing takes the same ~2.2s as in SOL.
- The clearing *read* as too big only because the **player was ~3.5× too small**:
  36px wide vs a WC3 hero ≈ 1 tile (128). Fixed by scaling the **visuals** of the
  player, enemies and hub props **~3×** while keeping **collision radii small**
  (player 18, grunt 16, leader 22) — a WC3 hero has a big model but a small
  pathing radius, which is how it threads 64-unit tree gaps while dense clumps act
  as walls (those walls *are* SOL's corridors). So **world scale stays 1:1** — we
  did not move or rescale SOL's tree layout.
- Fountain visual scaled only 2× (not 3): its heal ring (`regen_radius` 65, set
  small on purpose) caps how big its solid centre can be, or the player can't
  reach the ring. Collision/heal radius left untouched.
- Camera zoom set to **1.2** to suit the bigger player. **Playtest-confirmed:**
  proportions feel right — scale is now LOCKED (1:1 world, ~3× visuals, zoom 1.2).

### 2026-12-20 (cont.) — dirt roads in

- WC3 has no road layer — roads are a painted ground texture. SOL's tileset is
  **Z**; its 6 ground textures are Zdrt, Zdrg, Zbkl, Zgrs, Agrd, **Bdrt**. By
  rendering the `war3map.w3e` tile grid to ASCII, **Bdrt** is clearly the road
  (thin winding lines, including a road past spawn); `Zbkl` is paved plazas
  (town squares), `Zdrt` is blended base ground. Chose Bdrt = roads for now.
- Extract: 1,881 Bdrt tiles (128u each), merged into **559 rectangles**
  (`data/sol_roads.json`), drawn by `world_builder.gd` as flat decals (z -50,
  below trees/player, above ground). Same spawn-recenter + Y-flip transform as
  the trees. **Open:** `Zbkl` plazas (town squares) not yet drawn — add later if
  the hub/town needs them.

### 2026-12-20 (cont.) — paved plazas in

- `Zbkl` (idx 2) is SOL's paved/brick texture — town squares (the big block
  bottom-left, a patch near spawn), not linear like roads. Extracted 1,300 tiles
  merged to **269 rectangles** (`data/sol_plazas.json`), drawn by the builder as
  flat grey decals (z -48, just above roads). Refactored `_build_roads` into a
  shared `_build_decals(path, color, z, label)` used by both roads and plazas.

### 2026-12-20 (cont.) — enemies relocated to SOL's real creep camps + tiers

- Parsed `war3mapUnits.doo`: 608 units; neutral-hostile owner 12 holds **503
  creeps**. Clustered (members within 500u) into **206 camps**. Excluded
  shops/NPCs for now. Data → `data/sol_camps.json` (our tier/role per member in
  godot coords; never raw WC3 ids).
- Base-game creeps don't carry custom levels in `w3u`, so tiering is **radial by
  distance from spawn** — which is exactly SOL's design ("open creeping around a
  central hub, bosses at the edges"). Bands: 0 <2600px (5 camps), 1 <6000 (36),
  2 <10000 (59), 3 edge (106). Each camp of 2+ gets one **leader** = its rarest
  member type (usually the caster).
- Variety without new scenes: `scripts/spawner.gd` (rewritten from random radial
  spawning) reads the data and reskins one scene (`enemy.tscn`) per tier via
  `Enemy.apply_tier` (hp/dmg/xp/gold/speed/colour/size/collision). 4 bands ×
  {filler, leader} = 8 stat blocks in `TIERS`.
- **Stats stay in our downscaled tuning**, NOT raw WC3 numbers: band-0 reproduces
  the tuned slice (grunt 30/8, leader 80/14); the band-3 boss is ~750 HP (a
  deliberate choice — full WC3-scale is the documented later rebalance).
- Opener = SOL's nearest camp (2 Bandits + 1 Wizard) at godot (924, 1388),
  ~13 tiles down-right — preserves the "sally out, first fight ~0:25-0:40,
  barely clear it at L1" slice. Camps sit in clearings, fixing bandits-in-trees.
- Perf: 503 bodies, so `enemy.gd` sleeps camps beyond `SLEEP_RANGE` (1400px).
  **Confirmed on Deck (2026-12-20): steady 80 FPS, no dips anywhere** (with the
  76 NPCs live too). Risk closed.

### 2026-12-20 (cont.) — hub vendors/NPCs placed (markers only)

- Placed SOL's **76 owner-15 units** (shops/townsfolk) from `war3mapUnits.doo` as
  greybox markers (`scenes/npc.tscn`, gold figure + yellow beacon, blocks movement)
  via `world_builder._build_npcs()` from `data/sol_npcs.json`. ~9 sit by the hub so
  the town reads as populated (nearest 345px); the rest are scattered shops.
- **Deliberate shortcut:** markers only — no store menu, dialogue, or buy/sell, and
  no shop-vs-townsfolk distinction yet (one generic marker per unit). The
  vendor/NPC **interaction system** is the next SOL pass (tracked in CLAUDE.md and
  a `shortcut:` note in `world_builder.gd`).
- Also added a debug **FPS counter** to the HUD (top-right). Used it to confirm
  the ~500-enemy perf is fine (80 FPS, no dips on Deck).

### 2026-12-20 (cont.) — environment first art pass (pixel art)

- **Art direction decided** (`docs/art-direction.md`): hi-res pixel, HLD / Dead
  Cells mood, limited palette, flat now + selective normal maps later. Chosen
  from a 3-style mockup (hi-res pixel vs normal-mapped vs pre-rendered 3D).
  Density locked: **64px tiles shown at 2×** (= 128 game px), integer scale.
- **First textures drawn in code** (`tools/gen_textures.py`, Pillow — procedural,
  stand-in for hand-drawn later): seamless grass / dirt / cobble 64px tiles +
  a base-anchored tree sprite, all in the locked palette.
- **Wired in:** the ground `Polygon2D` and the road/plaza decals now tile their
  texture (uv = world-coord × 0.5 + `texture_repeat`, so neighbours tile
  seamlessly); `tree.tscn`'s four greybox polygons → one `Sprite2D`. Project
  default texture filter set to **Nearest** so pixels stay crisp.
- Why now: the world layout + scale are locked, so environment art is low-risk.
  **Character** art still waits on the combat-feel pass + a playtest.
- Known first-pass limits: ground tiles are a single variant each (can look
  uniform over large areas — 2–3 variants planned); cobble reads brick-ish.

### 2026-12-20 (cont.) — depth pass: better cobble + scattered ground props

- Feedback: trees good, but the world read **flat** (an angled top-down ground
  plane is flat; depth has to come from things *on* it) and the cobble looked
  like a brick wall.
- **Cobble** redrawn as paved stones — a tidy 4×4 grid of small beveled square
  pavers (lit top-left, grout lines) after the first rounded-stone attempt read
  poorly. **Ground props** added: lit, shadow-casting
  bush / rock / grass-tuft / flower sprites (`assets/sprites/props/`,
  `tools/gen_textures.py`), scattered by `world_builder._scatter_props()` —
  ~2100 in a 4500px disc around spawn, off the sanctuary and paved areas,
  decorative (no collision). Their height + shadows give the plane depth.
- shortcut: props only within the core disc (far regions stay bare); widen once
  Deck perf with the extra ~2100 sprites is confirmed (watch the FPS counter).
- Note on quality: these are code-drawn (procedural); the ceiling is the method,
  not the model — a bigger art step-up needs an image generator or a human artist.

### 2026-12-21 — PixelLab art: grass/dirt/cobble tiles + tree

- The procedural ceiling (above) hit: swapped to **PixelLab**-generated pixel art
  (HLD-pushed direction, see `docs/art-direction.md`). First validation batch of 3
  (grass↔dirt tileset, grass↔cobble tileset, tree) viewed and approved — a clear
  step up, cohesive, flat/bold.
- Integrated as a **hard-edge drop-in**: pure 32px terrain tiles sliced from the
  Wang sheets replace `grass/dirt/cobble.png`; `tree.png` swapped (base at y=86).
  No code change — same `uv*0.5` tiling (tiles now 64 world-units, same density).
  `tools/gen_textures.py` no longer regenerates these (props still procedural
  until their PixelLab batch lands).
- shortcut: hard edges between terrains (pure tiles, no blending). Soft blended
  edges + pixel-identical chained grass need a proper Godot **TileMap** — the
  follow-up once the full asset set is in.

### Pending (recommended defaults in [brackets])

- **Scale:** WC3 unit → Godot px. [**1:1**] keeps SOL's authentic proportions and
  tree-corridor widths; world becomes ~23.6k px square (~30 screens — a real
  explorable map). Alt: 0.5× for a tighter world.
- **Origin & orientation:** recenter so SOL's central spawn = (0,0); **flip Y**
  (WC3 Y is up, Godot Y is down) so the map isn't mirrored. [yes]
- **Trees:** solid (block movement — this is what makes the paths) and
  non-destructible for now. [yes] (choppable trees = a later gather mechanic.)
- **Placement method:** export tree positions to a committed data file
  (`res://data/…`) and instance a reusable `tree.tscn` from a builder script on
  load. [data-driven] Keeps `world.tscn` clean and regenerable.
