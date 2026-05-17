extends Area2D

@export var speed := 1400.0

var direction := Vector2.UP

func _process(delta: float) -> void:
    global_position += direction.normalized() * speed * delta
