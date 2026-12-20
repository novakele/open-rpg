extends CanvasLayer

## Shows the player's health. Connects to the player's health_changed signal.
@onready var health_label: Label = $Health

func _ready() -> void:
    var player := get_tree().get_first_node_in_group("player")
    if player:
        player.health_changed.connect(_on_health_changed)
        _on_health_changed(player.hp, player.max_hp)

func _on_health_changed(hp: int, max_hp: int) -> void:
    health_label.text = "HP  %d / %d" % [hp, max_hp]
