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
