extends Node2D

## Places the world's trees from extracted SOL map data (data/sol_trees_*.json),
## recentred on spawn and Y-flipped at export time. Data-driven so world.tscn
## stays clean and we can regenerate the layout anytime. Trees are added to the
## parent (the Y-sorted World) so they depth-sort against the player.
const TreeScene := preload("res://scenes/tree.tscn")
@export var data_path: String = "res://data/sol_trees_spawn.json"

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
