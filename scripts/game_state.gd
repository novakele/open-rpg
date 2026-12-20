extends Node

## Autoloaded singleton (registered in project.godot). Holds run state that the
## HUD reads and that the save system will persist later. Access it as GameState.

signal gold_changed(gold: int)
signal level_changed(level: int, xp: int, xp_to_next: int)
signal bounty_changed()
signal prompt_changed(text: String)
signal toast(text: String)

var gold: int = 0
var level: int = 1
var xp: int = 0

# Jobs are progression goals, not fetch quests: reach a level, get paid in the
# field automatically. No returning to the board to turn anything in.
var bounty_active: bool = false
var bounty_goal_level: int = 0
var bounty_reward: int = 0
var bounty_done: bool = false

var prompt: String = ""

func xp_to_next() -> int:
    return 20 + level * 15 # lvl 1->2: 35, 2->3: 50, 3->4: 65, ...

func add_gold(amount: int) -> void:
    gold += amount
    gold_changed.emit(gold)

func add_xp(amount: int) -> void:
    xp += amount
    while xp >= xp_to_next():
        xp -= xp_to_next()
        level += 1
        toast.emit("Level up! Now level %d" % level)
        _check_bounty()
    level_changed.emit(level, xp, xp_to_next())

func start_bounty(goal_level: int, reward: int) -> void:
    bounty_active = true
    bounty_goal_level = goal_level
    bounty_reward = reward
    bounty_done = false
    bounty_changed.emit()
    _check_bounty() # in case the player is already at or above the goal

func _check_bounty() -> void:
    if bounty_active and not bounty_done and level >= bounty_goal_level:
        bounty_done = true
        add_gold(bounty_reward)
        bounty_changed.emit()
        toast.emit("Job complete! +%dg" % bounty_reward)

func set_prompt(text: String) -> void:
    if text != prompt:
        prompt = text
        prompt_changed.emit(text)
