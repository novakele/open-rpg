extends CharacterBody2D

const BaseScene := preload("res://scenes/base.tscn")

@export var attack_range: float = 76.0
@export var aim_range: float = 200.0  # a swing auto-aims at the nearest enemy within this
@export var safe_regen_per_sec: float = 25.0

signal health_changed(hp: int, max_hp: int)
signal loadout_changed()

# Base stats come from the hero class; weapon/trinket/skills layer on top.
var speed: float = 320.0
var _base_speed: float = 320.0
var _base_max_hp: int = 100
var _armor_base: int = 0

var max_hp: int = 100
var attack_damage: int = 10
var armor: int = 0
var crit_chance: float = 0.0
var crit_mult: float = 1.0
var cleave_damage: int = 0
var dmg_reduce: float = 0.0

var hp: int
var facing: Vector2 = Vector2.DOWN
var spawn_position: Vector2
var _invuln: float = 0.0
var in_safe_zone: bool = false
var _regen_accum: float = 0.0
var _base: Node2D = null
var _swing_cd: float = 0.45
var _swing: float = 0.0

func _ready() -> void:
    add_to_group("player")
    var base: Dictionary = Heroes.base_of(GameState.hero_class)
    _base_max_hp = int(base.get("max_hp", 100))
    _armor_base = int(base.get("armor", 0))
    _base_speed = float(base.get("move_speed", 320))
    _update_stats()
    hp = max_hp
    spawn_position = global_position
    _register_controls()
    if GameState.base_founded:
        call_deferred("_restore_base")
    health_changed.emit(hp, max_hp)

func _physics_process(delta: float) -> void:
    _invuln = max(0.0, _invuln - delta)
    _swing = max(0.0, _swing - delta)
    _regen(delta)
    var direction: Vector2 = Input.get_vector(
        "orpg_move_left", "orpg_move_right", "orpg_move_up", "orpg_move_down")
    if direction != Vector2.ZERO:
        facing = direction
    velocity = direction * speed
    move_and_slide()
    if Input.is_action_just_pressed("orpg_attack"):
        _attack()
    if Input.is_action_just_pressed("orpg_found_base"):
        _try_found_base()
    if Input.is_action_just_pressed("orpg_quit"):
        GameState.quit_game()
    if Input.is_action_just_pressed("orpg_reset"):
        GameState.reset_game()

func _attack() -> void:
    if in_safe_zone:
        return
    if _swing > 0.0:
        return
    _swing = _swing_cd
    # Auto-aim the swing at the nearest enemy within aim_range, moving or not, so
    # you never have to walk toward a mob just to face it. Falls back to your
    # movement facing when nothing is near.
    var nearest: Node2D = null
    var nd := aim_range
    for e in get_tree().get_nodes_in_group("enemies"):
        var d: float = global_position.distance_to(e.global_position)
        if d < nd:
            nd = d
            nearest = e
    if nearest != null:
        facing = (nearest.global_position - global_position).normalized()
    _show_swing()
    var dmg := attack_damage
    if crit_chance > 0.0 and randf() < crit_chance:
        dmg = int(dmg * crit_mult)
    for enemy in get_tree().get_nodes_in_group("enemies"):
        var to_enemy: Vector2 = enemy.global_position - global_position
        var dist := to_enemy.length()
        if dist <= attack_range and facing.dot(to_enemy.normalized()) > 0.3:
            if enemy.has_method("take_damage"):
                enemy.take_damage(dmg)
        elif cleave_damage > 0 and dist <= attack_range * 1.1:
            if enemy.has_method("take_damage"):
                enemy.take_damage(cleave_damage)
    modulate = Color(1.3, 1.3, 1.0)
    create_tween().tween_property(self, "modulate", Color(1, 1, 1), 0.12)

