extends Area2D

## A sanctuary: the player regenerates HP inside it, enemies are kept out, and
## the player can't attack while inside. Used by the hub and the player base.
@export var zone_radius: float = 180.0
## Healing only happens within this radius of the centre (the fountain), not
## across the whole safe zone. player.gd reads it.
@export var regen_radius: float = 65.0

func _ready() -> void:
    add_to_group("safe_zones")
    body_entered.connect(_on_body_entered)
    body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node) -> void:
    if body.is_in_group("player") and body.has_method("enter_safe_zone"):
        body.enter_safe_zone()
        GameState.toast.emit("Sanctuary — stand at the fountain to heal")

func _on_body_exited(body: Node) -> void:
    if body.is_in_group("player") and body.has_method("exit_safe_zone"):
        body.exit_safe_zone()
