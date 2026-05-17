extends Node2D

var orbit_angle := 0.0
var hit_cooldown := 0.0

func _process(delta: float) -> void:
    orbit_angle += delta * 2.4
    hit_cooldown -= delta
    queue_redraw()

    if hit_cooldown > 0.0:
        return
    hit_cooldown = max(0.08, 0.14 - 0.02 * _get_build_stack("phoenix_aegis"))
    _damage_near_orbs(24.0 + 6.0 * _get_build_stack("phoenix_aegis"))

func _draw() -> void:
    for orb_position in _get_orb_positions():
        draw_circle(orb_position, 12.0, Color(1.0, 0.56, 0.18, 0.9))
        draw_circle(orb_position, 18.0, Color(1.0, 0.35, 0.08, 0.25))

func _get_orb_positions() -> Array[Vector2]:
    var build := _get_build()
    var forge_bonus := 0
    if build != null:
        forge_bonus = build.get_upgrade_stack("talisman_forge")

    var orb_count := 1 + forge_bonus + _get_build_stack("phoenix_aegis")
    var radius := 58.0 + 10.0 * forge_bonus
    var positions: Array[Vector2] = []
    for index in orb_count:
        var angle := orbit_angle + TAU * float(index) / float(orb_count)
        positions.append(Vector2.RIGHT.rotated(angle) * radius)
    return positions

func _damage_near_orbs(hit_radius: float) -> void:
    var orb_positions := _get_orb_positions()
    for target in _get_damageables():
        for orb_position in orb_positions:
            if target.global_position.distance_to(global_position + orb_position) > hit_radius:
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
