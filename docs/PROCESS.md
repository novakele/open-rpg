# How games get made — our process

A plain-language map of the standard game-development process, tuned for a solo
designer. The golden rule: **find the fun before you make content.** Most failed
projects spent months on art and story for a game that was never proven fun.

## The four phases

1. **Preproduction** — decide what the game is before building it.
   Artifacts: a concept/pitch, a game design document (GDD), reference gathering,
   rough scope and milestones. (We have all of these.)

2. **Prototype → vertical slice** — prove the core loop.
   - *Prototype*: a quick, throwaway test of one risky mechanic ("is this combat
     fun?"). It can be ugly; it answers one question.
   - *Greybox / blockout*: build levels and systems with plain placeholder
     shapes so you can test feel before art exists. (Our Phase 1 starter is a
     greybox.)
   - *Vertical slice*: one small chunk polished to near-final quality that
     proves the whole experience. This is the Phase 1 goal.

3. **Production** — now that the loop is proven, build content against it:
   more enemies, areas, items, UI. Work in short loops, playtest constantly.

4. **Polish & ship** — game feel ("juice": screen shake, hit-pause, particles),
   audio, performance tuning (Steam Deck), menus, packaging, release.

## The design artifacts you asked about

- **Mockup** — a static picture of a screen *before* you build it: the HUD, the
  inventory, the combat screen. Answers "what goes where." Tools: pen & paper,
  Figma, Excalidraw, or Godot itself. Cheap to change; make these before coding UI.
- **Storyboard** — a sequence of frames showing how a *moment plays out over
  time*: the first 60 seconds of play, a combat exchange, a cutscene. Answers
  "how does this feel beat to beat." More about pacing than layout.
- **Paper design / spreadsheets** — items, enemy stats, the economy, the level
  curve, all in a sheet you can balance before implementing. (The SOL power
  ladder is a perfect seed for this.)
- **Greybox** — placeholder-shape version of a level or system (see above).
- **Playtest** — watch someone play without helping them; fix what confuses or
  bores them. Short loops beat big rewrites.

## What this means for us, concretely

- We're at the **vertical slice** stage. Next additions (enemy → combat → loot →
  save) each get greyboxed and playtested before any art.
- Before we build combat UI, we'll **mock up** the HUD (health, stamina, gold).
- We'll **storyboard the first 60 seconds** so the slice has a deliberate hook.
- We'll keep an **items/enemies spreadsheet** seeded from the SOL power ladder.
- We run this **iteratively**, not as a one-shot plan: build a slice, play it,
  adjust, repeat. The roadmap is a backlog, not a waterfall.