# A quick slash wedge in the facing direction, sized to the real attack range, so
# the swing (and its reach) is visible even when it misses.
func _show_swing() -> void:
    var arc := Node2D.new()
    arc.rotation = facing.angle()
    arc.z_index = 50
    add_child(arc)
    var poly := Polygon2D.new()
    poly.color = Color(1.0, 1.0, 0.85, 0.5)
    var r := attack_range
    poly.polygon = PackedVector2Array([
        Vector2(0, 0), Vector2(r * 0.64, -r * 0.77), Vector2(r * 0.9, -r * 0.42),
        Vector2(r, 0), Vector2(r * 0.9, r * 0.42), Vector2(r * 0.64, r * 0.77)])
    arc.add_child(poly)
    var tw := create_tween()
    tw.tween_property(poly, "modulate:a", 0.0, 0.18)
    tw.tween_callback(arc.queue_free)

func take_damage(amount: int) -> void:
    if _invuln > 0.0:
        return
    var dealt := int(amount * (1.0 - dmg_reduce)) - armor
    if dealt < 1:
        dealt = 1
    hp -= dealt
    health_changed.emit(hp, max_hp)
    modulate = Color(1.0, 0.4, 0.4)
    create_tween().tween_property(self, "modulate", Color(1, 1, 1), 0.2)
    if hp <= 0:
        _respawn()

func _respawn() -> void:
    hp = max_hp
    global_position = spawn_position
    velocity = Vector2.ZERO
    _invuln = 1.2
    health_changed.emit(hp, max_hp)

func _regen(delta: float) -> void:
    if _near_fountain() and hp < max_hp:
        _regen_accum += safe_regen_per_sec * delta
        if _regen_accum >= 1.0:
            var healed := int(_regen_accum)
            _regen_accum -= healed
            hp = min(max_hp, hp + healed)
            health_changed.emit(hp, max_hp)
    else:
        _regen_accum = 0.0

# Healing is only near the fountain (zone centre), not across the whole sanctuary.
func _near_fountain() -> bool:
    for zone in get_tree().get_nodes_in_group("safe_zones"):
        if global_position.distance_to(zone.global_position) <= zone.regen_radius:
            return true
    return false

func enter_safe_zone() -> void:
    in_safe_zone = true

func exit_safe_zone() -> void:
    in_safe_zone = false

func equip(item: Dictionary) -> Dictionary:
    var displaced: Dictionary = {}
    if item.get("kind") == "weapon":
        displaced = GameState.weapon
        GameState.weapon = item.duplicate()
    elif item.get("kind") == "trinket":
        if not GameState.trinket.is_empty():
            displaced = GameState.trinket
        GameState.trinket = item.duplicate()
    _update_stats()
    GameState.save_game()
    return displaced

func _update_stats() -> void:
    var w: Dictionary = GameState.weapon
    attack_damage = int(w.get("damage", 10))
    _swing_cd = float(w.get("cooldown", 0.45))
    var bonus_hp := 0
    var dmg_pct := 0.0
    var speed_bonus := 0
    armor = _armor_base
    crit_chance = 0.0
    crit_mult = 1.0
    cleave_damage = 0
    dmg_reduce = 0.0
    # trinket
    var t: Dictionary = GameState.trinket
    if not t.is_empty():
        var s: String = t.get("stat", "")
        if s == "damage":
            attack_damage += int(t.get("value", 0))
        elif s == "speed":
            _swing_cd = max(0.12, _swing_cd - float(t.get("value", 0.0)))
        elif s == "hp":
            bonus_hp += int(t.get("value", 0))
    # hero skills
    var skills: Array = Heroes.skills_of(GameState.hero_class)
    var ranks: Array = GameState.skill_ranks
    for i in range(min(skills.size(), ranks.size())):
        var r: int = int(ranks[i])
        if r <= 0:
            continue
        var sk: Dictionary = skills[i]
        var eff: String = sk.get("effect", "")
        var v: float = float(sk.get("value", 0))
        match eff:
            "damage_flat":
                attack_damage += int(v * r)
            "damage_pct":
                dmg_pct += v * r
            "swing_pct":
                _swing_cd = _swing_cd * (1.0 - min(0.7, v * r))
            "crit":
                crit_chance += v * r
                crit_mult = max(crit_mult, float(sk.get("mult", 2.0)))
            "cleave":
                cleave_damage += int(v * r)
            "max_hp":
                bonus_hp += int(v * r)
            "dmg_reduce":
                dmg_reduce = min(0.75, dmg_reduce + v * r)
            "move_speed":
                speed_bonus += int(v * r)
    # WC3-faithful per-level attribute growth (scaled; see Heroes.level_bonuses).
    # Added before the %-damage and clamp below, so % skills scale it too.
    var lb: Dictionary = Heroes.level_bonuses(GameState.hero_class, GameState.level)
    bonus_hp += int(lb["hp"])
    armor += int(lb["armor"])
    attack_damage += int(lb["damage"])
    _swing_cd = _swing_cd / (1.0 + float(lb["attack_speed_pct"]))
    attack_damage = int(attack_damage * (1.0 + dmg_pct))
    _swing_cd = max(0.12, _swing_cd)
    max_hp = _base_max_hp + bonus_hp
    speed = _base_speed + speed_bonus
    if hp > max_hp:
        hp = max_hp
    health_changed.emit(hp, max_hp)
    loadout_changed.emit()

