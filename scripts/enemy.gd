extends CharacterBody2D

const GoldScene := preload("res://scenes/gold.tscn")
const ItemScene := preload("res://scenes/item_pickup.tscn")

## A greybox enemy: wanders until the player comes close, then chases and
## attacks on a cooldown. Still simple — tune everything in the Inspector.
@export var speed: float = 90.0
@export var chase_speed: float = 150.0
@export var max_hp: int = 30
@export var aggro_range: float = 260.0
@export var attack_range: float = 42.0
@export var attack_damage: int = 10
@export var attack_cooldown: float = 1.0
@export var xp_reward: int = 15
@export var gold_drop: int = 10
@export var item_drop_chance: float = 0.15

var hp: int
var _dir: Vector2 = Vector2.ZERO
var _wander_timer: float = 0.0
var _cooldown: float = 0.0

func _ready() -> void:
    hp = max_hp
    add_to_group("enemies")
    _pick_new_direction()

func _physics_process(delta: float) -> void:
    _cooldown = max(0.0, _cooldown - delta)
    var player := get_tree().get_first_node_in_group("player")
    if player and global_position.distance_to(player.global_position) <= aggro_range:
        _chase(player)
    else:
        _wander(delta)
    move_and_slide()
    _keep_out_of_safe_zones()

func _keep_out_of_safe_zones() -> void:
    # Enemies can't enter a regen zone — they're held at the edge.
    for zone in get_tree().get_nodes_in_group("safe_zones"):
        var away: Vector2 = global_position - zone.global_position
        var min_r: float = zone.zone_radius + 22.0
        if away.length() < min_r:
            if away.length() < 0.01:
                away = Vector2.RIGHT
            global_position = zone.global_position + away.normalized() * min_r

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
    modulate = Color(1.0, 0.4, 0.4)
    create_tween().tween_property(self, "modulate", Color(1, 1, 1), 0.2)
    if hp <= 0:
        die()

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
