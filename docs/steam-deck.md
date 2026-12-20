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

## Playing in Gaming Mode (recommended — full controller, and it pulls)

Desktop Mode controller support is fiddly. Add the game to Steam so it launches
like any other title in Gaming Mode. Point the shortcut at **the script** (not the
Godot binary) so each launch does the full pull → verify → run:

1. Desktop Mode → Steam → **Add a Non-Steam Game** → **Browse**. The file picker
   hides `.sh` files by default — set the filter to **All Files**, then select
   `~/open-rpg/tools/playtest.sh`.
2. Right-click it in your library → **Properties** → **Shortcut**:
   - **Target:** `"/home/deck/open-rpg/tools/playtest.sh"` (your real path; use
     `/home/deck/...`, not `~`, which Steam doesn't expand)
   - **Start In:** `"/home/deck/open-rpg"`
   - No Launch Options needed.
   - (Optional) rename it to "Open RPG" and give it an icon.
3. Back in Gaming Mode, launch it. It pulls the latest, verifies it parses, then
   opens the game full-screen with the controller.

Because the shortcut runs the script, there's **no separate pull step** — every
Gaming Mode launch is already on the latest push. When launched this way (no
terminal), the script won't prompt: it auto-installs Godot if it's missing, and if
the Deck is offline it just runs the version already on disk instead of failing.
The one case where nothing opens is a broken push (parse errors) — launch once
from Konsole to see the error.

## When you actually ship (later — Phase 4, not now)

A distributable build is a single binary: in Godot, **Project → Export**, add a
**Linux** preset, tick **Embed PCK**, and export — one self-contained executable
(~60–90 MB: the engine runtime plus your game). You don't need this to playtest.
