extends CanvasLayer

## The level-up skill picker. Opens (and pauses the game) whenever there are
## unspent skill points; pick one of the hero's 5 skills to rank up.
var _dim: ColorRect
var _panel: ColorRect
var _title: Label
var _hint: Label
var _rows: Array = []
var _selected: int = 0

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    layer = 20
    _dim = ColorRect.new()
    _dim.color = Color(0, 0, 0, 0.6)
    _dim.set_anchors_preset(Control.PRESET_FULL_RECT)
    _dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(_dim)
    _panel = ColorRect.new()
    _panel.color = Color(0.12, 0.13, 0.16, 0.98)
    _panel.position = Vector2(340, 150)
    _panel.size = Vector2(600, 500)
    _dim.add_child(_panel)
    _title = _mk_label(Vector2(26, 20), 26)
    _hint = _mk_label(Vector2(26, 458), 15)
    _hint.text = "Up / Down to choose   ·   A or X to learn"
    for i in range(5):
        _rows.append(_mk_label(Vector2(26, 88 + i * 70), 19))
    visible = false
    GameState.skill_points_changed.connect(_on_points_changed)
    if GameState.skill_points > 0:
        call_deferred("_open")

func _mk_label(pos: Vector2, size: int) -> Label:
    var l := Label.new()
    l.position = pos
    l.size = Vector2(548, size + 46)
    l.add_theme_font_size_override("font_size", size)
    _panel.add_child(l)
    return l

func _on_points_changed(p: int) -> void:
    if p > 0 and not visible:
        _open()

func _open() -> void:
    _selected = 0
    visible = true
    get_tree().paused = true
    _refresh()

func _refresh() -> void:
    var cls: String = GameState.hero_class
    var skills: Array = Heroes.skills_of(cls)
    var ranks: Array = GameState.skill_ranks
    var pts: int = GameState.skill_points
    _title.text = "%s — level up!   %d point%s to spend" % [cls, pts, "" if pts == 1 else "s"]
    for i in range(5):
        var sk: Dictionary = skills[i] if i < skills.size() else {}
        var r: int = int(ranks[i]) if i < ranks.size() else 0
        var mx: int = int(sk.get("max", 5))
        var arrow: String = "> " if i == _selected else "    "
        _rows[i].text = "%s%s   [%d/%d]\n      %s" % [arrow, sk.get("name", "-"), r, mx, sk.get("desc", "")]
        if r >= mx:
            _rows[i].modulate = Color(0.5, 0.5, 0.55)
        elif i == _selected:
            _rows[i].modulate = Color(1.0, 0.92, 0.55)
        else:
            _rows[i].modulate = Color(0.88, 0.88, 0.9)

func _process(_delta: float) -> void:
    if not visible:
        return
    if _pressed("ui_down"):
        _selected = (_selected + 1) % 5
        _refresh()
    elif _pressed("ui_up"):
        _selected = (_selected + 4) % 5
        _refresh()
    # Confirm on the default accept OR the game's own face buttons (A = pickup,
    # X = attack), so whichever the player reaches for learns the skill.
    elif _pressed("ui_accept") or _pressed("orpg_pickup") or _pressed("orpg_attack"):
        _confirm()

func _pressed(action: String) -> bool:
    return InputMap.has_action(action) and Input.is_action_just_pressed(action)

func _confirm() -> void:
    var skills: Array = Heroes.skills_of(GameState.hero_class)
    if _selected >= skills.size():
        return
    var mx: int = int(skills[_selected].get("max", 5))
    if int(GameState.skill_ranks[_selected]) >= mx:
        return
    GameState.skill_ranks[_selected] = int(GameState.skill_ranks[_selected]) + 1
    GameState.skill_points -= 1
    GameState.save_game()
    var player := get_tree().get_first_node_in_group("player")
    if player and player.has_method("_update_stats"):
        player._update_stats()
    GameState.toast.emit("Learned %s" % skills[_selected].get("name", "skill"))
    if GameState.skill_points <= 0:
        _close()
    else:
        _refresh()

func _close() -> void:
    visible = false
    get_tree().paused = false
