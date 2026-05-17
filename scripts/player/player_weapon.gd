extends Node2D

@export var fire_interval := 0.12
@export var bullet_scene: PackedScene

var cooldown := 0.0

func _process(delta: float) -> void:
    cooldown -= delta
    if cooldown > 0.0:
        return
    cooldown = fire_interval
    fire()

func fire() -> void:
    if bullet_scene == null:
        return
    var bullet = bullet_scene.instantiate()
    bullet.global_position = global_position
    bullet.direction = Vector2.UP
    get_tree().current_scene.add_child(bullet)
