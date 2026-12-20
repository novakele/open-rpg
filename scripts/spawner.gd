extends Node2D

## Keeps the world populated so there's always something to fight. Spawns
## enemies in a ring around the hub, up to a cap.
const EnemyScene := preload("res://scenes/enemy.tscn")

@export var max_enemies: int = 5
@export var spawn_interval: float = 2.0
@export var radius_min: float = 280.0
@export var radius_max: float = 750.0

var _timer: float = 0.0

func _process(delta: float) -> void:
    _timer -= delta
    if _timer <= 0.0:
        _timer = spawn_interval
        _maybe_spawn()

func _maybe_spawn() -> void:
    if get_tree().get_nodes_in_group("enemies").size() >= max_enemies:
        return
    var enemy := EnemyScene.instantiate()
    get_parent().add_child(enemy)
    var angle := randf() * TAU
    var r := randf_range(radius_min, radius_max)
    enemy.global_position = Vector2(cos(angle), sin(angle)) * r
