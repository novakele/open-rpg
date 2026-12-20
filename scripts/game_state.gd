extends Node

## Autoloaded singleton (registered in project.godot). Holds run state that the
## HUD reads, and persists it to disk. Access it as GameState.

signal gold_changed(gold: int)
signal level_changed(level: int, xp: int, xp_to_next: int)
signal bounty_changed()
signal prompt_changed(text: String)
signal toast(text: String)
signal skill_points_changed(points: int)

const SAVE_PATH := "user://save.json"

var gold: int = 0
var level: int = 1
var xp: int = 0

# Jobs are progression goals, not fetch quests (not persisted — a per-session goal).
var bounty_active: bool = false
var bounty_goal_level: int = 0
var bounty_reward: int = 0
var bounty_done: bool = false

# The player's base: permanent once founded. Persisted.
var base_founded: bool = false
var base_pos: Vector2 = Vector2.ZERO

# Equipment: one weapon + one trinket (no inventory). Persisted.
var weapon: Dictionary = {"kind": "weapon", "name": "Worn Sword", "damage": 10, "cooldown": 0.45}
var trinket: Dictionary = {}

# Hero class and skill ranks (one skill point spent per level up). Persisted.
var hero_class: String = "Battlemage"
var skill_ranks: Array = [0, 0, 0, 0, 0]
var skill_points: int = 0

var prompt: String = ""

var _autosave_timer: float = 0.0

func _ready() -> void:
    load_game()
    get_tree().set_auto_accept_quit(false) # so we can save on window close

func _process(delta: float) -> void:
    _autosave_timer += delta
    if _autosave_timer >= 15.0:
        _autosave_timer = 0.0
        save_game()

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST:
        save_game()
        get_tree().quit()

func quit_game() -> void:
    save_game()
    get_tree().quit()

## Wipe all progress back to a fresh start and reload the world.
func reset_game() -> void:
    gold = 0
    level = 1
    xp = 0
    bounty_active = false
    bounty_goal_level = 0
    bounty_reward = 0
    bounty_done = false
    base_founded = false
    base_pos = Vector2.ZERO
    weapon = {"kind": "weapon", "name": "Worn Sword", "damage": 10, "cooldown": 0.45}
    trinket = {}
    hero_class = "Battlemage"
    skill_ranks = [0, 0, 0, 0, 0]
    skill_points = 0
    save_game()
    toast.emit("Save reset — starting over")
    get_tree().paused = false
    get_tree().reload_current_scene()

func xp_to_next() -> int:
    # Accelerating curve: L1->2 stays ~10 small mobs (grunt 15 XP = 150), but each
    # level costs steeply more so a single tiered camp isn't a whole level.
    # 1->2 150, 2->3 340, 3->4 630, 4->5 1020, 5->6 1510, ...
    return 60 + level * 40 + level * level * 50

func add_gold(amount: int) -> void:
    gold += amount
    gold_changed.emit(gold)

func add_xp(amount: int) -> void:
    xp += amount
    var leveled := false
    while xp >= xp_to_next():
        xp -= xp_to_next()
        level += 1
        leveled = true
        skill_points += 1
        skill_points_changed.emit(skill_points)
        toast.emit("Level up! Lv %d — choose a skill" % level)
        _check_bounty()
    level_changed.emit(level, xp, xp_to_next())
    if leveled:
        save_game()

func start_bounty(goal_level: int, reward: int) -> void:
    bounty_active = true
    bounty_goal_level = goal_level
    bounty_reward = reward
    bounty_done = false
    bounty_changed.emit()
    _check_bounty()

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

func save_game() -> void:
    var data := {
        "gold": gold,
        "level": level,
        "xp": xp,
        "base_founded": base_founded,
        "base_x": base_pos.x,
        "base_y": base_pos.y,
        "weapon": weapon,
        "trinket": trinket,
        "hero_class": hero_class,
        "skill_ranks": skill_ranks,
        "skill_points": skill_points,
    }
    var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if f != null:
        f.store_string(JSON.stringify(data))
        f.close()

func load_game() -> void:
    if not FileAccess.file_exists(SAVE_PATH):
        return
    var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if f == null:
        return
    var text := f.get_as_text()
    f.close()
    var data: Variant = JSON.parse_string(text)
    if typeof(data) != TYPE_DICTIONARY:
        return
    gold = int(data.get("gold", 0))
    level = int(data.get("level", 1))
    xp = int(data.get("xp", 0))
    base_founded = bool(data.get("base_founded", false))
    base_pos = Vector2(data.get("base_x", 0.0), data.get("base_y", 0.0))
    var w: Variant = data.get("weapon")
    if typeof(w) == TYPE_DICTIONARY and not w.is_empty():
        weapon = w
    var tr: Variant = data.get("trinket")
    if typeof(tr) == TYPE_DICTIONARY:
        trinket = tr
    hero_class = str(data.get("hero_class", hero_class))
    var sr: Variant = data.get("skill_ranks")
    if typeof(sr) == TYPE_ARRAY and sr.size() == 5:
        skill_ranks = [int(sr[0]), int(sr[1]), int(sr[2]), int(sr[3]), int(sr[4])]
    skill_points = int(data.get("skill_points", 0))
