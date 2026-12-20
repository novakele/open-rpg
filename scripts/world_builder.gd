extends Node2D

## Places the world's trees from extracted SOL map data (data/sol_trees_*.json),
## recentred on spawn and Y-flipped at export time. Data-driven so world.tscn
## stays clean and we can regenerate the layout anytime. Trees are added to the
## parent (the Y-sorted World) so they depth-sort against the player.
const TreeScene := preload("res://scenes/tree.tscn")
const NpcScene := preload("res://scenes/npc.tscn")
const DirtTex := preload("res://assets/textures/ground/dirt.png")
const CobbleTex := preload("res://assets/textures/ground/cobble.png")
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
