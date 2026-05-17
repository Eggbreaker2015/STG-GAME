extends "res://scripts/enemies/enemy_base.gd"

const ANCHOR_POINT := Vector2(360, 220)

func _ready() -> void:
    max_hp = 60
    move_speed = 220.0
    xp_value = 0
    collision_radius = 54.0
    fire_interval = 0.55
    bullet_speed = 430.0
    fire_cooldown = 0.15
    sync_collision_radius_to_visuals()
    hp = max_hp

func _process(delta: float) -> void:
    age += delta
    var player := _get_player()
    var target_point := ANCHOR_POINT + Vector2(sin(age * 0.9) * 180.0, cos(age * 1.8) * 36.0)
    global_position = global_position.move_toward(target_point, move_speed * delta)
    _check_bullet_hits()
    _check_player_contact(player)
    _update_fire(player, delta)

func take_damage(amount: int) -> void:
    hp -= amount
    if hp > 0:
        return

    var current_scene := get_tree().current_scene
    queue_free()
    if current_scene != null and current_scene.has_method("on_stage_boss_defeated"):
        current_scene.on_stage_boss_defeated()
