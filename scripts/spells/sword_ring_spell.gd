extends Node2D

var orbit_angle := 0.0
var hit_cooldown := 0.0

func _process(delta: float) -> void:
    orbit_angle += delta * 1.8
    hit_cooldown -= delta
    queue_redraw()

    if hit_cooldown > 0.0:
        return
    hit_cooldown = 0.1
    _damage_near_ring(20.0)

func _draw() -> void:
    var ring_radius := _get_ring_radius()
    draw_arc(Vector2.ZERO, ring_radius, 0.0, TAU, 48, Color(0.9, 0.95, 1.0, 0.22), 3.0)
    for sword_position in _get_sword_positions():
        draw_line(sword_position, sword_position.normalized() * (ring_radius + 18.0), Color(0.96, 0.98, 1.0, 0.95), 5.0)
    draw_circle(Vector2.ZERO, 14.0, Color(0.86, 0.92, 1.0, 0.25))

func _get_sword_positions() -> Array[Vector2]:
    var sword_count := 4 + 2 * _get_build_stack("ring_forge")
    var radius := _get_ring_radius()
    var positions: Array[Vector2] = []
    for index in sword_count:
        var angle := orbit_angle + TAU * float(index) / float(sword_count)
        positions.append(Vector2.RIGHT.rotated(angle) * radius)
    return positions

func _get_ring_radius() -> float:
    return 90.0 + 10.0 * _get_build_stack("ring_forge")

func _damage_near_ring(hit_radius: float) -> void:
    var sword_positions := _get_sword_positions()
    for target in _get_damageables():
        for sword_position in sword_positions:
            if target.global_position.distance_to(global_position + sword_position) > hit_radius:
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
