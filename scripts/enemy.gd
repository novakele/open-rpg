extends CharacterBody2D

const GoldScene := preload("res://scenes/gold.tscn")
const ItemScene := preload("res://scenes/item_pickup.tscn")

## A greybox enemy: wanders until the player comes close, then chases and
## attacks on a cooldown. Still simple — tune everything in the Inspector.
@export var speed: float = 90.0
@export var chase_speed: float = 150.0
@export var max_hp: int = 30
@export var aggro_range: float = 182.0
@export var attack_range: float = 42.0
@export var attack_damage: int = 8
@export var attack_cooldown: float = 1.0
@export var xp_reward: int = 15
@export var gold_drop: int = 10
@export var item_drop_chance: float = 0.15
@export var leash_base: float = 15.0      # min time chasing a lost player before giving up
@export var leash_jitter: float = 15.0    # random extra on top, so give-up staggers (15-30s total)
@export var home_radius: float = 70.0     # once home, wander only within this radius of the spot
@export var safe_zone_buffer: float = 100.0  # keep this far back from a safe zone's edge (no hugging)

var hp: int
var _dir: Vector2 = Vector2.ZERO
var _wander_timer: float = 0.0
var _cooldown: float = 0.0
var _home: Vector2
var _home_set: bool = false
var _aggro: bool = false
var _leash_timer: float = 0.0
var _leash_limit: float = 15.0  # this chase's patience, rolled when it starts

const BAR_W := 32.0
const BAR_H := 5.0
const SLEEP_RANGE := 1400.0  # idle camps beyond this skip all movement (hundreds placed)
var _health_bar: Node2D
var _bar_fill: Polygon2D

func _ready() -> void:
    hp = max_hp
    add_to_group("enemies")
    _make_health_bar()
    _pick_new_direction()

# A small HP bar above the head, built in code so both the grunt and the leader
# (they share this script) get one. Hidden until the enemy is hurt.
func _make_health_bar() -> void:
    _health_bar = Node2D.new()
    _health_bar.position = Vector2(-BAR_W / 2.0, -78.0)  # above the 3x body
    _health_bar.z_index = 100              # float above the world, never occluded
    add_child(_health_bar)
    var bg := Polygon2D.new()
    bg.color = Color(0, 0, 0, 0.6)
    bg.polygon = PackedVector2Array([Vector2(-1, -1), Vector2(BAR_W + 1, -1), Vector2(BAR_W + 1, BAR_H + 1), Vector2(-1, BAR_H + 1)])
    _health_bar.add_child(bg)
    _bar_fill = Polygon2D.new()
    _bar_fill.polygon = PackedVector2Array([Vector2(0, 0), Vector2(BAR_W, 0), Vector2(BAR_W, BAR_H), Vector2(0, BAR_H)])
    _health_bar.add_child(_bar_fill)
    _health_bar.visible = false

# Set by the camp placer (spawner.gd) before add_child, so _ready's hp=max_hp and
# the tint/size take effect. Duplicates the collision shape so tiers don't share one.
func apply_tier(s: Dictionary) -> void:
    max_hp = int(s["hp"])
    attack_damage = int(s["dmg"])
    xp_reward = int(s["xp"])
    gold_drop = int(s["gold"])
    chase_speed = float(s["speed"])
    item_drop_chance = float(s.get("drop", item_drop_chance))
    var body := get_node_or_null("Body")
    if body:
        body.color = s["color"]
        body.scale = Vector2(3, 3) * float(s["scale"])
    var cs := get_node_or_null("CollisionShape2D")
    if cs and cs.shape:
        cs.shape = cs.shape.duplicate()
        cs.shape.radius = float(s["coll"])

func _update_health_bar() -> void:
    var ratio := clampf(float(hp) / float(max_hp), 0.0, 1.0)
    _bar_fill.scale.x = ratio
    _bar_fill.color = Color(0.8, 0.2, 0.2).lerp(Color(0.3, 0.85, 0.3), ratio)
    _health_bar.visible = hp < max_hp and hp > 0

