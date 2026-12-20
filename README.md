# Open RPG (SOL successor) — Phase 1 vertical slice

A single-player, open-world 2D action RPG in Godot 4 for the Steam Deck,
reviving the "go anywhere, be anyone" feel of the Warcraft III map
*SOL's Open RPG*. It carries the spirit, not the content.

The Phase 1 slice is **complete**: the whole opening loop plays end to end with
placeholder shapes. Spawn at the hub → fight bandit camps → earn gold + XP →
level up → jobs pay out in the field → heal at the hub → found a permanent base
at level 5 → progress saves across sessions. No death stakes.

## Run it (about 5 minutes)

1. Download **Godot 4.3 or newer** (free, ~100 MB) from https://godotengine.org/download
   — get the regular "Godot Engine" build, not the .NET one.
2. Open Godot. On the Project Manager, click **Import**, pick the `project.godot`
   file in this folder, and choose **Import & Edit**.
3. Press **F5** (or the ▶ Play button, top-right). A window opens.

On the Steam Deck, don't open the editor — run `tools/playtest.sh`, which pulls
the latest, imports, and launches the game. See `docs/steam-deck.md`.

## Controls (keyboard / gamepad)

- **Move** — WASD / arrows / left stick / D-pad
- **Attack** — Space / J / gamepad X
- **Take the job** at the board — E / F / gamepad Y
- **Equip** a dropped item you're standing on — G / gamepad A (your old item of
  that slot drops where you stand)
- **Found a base** (level 5+) — B / gamepad B

## What's in the loop

- **Combat** — basic melee against bandit camps: a tougher leader plus a few
  grunts. Enemies wander, then chase and attack when close. No stamina/dodge yet
  (dodge is a later unlockable, by design).
- **Progression** — kills give gold (a pickup you walk over) and XP. Leveling
  grants a skill point to rank one of your hero's 5 skills, and raises your
  attributes the Warcraft III way (STR→HP, AGI→armor + attack speed, primary→
  damage), scaled down to the greybox numbers.
- **Heroes & skills** — ~31 SOL classes as a placeholder catalog; Battlemage
  (default) and Asassin are fully playable with real skill effects.
- **Jobs** — the hub's job board offers a progression bounty ("reach level 3");
  it pays out automatically in the field the moment you hit the level.
- **Equipment** — a tiny loadout, no inventory: one weapon + one trinket.
  Enemies drop gear; swapping drops your old item where you stood.
- **Safe zone** — a sanctuary at the hub regenerates HP; enemies are held at its
  edge and you can't attack inside it.
- **Base** — at level 5+, found a permanent base anywhere; it heals like the hub
  and becomes your respawn point.
- **Save / load** — gold, level, XP, loadout, hero, and your base persist to
  `user://save.json` (autosave every 15s, on level-up, on founding, on quit).
  Death never costs saved progress.

## What's in here

- `scenes/world.tscn` — the level (this is the scene that runs)
- `scenes/` — player, enemy + leader, safe zone, base, job board, item pickup, HUD
- `scripts/` — `game_state.gd` (autoload), `player.gd`, `enemy.gd`, `spawner.gd`,
  `heroes.gd`, `items.gd`, `level_up.gd`, and more, commented
- `tools/playtest.sh` — the Steam Deck pull-import-launch loop
- `tools/test_leveling.gd` — headless self-check for the leveling math
- `docs/` — Steam Deck setup and process notes
- `CLAUDE.md` — the project brief and current state (the real source of truth)

## Verify a change without opening the editor

```
godot --headless --path . --import   # builds the class cache, surfaces errors
godot --headless --path . --quit      # loads the main scene; exit 0 = clean
godot --headless --path . --script res://tools/test_leveling.gd   # leveling check
```

## What's next

Phase 1 is done — the next move is a **playtest** to judge whether the opening
loop is fun for sixty seconds. Only after that, Phase 2 (production): more enemy
variety, more job types, and a combat-feel pass — then the first art pass.
Don't jump to art before the playtest confirms the loop is fun.
