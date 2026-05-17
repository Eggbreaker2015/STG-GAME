extends "res://scripts/enemies/enemy_base.gd"

const ANCHOR_POINT := Vector2(360, 280)

func _ready() -> void:
    max_hp = 12
    move_speed = 185.0
    xp_value = 55
    collision_radius = 22.0
    fire_interval = 0.85
    bullet_speed = 380.0
    fire_cooldown = 0.2
    sync_collision_radius_to_visuals()
    hp = max_hp

func _process(delta: float) -> void:
    age += delta
    var player := _get_player()
    var target_point := ANCHOR_POINT + Vector2(sin(age * 1.7) * 190.0, cos(age * 2.1) * 55.0)
    var velocity := (target_point - global_position).normalized() * move_speed
    if global_position.y < 180.0:
        velocity = Vector2.DOWN * move_speed
    elif player != null:
        var player_vector := (player.global_position - global_position).normalized() * move_speed
        velocity = velocity.lerp(player_vector, 0.18)

    global_position += velocity * delta
    _check_bullet_hits()
    _check_player_contact(player)
    _update_fire(player, delta)

    if not DESPAWN_BOUNDS.has_point(global_position):
        queue_free()
