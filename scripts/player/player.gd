extends Area2D

@export var move_speed := 900.0
@export var invuln_seconds := 0.5

var drag_target := Vector2.ZERO
var invuln_left := 0.0

func _ready() -> void:
    drag_target = global_position

func _process(delta: float) -> void:
    invuln_left = max(invuln_left - delta, 0.0)
    global_position = global_position.move_toward(drag_target, move_speed * delta)

func apply_drag_target(target: Vector2, bounds: Rect2) -> void:
    drag_target = target.clamp(bounds.position, bounds.end)
    global_position = drag_target

func can_take_hit() -> bool:
    return invuln_left <= 0.0

func take_hit() -> void:
    if not can_take_hit():
        return
    var run_state := get_node_or_null("/root/RunState")
    if run_state != null:
        run_state.hp -= 1
    invuln_left = invuln_seconds