func _try_found_base() -> void:
    if _base != null:
        GameState.toast.emit("Your homestead already stands — it can't be moved")
        return
    if GameState.level < 5:
        GameState.toast.emit("Reach level 5 to raise a homestead (you're level %d)" % GameState.level)
        return
    _base = BaseScene.instantiate()
    get_parent().add_child(_base)
    _base.global_position = global_position
    spawn_position = global_position
    GameState.base_founded = true
    GameState.base_pos = global_position
    GameState.save_game()
    GameState.toast.emit("Homestead raised here — this is permanent")

func _restore_base() -> void:
    if _base != null:
        return
    _base = BaseScene.instantiate()
    get_parent().add_child(_base)
    _base.global_position = GameState.base_pos
    spawn_position = GameState.base_pos
    global_position = GameState.base_pos

func _register_controls() -> void:
    _add_move_action("orpg_move_left",  [KEY_A, KEY_LEFT],  JOY_AXIS_LEFT_X, -1.0, JOY_BUTTON_DPAD_LEFT)
    _add_move_action("orpg_move_right", [KEY_D, KEY_RIGHT], JOY_AXIS_LEFT_X,  1.0, JOY_BUTTON_DPAD_RIGHT)
    _add_move_action("orpg_move_up",    [KEY_W, KEY_UP],    JOY_AXIS_LEFT_Y, -1.0, JOY_BUTTON_DPAD_UP)
    _add_move_action("orpg_move_down",  [KEY_S, KEY_DOWN],  JOY_AXIS_LEFT_Y,  1.0, JOY_BUTTON_DPAD_DOWN)
    _add_button_action("orpg_attack", [KEY_SPACE, KEY_J], [JOY_BUTTON_X])
    _add_button_action("orpg_interact", [KEY_E, KEY_F], [JOY_BUTTON_Y])
    _add_button_action("orpg_found_base", [KEY_B], [JOY_BUTTON_B])
    _add_button_action("orpg_pickup", [KEY_G], [JOY_BUTTON_A])
    _add_button_action("orpg_quit", [KEY_ESCAPE], [JOY_BUTTON_START])
    _add_button_action("orpg_reset", [KEY_F8], [JOY_BUTTON_BACK])

func _add_move_action(action: String, keys: Array, axis: int, axis_value: float, dpad_button: int) -> void:
    if InputMap.has_action(action):
        return
    InputMap.add_action(action, 0.2)
    for key in keys:
        var key_event := InputEventKey.new()
        key_event.physical_keycode = key
        InputMap.action_add_event(action, key_event)
    var stick := InputEventJoypadMotion.new()
    stick.axis = axis
    stick.axis_value = axis_value
    InputMap.action_add_event(action, stick)
    var dpad := InputEventJoypadButton.new()
    dpad.button_index = dpad_button
    InputMap.action_add_event(action, dpad)

func _add_button_action(action: String, keys: Array, buttons: Array) -> void:
    if InputMap.has_action(action):
        return
    InputMap.add_action(action)
    for key in keys:
        var key_event := InputEventKey.new()
        key_event.physical_keycode = key
        InputMap.action_add_event(action, key_event)
    for button in buttons:
        var pad_event := InputEventJoypadButton.new()
        pad_event.button_index = button
        InputMap.action_add_event(action, pad_event)
