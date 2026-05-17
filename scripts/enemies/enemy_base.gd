class_name EnemyBase
extends Area2D

const MovementLibrary := preload("res://scripts/enemies/movement_library.gd")
const DESPAWN_BOUNDS := Rect2(Vector2(-96, -160), Vector2(912, 1632))
const BULLET_RADIUS := 10.0
const PLAYER_RADIUS := 24.0

@export var max_hp := 2
@export var move_speed := 160.0
@export var contact_damage := 1
@export var xp_value := 10
@export var collision_radius := 18.0

var hp := 0
var age := 0.0
var movement_kind := "line_basic"
var side := 1.0
var xp_pickup_scene: PackedScene
var is_wave_configured := false

func _ready() -> void:
    hp = max_hp

func configure_from_wave(
    enemy_id: String,
    preset: Dictionary,
    pickup_scene: PackedScene,
    spawn_position: Vector2,
    spawn_side: float
) -> void:
    movement_kind = enemy_id
    move_speed = float(preset.get("move_speed", move_speed))
    max_hp = int(preset.get("max_hp", max_hp))
    xp_value = int(preset.get("xp_value", xp_value))
    xp_pickup_scene = pickup_scene
    side = spawn_side
    global_position = spawn_position
    hp = max_hp
    is_wave_configured = true

func _process(delta: float) -> void:
    age += delta
    var player := _get_player()
    var player_position := Vector2.ZERO
    if player != null:
        player_position = player.global_position

    global_position += MovementLibrary.get_velocity(
        movement_kind,
        global_position,
        age,
        move_speed,
        player_position,
        side
    ) * delta

    _check_bullet_hits()
    _check_player_contact(player)

    if not DESPAWN_BOUNDS.has_point(global_position):
        queue_free()

func take_damage(amount: int) -> void:
    hp -= amount
    if hp > 0:
        return
    _drop_xp()
    queue_free()

func _check_bullet_hits() -> void:
    var current_scene := get_tree().current_scene
    if current_scene == null:
        return

    for child in current_scene.get_children():
        if not (child is Area2D):
            continue
        if not String(child.name).begins_with("PlayerBullet"):
            continue
        if child.has_method("has_hit_target") and child.has_hit_target(self):
            continue
        if child.global_position.distance_to(global_position) > collision_radius + BULLET_RADIUS:
            continue
        var keep_bullet_alive := false
        if child.has_method("consume_hit"):
            keep_bullet_alive = child.consume_hit(self, current_scene)
        if not keep_bullet_alive:
            child.queue_free()
        take_damage(1)
        return

func _check_player_contact(player: Node2D) -> void:
    if player == null:
        return
    if player.global_position.distance_to(global_position) > collision_radius + PLAYER_RADIUS:
        return
    if player.has_method("take_hit"):
        player.take_hit()
    queue_free()

func _drop_xp() -> void:
    if xp_pickup_scene == null:
        return
    var pickup := xp_pickup_scene.instantiate()
    pickup.global_position = global_position
    pickup.set("xp_value", xp_value)
    get_tree().current_scene.add_child(pickup)

func _get_player() -> Node2D:
    var current_scene := get_tree().current_scene
    if current_scene == null:
        return null
    return current_scene.get_node_or_null("Player")