func _physics_process(delta: float) -> void:
    if not _home_set:
        _home = global_position  # captured on the first frame (spawner sets pos after _ready)
        _home_set = true
    _cooldown = max(0.0, _cooldown - delta)
    var player := get_tree().get_first_node_in_group("player")
    # Far-away camps sleep: with hundreds of enemies across the map, skip all
    # movement until the player is roughly within a screen or two.
    if player and not _aggro and global_position.distance_to(player.global_position) > SLEEP_RANGE:
        velocity = Vector2.ZERO
        return
    # No aggro while the player is resting in a safe zone — they get a break until
    # they step back out.
    var player_near: bool = player and not player.in_safe_zone and global_position.distance_to(player.global_position) <= aggro_range
    if player_near:
        if not _aggro:
            _leash_limit = leash_base + randf() * leash_jitter  # roll this chase's patience
        _aggro = true
        _leash_timer = 0.0
    elif _aggro:
        _leash_timer += delta
        if _leash_timer >= _leash_limit:
            _aggro = false  # gave up — head back to the home spot
    if _aggro and player:
        _chase(player)
    else:
        _return_or_wander(delta)
    move_and_slide()
    _keep_out_of_safe_zones()

func _return_or_wander(delta: float) -> void:
    if global_position.distance_to(_home) > home_radius:
        velocity = (_home - global_position).normalized() * speed  # walk home
    else:
        _wander(delta)

func _keep_out_of_safe_zones() -> void:
    # Enemies can't enter a regen zone — held at the edge. The zone is a square
    # (zone_radius is its half-size), so push out along the nearest side.
    for zone in get_tree().get_nodes_in_group("safe_zones"):
        var half: float = zone.zone_radius + safe_zone_buffer
        var local: Vector2 = global_position - zone.global_position
        if abs(local.x) < half and abs(local.y) < half:
            if half - abs(local.x) < half - abs(local.y):
                local.x = (1.0 if local.x >= 0.0 else -1.0) * half
            else:
                local.y = (1.0 if local.y >= 0.0 else -1.0) * half
            global_position = zone.global_position + local

func _chase(player: Node2D) -> void:
    var to_player: Vector2 = player.global_position - global_position
    if to_player.length() <= attack_range:
        velocity = Vector2.ZERO
        if _cooldown <= 0.0:
            _attack(player)
    else:
        velocity = to_player.normalized() * chase_speed

func _attack(player: Node) -> void:
    _cooldown = attack_cooldown
    if player.has_method("take_damage"):
        player.take_damage(attack_damage)
    modulate = Color(1.0, 0.7, 0.4) # lunge flash
    create_tween().tween_property(self, "modulate", Color(1, 1, 1), 0.2)

func _wander(delta: float) -> void:
    _wander_timer -= delta
    if _wander_timer <= 0.0 or get_slide_collision_count() > 0:
        _pick_new_direction()
    velocity = _dir * speed

func _pick_new_direction() -> void:
    _wander_timer = randf_range(0.8, 2.0)
    if randf() < 0.3:
        _dir = Vector2.ZERO # pause sometimes, so it reads as alive
    else:
        _dir = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).normalized()

func take_damage(amount: int) -> void:
    hp -= amount
    _update_health_bar()
    _show_damage_number(amount)
    modulate = Color(1.0, 0.4, 0.4)
    create_tween().tween_property(self, "modulate", Color(1, 1, 1), 0.2)
    if hp <= 0:
        die()

# A damage number that floats up and fades. Parented to the world (not self) and
# driven by its own tween, so it survives this enemy dying on the killing blow.
func _show_damage_number(amount: int) -> void:
    var lbl := Label.new()
    lbl.text = str(amount)
    lbl.z_index = 200
    lbl.add_theme_font_size_override("font_size", 20)
    lbl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.4))
    lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0))
    lbl.add_theme_constant_override("outline_size", 4)
    get_parent().add_child(lbl)
    lbl.global_position = global_position + Vector2(-8, -84)
    var tw := lbl.create_tween()
    tw.set_parallel(true)
    tw.tween_property(lbl, "global_position:y", lbl.global_position.y - 30.0, 0.6)
    tw.tween_property(lbl, "modulate:a", 0.0, 0.6)
    tw.set_parallel(false)
    tw.tween_callback(lbl.queue_free)

func die() -> void:
    GameState.add_xp(xp_reward)
    var drop_pos := global_position
    var coin := GoldScene.instantiate()
    coin.value = gold_drop
    get_parent().add_child(coin)
    coin.global_position = drop_pos
    if randf() < item_drop_chance:
        var it := ItemScene.instantiate()
        get_parent().add_child(it)
        it.global_position = drop_pos + Vector2(randf_range(-28, 28), randf_range(-28, 28))
        it.setup(Items.random_item())
    queue_free()
