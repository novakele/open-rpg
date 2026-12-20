extends Area2D

## A piece of gear lying in the world. Step onto it and press pickup (G / gamepad
## A) to equip it; your current item of that slot drops here in its place.
const SELF := preload("res://scenes/item_pickup.tscn")

## Set in the editor to hand-place a specific item by name; left blank for drops.
@export var preset_name: String = ""

var data: Dictionary = {}
var _player_near: bool = false

func _ready() -> void:
    body_entered.connect(_on_body_entered)
    body_exited.connect(_on_body_exited)
    if preset_name != "":
        setup(Items.by_name(preset_name))

func setup(d: Dictionary) -> void:
    data = d
    var icon: Polygon2D = $Icon
    if d.get("kind") == "weapon":
        icon.color = Color(0.82, 0.82, 0.88)
        icon.polygon = PackedVector2Array([Vector2(0, -16), Vector2(5, 6), Vector2(0, 15), Vector2(-5, 6)])
    else:
        icon.color = Color(0.55, 0.78, 0.92)
        icon.polygon = PackedVector2Array([Vector2(0, -12), Vector2(11, 0), Vector2(0, 12), Vector2(-11, 0)])

func _desc() -> String:
    if data.get("kind") == "weapon":
        return "%s (%d dmg, %.2fs swing)" % [data.get("name"), int(data.get("damage")), data.get("cooldown")]
    var s: String = data.get("stat", "")
    if s == "hp":
        return "%s (+%d max HP)" % [data.get("name"), int(data.get("value"))]
    if s == "damage":
        return "%s (+%d dmg)" % [data.get("name"), int(data.get("value"))]
    return "%s (+%.2fs faster swing)" % [data.get("name"), data.get("value")]

func _on_body_entered(body: Node) -> void:
    if body.is_in_group("player"):
        _player_near = true
        GameState.set_prompt("Press A: equip %s" % _desc())

func _on_body_exited(body: Node) -> void:
    if body.is_in_group("player"):
        _player_near = false
        GameState.set_prompt("")

func _process(_delta: float) -> void:
    if _player_near and Input.is_action_just_pressed("orpg_pickup"):
        var player := get_tree().get_first_node_in_group("player")
        if player == null or not player.has_method("equip"):
            return
        var displaced: Dictionary = player.equip(data)
        if not displaced.is_empty():
            var drop := SELF.instantiate()
            get_parent().add_child(drop)
            drop.global_position = global_position
            drop.setup(displaced)
        GameState.toast.emit("Equipped %s" % data.get("name"))
        GameState.set_prompt("")
        queue_free()
