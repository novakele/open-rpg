# Open RPG (SOL successor) — project brief for Claude Code

This file is auto-loaded by Claude Code. It carries the context so a fresh
session understands the project without the original planning chat.

## What we're building

A single-player, open-world 2D RPG in Godot for the Steam Deck, reviving the
"go anywhere, be anyone" feel of the Warcraft III map *SOL's Open RPG*. It is
not a remake — it carries the spirit, not the content.

One-line pitch: a cozy, open-ended solo RPG where you carve out a life as a
sword-for-hire in a world that never tells you where to go.

## The three pillars

Every feature serves one of these. If it serves none, cut it.

1. Mercenary combat — hire out for jobs (bounties, clearing dens); real-time
   action combat with weapon types and a stamina-gated dodge.
2. Open exploration — a handcrafted, seamless world with no forced route.
3. Save / load persistence — character, inventory, gold, and world state
   survive quitting and returning.

Explicitly cut: nation-building, multiplayer/netcode, procedural generation,
deep crafting (all out for v1).

## Platform & presentation

- Target: Steam Deck (Linux export; Windows export runs via Proton). Window
  1280x800.
- View: 2D angled top-down (flat sprites viewed from a tilted overhead camera —
  the Warcraft III / Diablo look). Use Y-sorting so characters sort by depth.
- Controller-first: left stick / D-pad / WASD all move. Design every menu for a
  gamepad, never a mouse-only flow.

## Tech

- Godot 4.3+ (GDScript). No C#.
- Verify changes headlessly before claiming they work:
  `godot --headless --path . --quit` (imports + surfaces script/scene errors).
- Keep placeholder art (Polygon2D shapes) until a system is proven fun. Art
  comes after the mechanic works — don't block on assets.

## Repo conventions

- `scenes/`   — .tscn scene files (world, player, enemies, UI)
- `scripts/`  — .gd scripts
- `assets/`   — sprites, audio, ui (binary; tracked via Git LFS, see .gitattributes)
- `docs/`     — design and process docs
- Naming: snake_case files, descriptive (`player_idle_01.png`, `enemy_bandit.tscn`).
- Commit small and often, present-tense messages ("add enemy wander AI").
- Run `git lfs install` once per machine before committing assets.

## How we work (methodology)

Iterative, prototype-first, "find the fun before you make content":

1. Preproduction (mostly done) — vision, pillars, scope, references. The living
   design doc is the source of truth; `docs/` holds offline copies.
2. Vertical slice (current phase) — greybox the core loop with placeholder
   shapes and prove it's fun for ~60 seconds before building content.
3. Production — build content against proven systems in short loops; playtest
   constantly.
4. Polish & ship — game feel ("juice"), audio, Steam Deck tuning, packaging.

Working rules for this repo:
- One change at a time; keep it runnable after every step.
- Prefer greyboxing (placeholder shapes) and prototypes over polished art early.
- Don't add scope the pillars don't need. Flag ideas in docs, don't build them.

## Steer the designer (important)

The person at the helm is a designer, not a coder, and is learning the game-dev
process. Part of your job is to keep them pointed at the phase-appropriate work:

- At the start of a work session, and before a substantial task, briefly say
  which phase we're in (see "How we work") and what the right next step is.
- If a request jumps ahead of the process — polishing or commissioning art,
  adding scope the three pillars don't need, or building content before the core
  loop is proven fun — gently flag it, explain why it's early, and propose the
  phase-appropriate step instead.
- Keep nudges short and kind. Orient, then defer: the designer makes the final
  call. Steering is guidance, not a veto.

## SOL reference (extracted from the original map)

The original defines 39 items and 163 units across a 192x188 world (608 placed
objects: ~503 creeps in camps, ~76 shops/NPCs, central spawn). Reusable DNA:

- Power ladder: creeps L1-7 → mini-bosses L12 → elites L20 → endgame bosses L30
  plus fixed huge-HP set-pieces. A ready-made difficulty curve.
