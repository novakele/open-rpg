# Playtesting on the Steam Deck

The fast iteration loop. You edit on your computer; the Deck pulls the latest and
runs the project **directly** — no export/build needed. (A single-binary export is
only for shipping; see the note at the bottom.)

```
   [your computer]  edit → commit → git push
          │
          ▼
   [Steam Deck]     ./tools/playtest.sh   # pull + verify + launch
```

## One-time setup on the Deck

Do this once, in **Desktop Mode** (hold power → Switch to Desktop).

1. **Install Godot 4.3.** Easiest: skip to step 3 and run the script — if it
   can't find Godot it offers to download 4.3 into `~/Applications/godot` for you
   (needs `unzip`). To do it by hand instead — SteamOS's system folders are
   read-only, so keep it in your home folder:
   ```
   mkdir -p ~/Applications
   cd ~/Applications
   # download the Linux build of Godot 4.3 (regular, NOT .NET) from
   # https://godotengine.org/download/linux/  — then:
   unzip Godot_v4.3-stable_linux.x86_64.zip
   mv Godot_v4.3-stable_linux.x86_64 godot
   chmod +x godot
   ```
   Match the version the project targets (4.3). Put it on your PATH, or pass
   `GODOT=~/Applications/godot` to the script (step 3).

2. **Clone the repo** (use your own GitHub login — the Deck only ever *pulls*):
   ```
   git clone https://github.com/novakele/open-rpg.git
   cd open-rpg
   ```

3. **Run it:**
   ```
   GODOT=~/Applications/godot ./tools/playtest.sh
   ```
   (Drop the `GODOT=...` part if `godot` is already on your PATH.)

## Every playtest after that

On your computer: make a change, `git commit`, `git push`.
On the Deck, in Konsole:

```
./tools/playtest.sh
```

It pulls, checks the code still parses (and refuses to launch if someone pushed
something broken), then opens the game. The controller works immediately — that's
the whole point of testing here. Close the window to end, edit, push, run again.

## Playing in Gaming Mode (optional, nicer controls)

Running from Konsole works, but for the real handheld feel you can add it to Steam:

1. Desktop Mode → Steam → **Add a Non-Steam Game** → **Browse** → select
   `~/Applications/godot`.
2. Right-click it in your library → **Properties**:
   - **Target:** `~/Applications/godot`
   - **Start In:** the repo folder (e.g. `~/open-rpg`)
   - **Launch Options:** `--path .`
3. Back in Gaming Mode it launches like any game, full controller.

Note: a Steam shortcut runs Godot directly — it does **not** `git pull` first. Pull
in Desktop Mode (run `./tools/playtest.sh` once, or `git pull`) before a Gaming
Mode session so you're on the latest.

## When you actually ship (later — Phase 4, not now)

A distributable build is a single binary: in Godot, **Project → Export**, add a
**Linux** preset, tick **Embed PCK**, and export — one self-contained executable
(~60–90 MB: the engine runtime plus your game). You don't need this to playtest.
