# Open RPG (SOL successor) — Phase 1 starter

A minimal Godot 4 project: a character you move around an angled top-down world
with keyboard, a gamepad stick, or a D-pad. This proves the core movement +
camera loop that everything else builds on.

## Run it (about 5 minutes)

1. Download **Godot 4.3 or newer** (free, ~100 MB) from https://godotengine.org/download
   — get the regular "Godot Engine" build, not the .NET one.
2. Open Godot. On the Project Manager, click **Import**, pick the `project.godot`
   file in this folder, and choose **Import & Edit**.
3. Press **F5** (or the ▶ Play button, top-right). A window opens.
4. Move with **WASD / arrow keys**. Plug in a controller and the **left stick**
   and **D-pad** work too — the same scheme that'll run on the Steam Deck.

## Things to try

- Walk **behind a tree**: the character draws behind it, then in front as you
  pass. That's "Y-sorting" — the trick that makes an angled top-down world read
  as having depth.
- Click the **Player** node in the scene tree, and in the **Inspector** (right
  side) change **Speed**. Run again to feel the difference. No code needed — that
  is the kind of knob you'll tune as a designer.

## What's in here

- `scenes/world.tscn` — the level (this is the scene that runs)
- `scenes/player.tscn` — the character (shape, collision, follow-camera)
- `scripts/player.gd` — movement and the control setup, commented
- `project.godot` — project settings (window is 1280×800, the Deck's screen)

## What's in now

- Move with WASD / arrows / left stick / D-pad.
- Attack with Space / J / gamepad X — hit the red enemies (about 3 hits each).
- Enemies wander on their own.

## What's next (Phase 1 continues)

1. Stamina-based action combat: a stamina bar, a dodge, enemies that fight back.
2. A gold drop on enemy death, and a one-bounty job board at the hub.
3. Save / load so progress survives quitting.

When this is fun for sixty seconds, the game works.
