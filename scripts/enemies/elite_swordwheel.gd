extends "res://scripts/enemies/enemy_base.gd"

const ENTRY_Y := 240.0

func _ready() -> void:
    max_hp = 14
    move_speed = 210.0
    xp_value = 55
    collision_radius = 24.0
    fire_interval = 1.0
    bullet_speed = 340.0
    fire_cooldown = 0.3
    sync_collision_radius_to_visuals()
    hp = max_hp

func _process(delta: float) -> void:
    age += delta
    var player := _get_player()
    var velocity := Vector2.DOWN * move_speed
    if global_position.y >= ENTRY_Y:
        velocity = Vector2(cos(age * 2.8), 0.25 + sin(age * 4.2) * 0.18).normalized() * move_speed

    global_position += velocity * delta
    _check_bullet_hits()
    _check_player_contact(player)
    _update_fire(player, delta)

    if not DESPAWN_BOUNDS.has_point(global_position):
        queue_free()
