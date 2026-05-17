extends "res://scripts/enemies/enemy_base.gd"

const ANCHOR_POINT := Vector2(360, 190)

func _ready() -> void:
    max_hp = 90
    move_speed = 250.0
    xp_value = 0
    collision_radius = 60.0
    fire_interval = 0.42
    bullet_speed = 470.0
    fire_cooldown = 0.1
    sync_collision_radius_to_visuals()
    hp = max_hp

func _process(delta: float) -> void:
    age += delta
    var player := _get_player()
    var target_point := ANCHOR_POINT + Vector2(sin(age * 1.15) * 210.0, cos(age * 2.4) * 64.0)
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
    if current_scene != null and current_scene.has_method("on_final_boss_defeated"):
        current_scene.on_final_boss_defeated()
