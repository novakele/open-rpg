extends CanvasLayer

## Reads player HP (via signal) and run state from GameState.
@onready var health_label: Label = $Health
@onready var gold_label: Label = $Gold
@onready var bounty_label: Label = $Bounty
@onready var prompt_label: Label = $Prompt

func _ready() -> void:
    var player := get_tree().get_first_node_in_group("player")
    if player:
        player.health_changed.connect(_on_health_changed)
        _on_health_changed(player.hp, player.max_hp)
    GameState.gold_changed.connect(_on_gold_changed)
    GameState.bounty_changed.connect(_on_bounty_changed)
    GameState.prompt_changed.connect(_on_prompt_changed)
    _on_gold_changed(GameState.gold)
    _on_bounty_changed()
    _on_prompt_changed(GameState.prompt)

func _on_health_changed(hp: int, max_hp: int) -> void:
    health_label.text = "HP  %d / %d" % [hp, max_hp]

func _on_gold_changed(gold: int) -> void:
    gold_label.text = "Gold  %d" % gold

func _on_bounty_changed() -> void:
    if GameState.bounty_active:
        bounty_label.text = "Bounty  %d / %d" % [GameState.bounty_progress, GameState.bounty_target]
    else:
        bounty_label.text = "Bounty  none"

func _on_prompt_changed(text: String) -> void:
    prompt_label.text = text
