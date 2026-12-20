extends Node2D

## Places SOL's creep camps from data/sol_camps.json (derived from war3mapUnits.doo).
## Difficulty is radial — band 0 by the hub, band 3 at the edges — matching SOL's
## "easy creeping near the centre, bosses at the edges" layout. Each camp has
## filler creeps plus (for camps of 2+) one leader. One greybox scene (enemy.tscn)
## is reskinned per tier via Enemy.apply_tier, so stats stay in OUR downscaled
## tuning, not raw WC3 numbers.
const EnemyScene := preload("res://scenes/enemy.tscn")
@export var data_path: String = "res://data/sol_camps.json"

# [band][role] -> stats. role 0 = filler, 1 = leader. Each band is a clear step up;
# band 0 reproduces the tuned opening slice (grunt 30/8, leader 80/14).
var TIERS := {
    0: {0: {"hp": 30,  "dmg": 8,  "xp": 15,  "gold": 10,  "speed": 150.0, "scale": 1.0,  "coll": 16.0, "drop": 0.15, "color": Color(0.768627, 0.235294, 0.188235)},
        1: {"hp": 80,  "dmg": 14, "xp": 40,  "gold": 40,  "speed": 135.0, "scale": 1.15, "coll": 22.0, "drop": 0.6,  "color": Color(0.560784, 0.121569, 0.121569)}},
    1: {0: {"hp": 65,  "dmg": 15, "xp": 32,  "gold": 20,  "speed": 150.0, "scale": 1.1,  "coll": 18.0, "drop": 0.15, "color": Color(0.85, 0.45, 0.15)},
        1: {"hp": 170, "dmg": 24, "xp": 95,  "gold": 70,  "speed": 130.0, "scale": 1.3,  "coll": 24.0, "drop": 0.6,  "color": Color(0.6, 0.3, 0.08)}},
    2: {0: {"hp": 130, "dmg": 26, "xp": 70,  "gold": 45,  "speed": 155.0, "scale": 1.2,  "coll": 18.0, "drop": 0.18, "color": Color(0.55, 0.3, 0.75)},
        1: {"hp": 330, "dmg": 40, "xp": 210, "gold": 150, "speed": 130.0, "scale": 1.45, "coll": 26.0, "drop": 0.7,  "color": Color(0.38, 0.18, 0.55)}},
    3: {0: {"hp": 260, "dmg": 40, "xp": 140, "gold": 90,  "speed": 150.0, "scale": 1.3,  "coll": 20.0, "drop": 0.2,  "color": Color(0.3, 0.5, 0.85)},
        1: {"hp": 750, "dmg": 65, "xp": 700, "gold": 500, "speed": 120.0, "scale": 1.7,  "coll": 32.0, "drop": 1.0,  "color": Color(0.12, 0.2, 0.45)}},
}

func _ready() -> void:
    # Deferred: adding siblings to the parent during its _ready throws
    # "parent is busy setting up children" (same lesson as world_builder).
    call_deferred("_place_camps")

func _place_camps() -> void:
    var f := FileAccess.open(data_path, FileAccess.READ)
    if f == null:
        push_warning("spawner: can't open %s" % data_path)
        return
    var data: Variant = JSON.parse_string(f.get_as_text())
    f.close()
    if typeof(data) != TYPE_DICTIONARY:
        push_warning("spawner: %s is not valid JSON" % data_path)
        return
    var parent := get_parent()
    var placed := 0
    for e in data.get("enemies", []):
        if typeof(e) != TYPE_ARRAY or e.size() < 4:
            continue
        var band: int = clampi(int(e[2]), 0, 3)
        var role: int = 1 if int(e[3]) == 1 else 0
        var enemy := EnemyScene.instantiate()
        enemy.apply_tier(TIERS[band][role])
        parent.add_child(enemy)
        enemy.global_position = Vector2(float(e[0]), float(e[1]))
        placed += 1
    print("spawner: placed %d SOL creeps" % placed)
