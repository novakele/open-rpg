extends Area2D

## A job board at the hub. Stand near it and press interact (E / F / gamepad Y)
## to take a bounty, then return to claim the reward once it's done.
@export var bounty_target: int = 3
@export var bounty_reward: int = 50

var _player_near: bool = false

func _ready() -> void:
    body_entered.connect(_on_body_entered)
    body_exited.connect(_on_body_exited)
    GameState.bounty_changed.connect(_refresh)

func _on_body_entered(body: Node) -> void:
    if body.is_in_group("player"):
        _player_near = true
        _refresh()

func _on_body_exited(body: Node) -> void:
    if body.is_in_group("player"):
        _player_near = false
        GameState.set_prompt("")

func _process(_delta: float) -> void:
    if _player_near and Input.is_action_just_pressed("orpg_interact"):
        if not GameState.bounty_active:
            GameState.start_bounty(bounty_target, bounty_reward)
        elif GameState.bounty_complete():
            GameState.turn_in()
        _refresh()

func _refresh() -> void:
    if not _player_near:
        return
    if not GameState.bounty_active:
        GameState.set_prompt("Press E: take bounty (kill %d, +%dg)" % [bounty_target, bounty_reward])
    elif GameState.bounty_complete():
        GameState.set_prompt("Press E: claim +%dg" % GameState.bounty_reward)
    else:
        GameState.set_prompt("Bounty in progress: %d / %d" % [GameState.bounty_progress, GameState.bounty_target])
