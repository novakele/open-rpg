extends Area2D

## A job board at the hub. Take a job (a progression goal), then it pays out
## automatically in the field — no returning to turn it in.
@export var goal_level: int = 3
@export var reward: int = 50

var _player_near: bool = false

func _ready() -> void:
    body_entered.connect(_on_body_entered)
    body_exited.connect(_on_body_exited)
    GameState.bounty_changed.connect(_refresh)
    GameState.level_changed.connect(_on_level_changed)

func _on_body_entered(body: Node) -> void:
    if body.is_in_group("player"):
        _player_near = true
        _refresh()

func _on_body_exited(body: Node) -> void:
    if body.is_in_group("player"):
        _player_near = false
        GameState.set_prompt("")

func _on_level_changed(_level: int, _xp: int, _to_next: int) -> void:
    _refresh()

func _process(_delta: float) -> void:
    if _player_near and Input.is_action_just_pressed("orpg_interact"):
        # Can only take it if it isn't active and you haven't already met the goal.
        if not GameState.bounty_active and GameState.level < goal_level:
            GameState.start_bounty(goal_level, reward)
        _refresh()

func _refresh() -> void:
    if not _player_near:
        return
    if GameState.bounty_active:
        if GameState.bounty_done:
            GameState.set_prompt("Job done. Thanks, merc.")
        else:
            GameState.set_prompt("Job: reach level %d (you're %d) — paid automatically" % [GameState.bounty_goal_level, GameState.level])
    elif GameState.level < goal_level:
        GameState.set_prompt("Press Y: take job — reach level %d (+%dg)" % [goal_level, reward])
    else:
        GameState.set_prompt("No new jobs posted right now")
