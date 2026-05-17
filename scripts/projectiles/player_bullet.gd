extends Area2D

@export var cull_bounds := Rect2(Vector2(-64, -64), Vector2(848, 1408))

var direction := Vector2.UP
var speed := 1350.0
var remaining_pierce := 0
var remaining_ricochet := 0

func _process(delta: float) -> void:
    global_position += direction * speed * delta
    if not cull_bounds.has_point(global_position):
        queue_free()
