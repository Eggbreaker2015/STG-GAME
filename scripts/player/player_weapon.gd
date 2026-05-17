extends Node2D

@export var fire_interval := 0.12
@export var bullet_scene: PackedScene

@onready var muzzle: Marker2D = $Muzzle

var cooldown := 0.0
var current_fire_interval := 0.12
var current_bullet_speed := 1350.0
var current_bullet_count := 1
var current_spread := 0.0
var current_pierce := 0
var current_ricochet := 0

func _ready() -> void:
    refresh_from_build()

func _process(delta: float) -> void:
    cooldown -= delta
    if cooldown > 0.0:
        return
    refresh_from_build()
    cooldown = current_fire_interval
    fire()

func fire() -> void:
    if bullet_scene == null:
        return

    var current_scene := get_tree().current_scene
    if current_scene == null:
        return

    var start_position := global_position
    if muzzle != null:
        start_position = muzzle.global_position

    for index in current_bullet_count:
        var bullet = bullet_scene.instantiate()
        bullet.global_position = start_position
        bullet.direction = Vector2.UP.rotated(_get_shot_angle(index))
        bullet.speed = current_bullet_speed
        bullet.remaining_pierce = current_pierce
        bullet.remaining_ricochet = current_ricochet
        current_scene.add_child(bullet)

func refresh_from_build() -> void:
    var build := _get_build()
    current_fire_interval = fire_interval
    current_bullet_speed = 1350.0
    current_bullet_count = 1
    current_spread = 0.0
    current_pierce = 0
    current_ricochet = 0

    if build == null:
        return

    current_fire_interval = max(
        0.05,
        fire_interval
        - 0.01 * build.get_upgrade_stack("rapid_reload")
        - 0.01 * build.get_upgrade_stack("overclock")
        - 0.015 * build.get_upgrade_stack("multi_strike")
    )
    current_bullet_speed += 70.0 * build.get_upgrade_stack("heavy_rounds")
    current_bullet_speed += 110.0 * build.get_upgrade_stack("astral_forge")
    current_bullet_count += build.get_upgrade_stack("split_blade")
    current_bullet_count += build.get_upgrade_stack("multi_strike")
    current_bullet_count += build.get_upgrade_stack("twin_barrel")
    current_bullet_count += build.get_upgrade_stack("co_resonance")
    current_bullet_count += build.get_upgrade_stack("astral_forge")
    current_spread = deg_to_rad(8.0 + 4.0 * build.get_upgrade_stack("wide_arc") + 2.0 * build.get_upgrade_stack("split_blade"))
    current_pierce = (
        build.get_upgrade_stack("pierce_rounds")
        + build.get_upgrade_stack("co_resonance")
        + build.get_upgrade_stack("astral_forge")
    )
    current_ricochet = build.get_upgrade_stack("ricochet_rounds")

func _get_shot_angle(index: int) -> float:
    if current_bullet_count <= 1:
        return 0.0
    var center_offset := float(current_bullet_count - 1) * 0.5
    return (float(index) - center_offset) * current_spread

func _get_build() -> Node:
    return get_parent().get_node_or_null("PlayerBuild")