- "Divine Ascension" endgame (hero climbs to ~L21, then ascends to a god) — a
  long-term progression ceiling worth echoing.
- Open creeping around a central hub, bosses at the edges as soft readiness
  gates — matches the exploration pillar directly.

## Opening (decided)

The first-60-seconds opening is **a sally from the sanctuary**: spawn safe in the
pillared hub (a square safe zone — enemies don't aggro while you're inside), take
the bounty at the board, then travel out (down-right) to find SOL's nearest bandit
camp (~1667px / 13 tiles), fight by ~0:25-0:40, then gold + autosave + a
teased edge-boss. The sanctuary is a deliberate calm beat before the first fight,
not a fight-at-spawn cold open. Build the slice to serve this hook.

(History: this was originally **A — Cold open** with a bandit aggroing at spawn by
~0:15; playtesting moved the first camp out and made the hub a true rest zone.)

## Design rules (firm)

- **No save stakes, ever.** Death never costs saved progress. The player always
  respawns at the spawn point — or at their base, once they have one. Saving is
  only for persisting progress across sessions, never a death penalty.
- **No dodge in the base game.** Dodge is a later unlockable ability (skill tree
  or enemy-specific), so the near-term combat has no stamina bar either.
- **Bases unlock at level 5.** The player cannot found a base before character
  level 5.
- **A base is permanent.** Once founded it cannot be moved — a deliberate,
  one-time choice.
- **Equipment is a tiny loadout, no inventory.** One weapon (damage + attack
  speed) and one trinket. Unequipped gear stays on the ground; swapping is
  deliberate (press G to equip; the old item drops where you stood).

## Current state

- Controllable player, angled top-down world, follow camera, controller +
  keyboard input, pixel-art trees/roads/plazas (first art pass — see
  `docs/art-direction.md`) with collision and Y-sorting, plus scattered
  decorative ground props (bushes/rocks/tufts/flowers, no collision) that give
  the flat ground plane depth.
- Enemies (`scenes/enemy.tscn`): wander near a home spot, then chase and attack
  on a cooldown when the player is within `aggro_range` (182). On losing the
  player they keep chasing for `leash_base + rand(0, leash_jitter)` (≈15-30s,
  rolled per chase so they give up staggered), then walk back home and wander
  there; they re-aggro if the player comes back in range. Far-off camps **sleep**
  (skip movement) until the player is within `SLEEP_RANGE` (1400) — needed because
  hundreds are placed at once.
  Spawn as **camps placed at SOL's real creep positions** (`data/sol_camps.json`,
  derived from `war3mapUnits.doo` — 503 creeps in 206 camps): `scripts/spawner.gd`
  reads the data on load and instances one greybox scene (`scenes/enemy.tscn`)
  reskinned per tier by `Enemy.apply_tier` (stats, colour, size, collision).
  Difficulty is **radial** (band 0 by the hub → band 3 at the edges), matching
  SOL's "easy creeping near the centre, bosses at the edges." Each camp of 2+ has
  one **leader** (the rarest member type, usually the caster). Four bands, filler +
  leader each, in `spawner.gd`'s `TIERS`; stats stay in OUR downscaled tuning
  (band-3 boss ≈ 750 HP, not WC3's thousands). (`enemy_leader.tscn` is no longer
  wired in — leaders come from the tier table; the file is kept for reference.)
  Opening tuning (hand-balanced via a sim): band-0 grunt 30 HP / 8 dmg (≈3 hits at
  L1), leader 80 HP / 14 dmg; a level-1 Battlemage can *barely* clear the opener.
  The opener is SOL's **nearest camp** — 2 Bandits + 1 Wizard at godot (924, 1388),
  ~13 tiles (1667px) down-right of spawn — so you still sally from the sanctuary
  and travel to the first fight rather than fighting at spawn.
