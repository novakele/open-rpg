extends Node2D

## Places the world's trees from extracted SOL map data (data/sol_trees_*.json),
## recentred on spawn and Y-flipped at export time. Data-driven so world.tscn
## stays clean and we can regenerate the layout anytime. Trees are added to the
## parent (the Y-sorted World) so they depth-sort against the player.
const TreeScene := preload("res://scenes/tree.tscn")
const NpcScene := preload("res://scenes/npc.tscn")
const DirtTex := preload("res://assets/textures/ground/dirt.png")
const CobbleTex := preload("res://assets/textures/ground/cobble.png")
# Ground props: lit, shadow-casting sprites that give the flat plane depth.
const PropTex: Array[Texture2D] = [
    preload("res://assets/sprites/props/grass_tuft.png"),
    preload("res://assets/sprites/props/grass_tuft.png"),
    preload("res://assets/sprites/props/grass_tuft.png"),
    preload("res://assets/sprites/props/flowers.png"),
    preload("res://assets/sprites/props/bush.png"),
    preload("res://assets/sprites/props/bush.png"),
    preload("res://assets/sprites/props/rock.png"),
]
@export var data_path: String = "res://data/sol_trees.json"
@export var roads_path: String = "res://data/sol_roads.json"
@export var plazas_path: String = "res://data/sol_plazas.json"
@export var npcs_path: String = "res://data/sol_npcs.json"

func _ready() -> void:
    # Defer: adding siblings to the parent during its own _ready throws
    # "parent is busy setting up children". Build once the World has settled.
    call_deferred("_build")

func _build() -> void:
    var f := FileAccess.open(data_path, FileAccess.READ)
    if f == null:
        push_warning("world_builder: can't open %s" % data_path)
        return
    var txt := f.get_as_text()
    f.close()
    var data: Variant = JSON.parse_string(txt)
    if typeof(data) != TYPE_DICTIONARY:
        push_warning("world_builder: %s is not valid JSON" % data_path)
        return
    var trees: Array = data.get("trees", [])
    var parent := get_parent()
    var placed := 0
    for t in trees:
        if typeof(t) != TYPE_ARRAY or t.size() < 2:
            continue
        var node := TreeScene.instantiate()
        parent.add_child(node)
        node.global_position = Vector2(float(t[0]), float(t[1]))
        if t.size() > 2:
            var s: float = clampf(float(t[2]), 0.6, 1.6)
            node.scale = Vector2(s, s)
        placed += 1
    print("world_builder: placed %d trees" % placed)
    # SOL ground-texture areas from war3map.w3e, merged to rectangles: dirt roads
    # (Bdrt) and paved plazas (Zbkl). Flat floor decals below the trees/player.
    _build_decals(roads_path, Color(0.48, 0.39, 0.26), -50, "road", DirtTex)
    _build_decals(plazas_path, Color(0.55, 0.55, 0.58), -48, "plaza", CobbleTex)
    _build_npcs()
    _scatter_props()

# SOL's shops/townsfolk (owner 15), placed as greybox markers that block movement.
# shortcut: markers only, no store menu / dialogue / buy-sell; upgrade when the
# vendor-interaction system is built.
func _build_npcs() -> void:
    var f := FileAccess.open(npcs_path, FileAccess.READ)
    if f == null:
        return
    var data: Variant = JSON.parse_string(f.get_as_text())
    f.close()
    if typeof(data) != TYPE_DICTIONARY:
        return
    var parent := get_parent()
    var npcs: Array = data.get("npcs", [])
    for npc in npcs:
        if typeof(npc) != TYPE_ARRAY or npc.size() < 2:
            continue
        var node := NpcScene.instantiate()
        parent.add_child(node)
        node.global_position = Vector2(float(npc[0]), float(npc[1]))
    print("world_builder: placed %d npcs" % npcs.size())

func _build_decals(path: String, color: Color, z: int, label: String, tex: Texture2D = null) -> void:
    var f := FileAccess.open(path, FileAccess.READ)
    if f == null:
        return
    var data: Variant = JSON.parse_string(f.get_as_text())
    f.close()
    if typeof(data) != TYPE_DICTIONARY:
        return
    var parent := get_parent()
    var rects: Array = data.get("rects", [])
    for rect in rects:
        if typeof(rect) != TYPE_ARRAY or rect.size() < 4:
            continue
        var x: float = float(rect[0]); var y: float = float(rect[1])
        var w: float = float(rect[2]); var h: float = float(rect[3])
        var poly := Polygon2D.new()
        poly.color = color
        poly.z_index = z
        poly.polygon = PackedVector2Array([Vector2(x, y), Vector2(x + w, y), Vector2(x + w, y + h), Vector2(x, y + h)])
        if tex != null:
            # Tile the 64px tile every 128 world units (2x density, like the
            # ground). uv from world coords so neighbouring rects tile seamlessly.
            poly.texture = tex
            poly.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
            poly.color = Color.WHITE
            var uv := PackedVector2Array()
            for p in poly.polygon:
                uv.append(p * 0.5)
            poly.uv = uv
        parent.add_child(poly)
    print("world_builder: placed %d %s rects" % [rects.size(), label])

func _load_rects(path: String) -> Array[Rect2]:
    var out: Array[Rect2] = []
    var f := FileAccess.open(path, FileAccess.READ)
    if f == null:
        return out
    var data: Variant = JSON.parse_string(f.get_as_text())
    f.close()
    if typeof(data) != TYPE_DICTIONARY:
        return out
    for r in data.get("rects", []):
        if typeof(r) == TYPE_ARRAY and r.size() >= 4:
            out.append(Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3])))
    return out

# Scatter decorative ground props across the core play area so the flat ground
# plane reads as a world (depth from their height + shadows). Decorative only:
# no collision, so pathing is unchanged. Kept off the sanctuary and the paved
# roads/plazas. Deterministic (fixed seed) so the layout is stable per build.
# shortcut: dense disc around spawn only (radius below) — far regions stay bare;
# widen or switch to per-region density once perf on the Deck is confirmed.
func _scatter_props() -> void:
    var parent := get_parent()
    var clear: Array[Rect2] = _load_rects(roads_path) + _load_rects(plazas_path)
    var rng := RandomNumberGenerator.new()
    rng.seed = 1337
    var radius := 4500.0
    var placed := 0
    for i in 2500:
        var ang := rng.randf() * TAU
        var p := Vector2.from_angle(ang) * (sqrt(rng.randf()) * radius)
        if p.length() < 340.0:
            continue                         # keep the sanctuary clear
        var on_paving := false
        for rect in clear:
            if rect.has_point(p):
                on_paving = true
                break
        if on_paving:
            continue
        var tex: Texture2D = PropTex[rng.randi() % PropTex.size()]
        var s := Sprite2D.new()
        s.texture = tex
        s.centered = false
        # Anchor at the ground line (sprite y = height-4, where the shadow sits),
        # displayed at 2× to match the ground/tree pixel density.
        s.offset = Vector2(-tex.get_width() / 2.0, -(tex.get_height() - 4))
        s.scale = Vector2(2, 2)
        s.global_position = p
        parent.add_child(s)
        placed += 1
    print("world_builder: scattered %d props" % placed)
