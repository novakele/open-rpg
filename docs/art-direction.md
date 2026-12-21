# Art direction — Open RPG

**Decided 2026-12-20.** Style target: **hi-res pixel art**, Hyper Light Drifter /
Dead Cells mood (saturated, moody, strong silhouettes, limited palette, high
contrast). Start flat; **layer normal maps selectively later** where atmosphere
pays off (fountain glow, torchlit camps, night, edge bosses) — the same sprites
get a `*_n.png` normal map and a `Light2D` then, no redraw.

Everything ships as **sprites/tiles in Godot** — this choice is about the *art
pipeline*, not engine work. The world is data-driven greybox, so each asset is a
drop-in swap (Polygon2D → Sprite2D / textured TileMap). Project default texture
filter is **Nearest** (`project.godot`) so pixels stay crisp.

## Scale & pixel density (locked to our world)

World is 1:1 with the SOL map: **1 WC3 tile = 128 game px**, player ≈ 108 px wide
(≈1 tile). Author art at **½ density and display 2×**:

- **Base art tile = 64×64 px**, drawn on screen at **128 game px** (2× / `scale 2`).
  → one art pixel = 2 screen px at zoom 1.0 — clearly "pixel art," not blocky.
- Characters/objects authored at the same density (player ≈ 54 px art → 108 on
  screen; a tree ≈ 96×160 px art → ~192 tall, taller than the player).

If 2× reads too fine or too chunky once we see a real tile on the Deck, this is
the one dial to turn — tell the artist before volume work.

## Per-surface spec

| Asset | Art size | Notes |
|---|---|---|
| Grass ground | 64×64, **seamless** | 2–3 variants to break visible tiling; subtle value noise, not busy. |
| Dirt road | 64×64, seamless | plain tile now; blended grass↔dirt *edge* tiles are a later nicety. |
| Plaza cobble | 64×64, seamless | offset-brick stones, dark grout, top-edge highlight. |
| Tree | ~96×160, alpha | object, not tile. **Anchor at the base** (feet at the sprite origin) so Y-sort works; bake a soft contact shadow at the base. 2–3 silhouettes for variety. |

Ground/road/plaza become a tiled texture (TileMap, or textured polygons where
our data draws decals today). Trees become a `Sprite2D` inside `tree.tscn` with
`offset` so the trunk base sits at the node origin; the greybox collision circle
stays as-is.

## Palette (limited; consistent with the mockup)

Keep the whole game to ~16–24 colours. Per family, dark→light:

- **Grass:** `#1d3a1a` `#2c5226` `#3f7a3a` `#58974c` `#6fae5e`
- **Dirt/road:** `#4a3620` `#7c5c3c` `#9a7a50` `#b89a68`
- **Stone/cobble:** `#2f343d` `#5a5e68` `#6b6f79` `#868c96`
- **Tree trunk:** `#412e1c` `#5a3f27` `#815a37`
- **Tree canopy:** `#224c1e` `#3f7a3a` `#58974c` `#78c164`
- **Accents (sparingly):** fountain/magic teal `#46d6c6` · torch warm `#f2a85c` ·
  edge-boss menace `#c77dff` · cool rim light `#8fb8d0`

## Files & pipeline

- PNG, authored in Aseprite (or similar). Path: `assets/textures/<ground|road|
  plaza>/…png`, `assets/sprites/<tree|…>.png`. Tracked via **Git LFS**
  (`.gitattributes`); run `git lfs install` once per machine.
- Normal-map pass (later): ship `<name>_n.png` beside each sprite (Laigter /
  SpriteIlluminator), set it as the CanvasItem normal map, add `Light2D`s.
- **Workflow:** make *one* asset → we wire it into its scene → verify on the Deck
  → lock density/palette → produce the rest. First worked example: a grass tile
  and one tree.

## Generation pipeline — PixelLab (decided 2026-12-20)

Art is generated with **PixelLab** (pixellab.ai) via its MCP server, then
palette-locked and wired in by us. Credits are limited — use the cheap tools.

- **Direction (agreed):** HLD *technique* — flat, bold, high-contrast, limited
  palette, clean silhouettes, minimal outline — on our fantasy content. Palette
  **pushed toward the HLD / Athenian look**: our greens/browns/stone, but more
  saturated and higher contrast. Angled top-down. 32px terrain tiles + object
  sprites at current sizes, all shown at 2× (same pixel density as now).
- **Cheap tools only** (1 credit): `create_topdown_tileset` (standard) for
  terrain, `create_image_pixflux` for object sprites. Avoid pro tilesets (15–25),
  `create_image_pro` (10–25), rooms (20). Lock palette with `reduce_colors` (0.1).
- **Consistency:** every output funnels through one shared palette (`reduce_colors`)
  so nothing drifts between generations.
- **Target palette (HLD-pushed, ~22 colors):** grass `#1a4015 #276b1e #3e9e2f
  #5fc746 #8ae85f` · dirt/path `#3f2a12 #6b451d #9c6e32 #c89a54` · cream stone
  `#3a4038 #5f6b5c #8c9784 #bcc4a8 #e2e4c8` · water `#1f8a8a #35c4c4 #73e0d6` ·
  warm `#e08a3a #f2b85c #fff0a0` · danger `#c33f5a #e0556a` · dark `#11210f`.
  (Starting point — tune once we see the first validation tiles.)
- **Budget discipline:** always `get_balance` before a batch; validate style on a
  tiny batch (grass + tree + path) before generating the rest; `search_help(tool=…)`
  is free — read a tool's exact params before spending a credit on it.
- Key is in `~/.claude.json` (user config), never the repo.

**Generated so far (PixelLab asset ids, for re-gen / chaining):**
- grass↔dirt tileset `f077d080-025c-4ad0-a2c0-5e4a30810b0b` (grass tile `6a85f84a…`,
  dirt `c446b5ea…`) · grass↔cobble tileset `b501c3cc-b235-46fc-8466-898823f3baa1`
  (cobble `369f4cee…`) · tree image `a4e21340-4f3e-44ce-b128-b0c80f009f18`.
- Pure 32px terrain tiles are sliced from the Wang sheets by each tile's
  `bounding_box` in the tileset `/metadata` (the tile whose four `corners` match).
- **Tone-down (apply to every PixelLab asset):** PixelLab output runs bright, so
  each asset is darkened/desaturated post-gen — HSV `V×0.74, S×0.84`. Re-run the
  same on any new asset so the set stays consistent.
- **Current integration = hard-edge drop-in:** pure tiles replace the old
  procedural `grass/dirt/cobble.png`; `tree.png` swapped (base at art y=86). Soft
  blended edges need a proper Godot TileMap (follow-up). The chained grass (for
  pixel-identical transitions) waits for that TileMap pass.