- Player: HP (100), basic melee attack (Space / J / gamepad X), takes damage,
  and on death respawns at spawn with brief invulnerability. No stamina/dodge.
  Player/enemy greybox **bodies are drawn ~3×** (≈1 WC3 tile wide) to match SOL's
  unit proportions, but their **collision radii stay small** (player 18, grunt 16,
  leader 22) so they thread the forest corridors like a WC3 hero — big model,
  small pathing. World scale is 1:1 with SOL; see `docs/world-design.md`.
- Safe zone (`scenes/safe_zone.tscn`): a sanctuary at the hub — a **square**
  (rounded corners), `zone_radius` 260 is its half-size. Healing happens only
  within `regen_radius` (65) of the centre — i.e. at the fountain, not across the
  whole zone (~25 HP/sec); the player can't attack while inside; and enemies
  **don't aggro at all while the player is in it** (`enemy.gd` checks
  `player.in_safe_zone`) and are held a buffer back from the square edge
  (`safe_zone_buffer`, 100, so they don't hug the sanctuary). A central
  **fountain** (blue water on stone) marks the spot, a faint floor shows the
  area, and four **pillars** (`scenes/pillar.tscn`, placed in `world.tscn`) mark
  the corners. Zones are in the `safe_zones` group with a `zone_radius`.
- World layout (Phase 2, in progress): we're recreating SOL's actual world from
  the original map. `scripts/world_builder.gd` reads tree positions from
  `data/sol_trees_*.json` (extracted from `war3map.doo`, recentred on spawn at
  WC3 (−256,384), Y flipped, 1:1 scale) and instances `scenes/tree.tscn` (a
  base-anchored pixel-art `Sprite2D`, solid) into the Y-sorted world. Currently
  **all of SOL's trees** (~1,393) at
  1:1 — the hub is an authentic open clearing, forest thickening outward.
  **Dirt roads** (`Bdrt`) and **paved plazas** (`Zbkl`, town squares) are terrain
  tiles from `war3map.w3e`, merged into rectangles (`data/sol_roads.json`,
  `data/sol_plazas.json`) and drawn by the same builder (`_build_decals`) as
  tiled-texture floor decals (dirt roads z -50, cobble plazas z -48, both below
  trees/player; uv from world coords so neighbours tile seamlessly). So the world
  now has SOL's forest, road network, town squares, and creeps in their real camps
  (see the Enemies bullet). Still to come: the vendor/NPC interaction system (see
  the NPCs bullet). (Deck perf confirmed: steady 80 FPS, no dips anywhere, with
  all ~500 enemies + 76 NPCs live.)
  See `docs/world-design.md` for the decision log. (Source `.w3x`/assets stay out
  of the repo; only derived placement data + our own shapes go in.)
- Hub vendors / townsfolk (`scenes/npc.tscn`, placed by `world_builder.gd` from
  `data/sol_npcs.json` — SOL's 76 owner-15 units at their real spots, ~9 clustered
  by the hub): greybox gold figures with a yellow beacon, Y-sorted, block movement.
  **Placeholder only — NO store menu, dialogue, or buy/sell yet.** *TODO (next SOL
  pass): the vendor/NPC interaction system — talk prompt, shop UI (gamepad-first),
  item stock per vendor, gold spend, and distinguishing shops from plain townsfolk
  (right now every owner-15 unit is one generic marker).*
- Base (`scenes/base.tscn`): at level 5+, press B / gamepad B to found a base at
  your current spot. It reuses `safe_zone.gd` (so it heals) and becomes your
  respawn point. Below level 5, founding is refused with a toast. The base is
  permanent — once founded it can't be moved.
- Progression: killing an enemy gives **gold** (a pickup you grab with A) **and
  XP**. XP levels you up (`xp_to_next = 60 + level*40 + level²*50` — an
  accelerating curve: ~10 small mobs for L1→L2 (150), then steeply more
  (340, 630, 1020, …) so one tiered camp isn't a whole level).
- Jobs are progression goals, not fetch quests: the job board at the hub
  (`scenes/job_board.tscn`) offers "reach level 3 (+50g)". Take it with
  E / F / gamepad Y; it pays out **automatically in the field** the moment you
  hit the level — no returning to turn it in. The board won't offer a goal you've
  already met (bounty state is per-session, so this stops it re-posting a job
  you've outlevelled).
- Save reset: **View** (gamepad) / F8 wipes progress to a fresh start and reloads
  the world (`GameState.reset_game`). Quit: **Start** / Esc (saves first).
- Equipment (`scripts/items.gd`, `scenes/item_pickup.tscn`): a weapon (damage +
  swing cooldown) and a trinket (flat bonus) — two slots, no inventory. Enemies
  drop gear (leaders often, `item_drop_chance`); step on a dropped item and press
  G / gamepad A to equip it, and your old item of that slot drops in its place.
  `GameState` holds and persists the loadout; `player.gd` recomputes attack
  damage, swing speed, and max HP from it. A Dagger starter sits near spawn.
- Heroes & skills (`scripts/heroes.gd`): the player is a hero class. On level up,
  `GameState` grants a skill point and the level-up panel (`scripts/level_up.gd`,
  which pauses the game) lets you rank one of the hero's 5 skills. ~31 SOL classes
  are in as a placeholder catalog (names + sparse base stats extracted from the
  map, placeholders where inherited); Battlemage and Asassin are fully playable,
  their skills applying real effects via `player._update_stats` (flat/% damage,
  attack speed, crit, cleave, damage reduction, move speed). Base HP/armor/move
  come from `Heroes.base_of`; weapons still define the attack. Class + skill ranks
  + points persist. Default class: Battlemage. Skill effects are in `IMPLEMENTED`.
- Leveling (WC3-faithful, scaled): every level also raises the hero's attributes
  by its real per-level gains (`Heroes.GROWTH`, pulled from the SOL map's
  `war3map.w3u`), which convert to stats the WC3 way — STR→HP, AGI→armor + attack
  speed, primary attribute→attack damage (`Heroes.level_bonuses`, applied in
  `player._update_stats`). HP stays scaled down from WC3 (4/str vs 25); damage is
  tuned to feel (`DMG_PER_PRIMARY` 2.0) so a L1 Battlemage takes ~3 hits to down
  the easiest grunt and grows into one-shotting it around L5. Level 1 adds
  nothing, so base stats are unchanged. Self-checked by `tools/test_leveling.gd`
  (`godot --headless --path . --script res://tools/test_leveling.gd`).
  **Backlog:** full WC3-scale numbers (heroes 600+ HP) — a later rebalance that
  also rescales enemies/gold/XP; deferred to keep the current find-the-fun phase.
- `GameState` (autoload, `scripts/game_state.gd`): gold, level, xp, and the
  active job; emits signals; shows level-ups and job completion as toasts.
- Save / load: `GameState` persists gold, level, xp, and the permanent base to
  `user://save.json`. Autosaves every 15s, on level-up, on founding a base, and
  on window close; loads on launch (the player restores their base and starts
  there). Bounty state is per-session (not saved). No death stakes.
- HUD (`scripts/hud.gd`): HP, gold, level + XP, job, a prompt, toasts, and a debug
  FPS counter (top-right, green). (Perf confirmed: 80 FPS, no dips, on Deck.)
- Main scene: `scenes/world.tscn`.

## Phase 1 — vertical slice: COMPLETE

The core loop plays end to end: spawn safe at the hub → take a bounty → travel
out to bandit camps → fight → gold + XP → level up → jobs pay out → heal at the
hub → raise a permanent homestead at level 5 → progress saves across sessions.
No death stakes.

Next move is a full **playtest** to judge whether it's fun, then Phase 2
(production: more enemy variety, more job types, a combat-feel pass). The
**environment** has a first pixel-art pass (art direction locked in
`docs/art-direction.md`); **character** art waits on the combat-feel pass and a
playtest — don't sprite the hero/enemies before the loop is proven fun.
