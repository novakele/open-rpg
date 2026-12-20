extends CharacterBody2D

@export var speed: float = 320.0
@export var attack_range: float = 76.0
@export var attack_damage: int = 10
@export var max_hp: int = 100

## Fires whenever HP changes, so the HUD can update.
signal health_changed(hp: int, max_hp: int)

var hp: int
var facing: Vector2 = Vector2.DOWN
## Where death sends you back to. Later, your base overrides this.
var spawn_position: Vector2
var _invuln: float = 0.0

func _ready() -> void:
    add_to_group("player")
    hp = max_hp
    spawn_position = global_position
    _register_controls()
    health_changed.emit(hp, max_hp)

func _physics_process(delta: float) -> void:
    _invuln = max(0.0, _invuln - delta)
    var direction: Vector2 = Input.get_vector(
        "orpg_move_left", "orpg_move_right", "orpg_move_up", "orpg_move_down")
    if direction != Vector2.ZERO:
        facing = direction
    velocity = direction * speed
    move_and_slide()
    if Input.is_action_just_pressed("orpg_attack"):
        _attack()

func _attack() -> void:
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

func _register_controls() -> void:
    _add_move_action("orpg_move_left",  [KEY_A, KEY_LEFT],  JOY_AXIS_LEFT_X, -1.0, JOY_BUTTON_DPAD_LEFT)
    _add_move_action("orpg_move_right", [KEY_D, KEY_RIGHT], JOY_AXIS_LEFT_X,  1.0, JOY_BUTTON_DPAD_RIGHT)
    _add_move_action("orpg_move_up",    [KEY_W, KEY_UP],    JOY_AXIS_LEFT_Y, -1.0, JOY_BUTTON_DPAD_UP)
    _add_move_action("orpg_move_down",  [KEY_S, KEY_DOWN],  JOY_AXIS_LEFT_Y,  1.0, JOY_BUTTON_DPAD_DOWN)
    _add_button_action("orpg_attack", [KEY_SPACE, KEY_J], [JOY_BUTTON_X])
    _add_button_action("orpg_interact", [KEY_E, KEY_F], [JOY_BUTTON_Y])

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
