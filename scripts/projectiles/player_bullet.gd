extends Area2D

@export var cull_bounds := Rect2(Vector2(-64, -64), Vector2(848, 1408))

var direction := Vector2.UP
var speed := 1350.0
var remaining_pierce := 0
var remaining_ricochet := 0
var hit_target_ids := {}

func _process(delta: float) -> void:
    global_position += direction * speed * delta
    if not cull_bounds.has_point(global_position):
        queue_free()

func has_hit_target(target: Node) -> bool:
    return hit_target_ids.has(target.get_instance_id())

func consume_hit(target: Node2D, current_scene: Node) -> bool:
    hit_target_ids[target.get_instance_id()] = true

    if remaining_pierce > 0:
        remaining_pierce -= 1
        global_position += _get_safe_direction() * 28.0
        return true

    if remaining_ricochet > 0:
        remaining_ricochet -= 1
        var next_target := _find_ricochet_target(target, current_scene)
        if next_target != null:
            direction = (next_target.global_position - global_position).normalized()
        else:
            direction = Vector2(-_get_safe_direction().x, _get_safe_direction().y).normalized()
        global_position += _get_safe_direction() * 28.0
        return true

    return false

func _find_ricochet_target(target: Node2D, current_scene: Node) -> Node2D:
    if current_scene == null:
        return null

    var best_target: Node2D
    var best_distance := INF
    for child in current_scene.get_children():
        if child == target:
            continue
        if not (child is Node2D) or not child.has_method("take_damage"):
            continue
        if has_hit_target(child):
            continue
        var distance := global_position.distance_to(child.global_position)
        if distance >= best_distance:
            continue
        best_distance = distance
        best_target = child
    return best_target

func _get_safe_direction() -> Vector2:
    if direction == Vector2.ZERO:
        return Vector2.UP
    return direction.normalized()
