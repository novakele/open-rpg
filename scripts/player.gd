extends CharacterBody2D

## Movement speed in pixels per second. You can tweak this live in the
## Inspector when the Player node is selected, no code needed.
@export var speed: float = 320.0

func _ready() -> void:
    # Register the movement controls once when the game starts. Doing this in
    # code means keyboard, left stick, and D-pad all work with no setup in the
    # editor. Later you can also set these up in Project > Project Settings > Input Map.
    _register_controls()

func _physics_process(_delta: float) -> void:
    # get_vector returns a direction from -1..1 on each axis, already combining
    # keyboard + analog stick, and handles diagonals cleanly.
    var direction: Vector2 = Input.get_vector(
        "orpg_move_left", "orpg_move_right", "orpg_move_up", "orpg_move_down")
    velocity = direction * speed
    move_and_slide()

func _register_controls() -> void:
    _add_action("orpg_move_left",  [KEY_A, KEY_LEFT],  JOY_AXIS_LEFT_X, -1.0, JOY_BUTTON_DPAD_LEFT)
    _add_action("orpg_move_right", [KEY_D, KEY_RIGHT], JOY_AXIS_LEFT_X,  1.0, JOY_BUTTON_DPAD_RIGHT)
    _add_action("orpg_move_up",    [KEY_W, KEY_UP],    JOY_AXIS_LEFT_Y, -1.0, JOY_BUTTON_DPAD_UP)
    _add_action("orpg_move_down",  [KEY_S, KEY_DOWN],  JOY_AXIS_LEFT_Y,  1.0, JOY_BUTTON_DPAD_DOWN)

func _add_action(action: String, keys: Array, axis: int, axis_value: float, dpad_button: int) -> void:
    if InputMap.has_action(action):
        return
    InputMap.add_action(action, 0.2) # 0.2 = analog-stick deadzone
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
