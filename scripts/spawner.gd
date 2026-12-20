extends Node2D

## Keeps the world populated with bandit camps: each camp is a leader (tougher,
## hits harder) plus a few grunts. Spawns in a ring around the hub, up to a cap.
const EnemyScene := preload("res://scenes/enemy.tscn")
const LeaderScene := preload("res://scenes/enemy_leader.tscn")

@export var max_enemies: int = 8
@export var grunts_per_camp: int = 3
@export var spawn_interval: float = 3.0
@export var radius_min: float = 1050.0
@export var radius_max: float = 1925.0

var _timer: float = 0.0

func _process(delta: float) -> void:
    _timer -= delta
    if _timer <= 0.0:
        _timer = spawn_interval
        _maybe_spawn_camp()

func _maybe_spawn_camp() -> void:
    if get_tree().get_nodes_in_group("enemies").size() >= max_enemies:
        return
    var angle := randf() * TAU
    var r := randf_range(radius_min, radius_max)
    var center := Vector2(cos(angle), sin(angle)) * r

    var leader := LeaderScene.instantiate()
    get_parent().add_child(leader)
    leader.global_position = center

    for i in grunts_per_camp:
        var grunt := EnemyScene.instantiate()
        get_parent().add_child(grunt)
        var a := randf() * TAU
        grunt.global_position = center + Vector2(cos(a), sin(a)) * randf_range(45.0, 95.0)
