extends CanvasLayer

## Reads player HP + loadout (via signals) and run state from GameState.
@onready var health_label: Label = $Health
@onready var gold_label: Label = $Gold
@onready var level_label: Label = $Level
@onready var bounty_label: Label = $Bounty
@onready var weapon_label: Label = $Weapon
@onready var trinket_label: Label = $Trinket
@onready var prompt_label: Label = $Prompt
@onready var toast_label: Label = $Toast
@onready var class_label: Label = $Class

var _toast_token: int = 0

func _ready() -> void:
    var player := get_tree().get_first_node_in_group("player")
    if player:
        player.health_changed.connect(_on_health_changed)
        player.loadout_changed.connect(_on_loadout_changed)
        _on_health_changed(player.hp, player.max_hp)
    GameState.gold_changed.connect(_on_gold_changed)
    GameState.level_changed.connect(_on_level_changed)
    GameState.bounty_changed.connect(_on_bounty_changed)
    GameState.prompt_changed.connect(_on_prompt_changed)
    GameState.toast.connect(_on_toast)
    _on_gold_changed(GameState.gold)
    _on_level_changed(GameState.level, GameState.xp, GameState.xp_to_next())
    _on_bounty_changed()
    _on_loadout_changed()
    _on_prompt_changed(GameState.prompt)
    class_label.text = "Class  %s" % GameState.hero_class

func _on_health_changed(hp: int, max_hp: int) -> void:
    health_label.text = "HP  %d / %d" % [hp, max_hp]

func _on_gold_changed(gold: int) -> void:
    gold_label.text = "Gold  %d" % gold

func _on_level_changed(level: int, xp: int, to_next: int) -> void:
    level_label.text = "Lv %d   %d / %d XP" % [level, xp, to_next]

func _on_bounty_changed() -> void:
    if not GameState.bounty_active:
        bounty_label.text = "Job  none"
    elif GameState.bounty_done:
        bounty_label.text = "Job  done"
    else:
        bounty_label.text = "Job  reach Lv %d" % GameState.bounty_goal_level

func _on_loadout_changed() -> void:
    weapon_label.text = "Weapon  %s" % GameState.weapon.get("name", "-")
    if GameState.trinket.is_empty():
        trinket_label.text = "Trinket  none"
    else:
        trinket_label.text = "Trinket  %s" % GameState.trinket.get("name", "-")

func _on_prompt_changed(text: String) -> void:
    prompt_label.text = text

func _on_toast(text: String) -> void:
    toast_label.text = text
    _toast_token += 1
    var token := _toast_token
    await get_tree().create_timer(2.5).timeout
    if token == _toast_token:
        toast_label.text = ""
