extends Node2D

var orbit_angle := 0.0
var pulse_cooldown := 0.0

func _process(delta: float) -> void:
    orbit_angle -= delta * 1.5
    pulse_cooldown -= delta
    queue_redraw()

    if pulse_cooldown > 0.0:
        return
    pulse_cooldown = 0.2
    _pulse_damage(30.0 + 8.0 * _get_build_stack("frostbite_seal"))

func _draw() -> void:
    for seal_position in _get_seal_positions():
        draw_circle(seal_position, 10.0, Color(0.62, 0.88, 1.0, 0.95))
        draw_circle(seal_position, 20.0, Color(0.38, 0.72, 1.0, 0.2))

func _get_seal_positions() -> Array[Vector2]:
    var seal_count := 1 + _get_build_stack("frostbite_seal")
    var radius := 84.0
    var positions: Array[Vector2] = []
    for index in seal_count:
        var angle := orbit_angle + TAU * float(index) / float(seal_count)
        positions.append(Vector2.UP.rotated(angle) * radius)
    return positions

func _pulse_damage(hit_radius: float) -> void:
    var seal_positions := _get_seal_positions()
    for target in _get_damageables():
        for seal_position in seal_positions:
            if target.global_position.distance_to(global_position + seal_position) > hit_radius:
                continue
            target.take_damage(1)
            break

func _get_damageables() -> Array[Node2D]:
    var current_scene := get_tree().current_scene
    var damageables: Array[Node2D] = []
    if current_scene == null:
        return damageables
    for child in current_scene.get_children():
        if child is Node2D and child.has_method("take_damage"):
            damageables.append(child)
    return damageables

func _get_build() -> Node:
    return get_parent().get_node_or_null("PlayerBuild")

func _get_build_stack(id: String) -> int:
    var build := _get_build()
    if build == null:
        return 0
    return build.get_upgrade_stack(id)
