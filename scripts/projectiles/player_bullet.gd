extends Area2D

@export var speed := 1400.0
@export var cull_bounds := Rect2(Vector2(-64, -64), Vector2(848, 1408))

var direction := Vector2.UP

func _process(delta: float) -> void:
    global_position += direction.normalized() * speed * delta
    if not cull_bounds.has_point(global_position):
        queue_free()
