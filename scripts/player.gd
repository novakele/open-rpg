extends CharacterBody2D

const BaseScene := preload("res://scenes/base.tscn")

@export var speed: float = 320.0
@export var attack_range: float = 76.0
@export var attack_damage: int = 10
@export var max_hp: int = 100
@export var safe_regen_per_sec: float = 25.0

## Fires whenever HP changes, so the HUD can update.
signal health_changed(hp: int, max_hp: int)

var hp: int
var facing: Vector2 = Vector2.DOWN
## Where death sends you back to. Later, your base overrides this.
var spawn_position: Vector2
var _invuln: float = 0.0
var in_safe_zone: bool = false
var _regen_accum: float = 0.0
var _base: Node2D = null

func _ready() -> void:
    add_to_group("player")
    hp = max_hp
    spawn_position = global_position
    _register_controls()
    if GameState.base_founded:
        call_deferred("_restore_base")
    health_changed.emit(hp, max_hp)

func _physics_process(delta: float) -> void:
    _invuln = max(0.0, _invuln - delta)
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

func _attack() -> void:
    # No fighting from safety: can't attack while in a regen zone.
    if in_safe_zone:
        return
    for enemy in get_tree().get_nodes_in_group("enemies"):
        var to_enemy: Vector2 = enemy.global_position - global_position
        if to_enemy.length() <= attack_range and facing.dot(to_enemy.normalized()) > 0.3:
            if enemy.has_method("take_damage"):
                enemy.take_damage(attack_damage)
    modulate = Color(1.3, 1.3, 1.0)
    create_tween().tween_property(self, "modulate", Color(1, 1, 1), 0.12)

func take_damage(amount: int) -> void:
    if _invuln > 0.0:
        return
    hp -= amount
    health_changed.emit(hp, max_hp)
    modulate = Color(1.0, 0.4, 0.4)
    create_tween().tween_property(self, "modulate", Color(1, 1, 1), 0.2)
    if hp <= 0:
        _respawn()

func _respawn() -> void:
    # No save stakes, ever: death just returns you to spawn (or your base later).
    hp = max_hp
    global_position = spawn_position
    velocity = Vector2.ZERO
    _invuln = 1.2 # brief grace so you aren't instantly re-hit
    health_changed.emit(hp, max_hp)

func _regen(delta: float) -> void:
    if in_safe_zone and hp < max_hp:
        _regen_accum += safe_regen_per_sec * delta
        if _regen_accum >= 1.0:
            var healed := int(_regen_accum)
            _regen_accum -= healed
            hp = min(max_hp, hp + healed)
            health_changed.emit(hp, max_hp)
    else:
        _regen_accum = 0.0

func enter_safe_zone() -> void:
    in_safe_zone = true

func exit_safe_zone() -> void:
    in_safe_zone = false

func _try_found_base() -> void:
    # A base is permanent: once set it can't be moved, so this only runs once.
    if _base != null:
        GameState.toast("Your base is already founded — it can't be moved")
        return
    # Bases are an earned milestone: locked until level 5.
    if GameState.level < 5:
        GameState.toast("Reach level 5 to found a base (you're level %d)" % GameState.level)
        return
    _base = BaseScene.instantiate()
    get_parent().add_child(_base)
    _base.global_position = global_position
    spawn_position = global_position
    GameState.base_founded = true
    GameState.base_pos = global_position
    GameState.save_game()
    GameState.toast("Base founded here — this is permanent")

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
