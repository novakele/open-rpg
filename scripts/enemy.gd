extends CharacterBody2D

## A greybox enemy: wanders aimlessly and can be hit. No attacking-back yet —
## that comes with the combat step. Tune these in the Inspector.
@export var speed: float = 90.0
@export var max_hp: int = 30

var hp: int
var _dir: Vector2 = Vector2.ZERO
var _timer: float = 0.0

func _ready() -> void:
    hp = max_hp
    add_to_group("enemies")
    _pick_new_direction()

func _physics_process(delta: float) -> void:
    _timer -= delta
    if _timer <= 0.0:
        _pick_new_direction()
    velocity = _dir * speed
    move_and_slide()
    # Bumped into something (tree, rock, edge)? Turn.
    if get_slide_collision_count() > 0:
        _pick_new_direction()

func _pick_new_direction() -> void:
    _timer = randf_range(0.8, 2.0)
    if randf() < 0.3:
        _dir = Vector2.ZERO # pause sometimes, so it reads as alive, not frantic
    else:
        _dir = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).normalized()

## Called by the player's attack.
func take_damage(amount: int) -> void:
    hp -= amount
    # flash red to show the hit landed
    modulate = Color(1.0, 0.4, 0.4)
    create_tween().tween_property(self, "modulate", Color(1, 1, 1), 0.2)
    if hp <= 0:
        die()

func die() -> void:
    # Loot drop and death effects come later; for now it just vanishes.
    queue_free()
