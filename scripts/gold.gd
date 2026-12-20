extends Area2D

## A dropped gold pickup. Step onto it and press the pickup button (A) to collect.
@export var value: int = 10

var _player_near: bool = false

func _ready() -> void:
    body_entered.connect(_on_body_entered)
    body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node) -> void:
    if body.is_in_group("player"):
        _player_near = true
        GameState.set_prompt("Press A: pick up %d gold" % value)

func _on_body_exited(body: Node) -> void:
    if body.is_in_group("player"):
        _player_near = false
        GameState.set_prompt("")

func _process(_delta: float) -> void:
    if _player_near and Input.is_action_just_pressed("orpg_pickup"):
        GameState.add_gold(value)
        GameState.set_prompt("")
        queue_free()
