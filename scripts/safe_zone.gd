extends Area2D

## A safe zone at the hub. While the player stands inside, they regenerate HP
## (the regen itself lives on the player). Gives a reason to retreat and survive.

func _ready() -> void:
    body_entered.connect(_on_body_entered)
    body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node) -> void:
    if body.is_in_group("player") and body.has_method("enter_safe_zone"):
        body.enter_safe_zone()
        GameState.toast("Resting at the hub — healing")

func _on_body_exited(body: Node) -> void:
    if body.is_in_group("player") and body.has_method("exit_safe_zone"):
        body.exit_safe_zone()
