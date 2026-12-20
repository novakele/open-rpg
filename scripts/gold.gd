extends Area2D

## A dropped gold pickup. Walk over it to collect.
@export var value: int = 10

func _ready() -> void:
    body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
    if body.is_in_group("player"):
        GameState.add_gold(value)
        queue_free()
