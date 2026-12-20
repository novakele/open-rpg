extends Node

## Autoloaded singleton (registered in project.godot). Holds run state that the
## HUD reads and that the save system will persist later. Access it anywhere as
## GameState.

signal gold_changed(gold: int)
signal bounty_changed()
signal prompt_changed(text: String)

var gold: int = 0

var bounty_active: bool = false
var bounty_target: int = 0
var bounty_progress: int = 0
var bounty_reward: int = 0

## A short contextual prompt (e.g. "Press E: take bounty"), shown by the HUD.
var prompt: String = ""

func add_gold(amount: int) -> void:
    gold += amount
    gold_changed.emit(gold)

func start_bounty(target: int, reward: int) -> void:
    bounty_active = true
    bounty_target = target
    bounty_progress = 0
    bounty_reward = reward
    bounty_changed.emit()

func record_kill() -> void:
    if bounty_active and bounty_progress < bounty_target:
        bounty_progress += 1
        bounty_changed.emit()

func bounty_complete() -> bool:
    return bounty_active and bounty_progress >= bounty_target

func turn_in() -> int:
    var reward := bounty_reward
    add_gold(reward)
    bounty_active = false
    bounty_target = 0
    bounty_progress = 0
    bounty_reward = 0
    bounty_changed.emit()
    return reward

func set_prompt(text: String) -> void:
    if text != prompt:
        prompt = text
        prompt_changed.emit(text)
