extends Node2D

const HIT_RANGE := 360.0
const CHAIN_RANGE := 140.0

var cooldown := 0.8
var flash_left := 0.0
var flash_points: Array[Vector2] = []

func _process(delta: float) -> void:
    cooldown -= delta
    flash_left = max(flash_left - delta, 0.0)
    if flash_left > 0.0:
        queue_redraw()

    var build := _get_build()
    if build == null or not build.has_upgrade("thunder_call"):
        return
    if cooldown > 0.0:
        return

    cooldown = max(
        0.25,
        1.3
        - 0.16 * build.get_upgrade_stack("storm_drum")
        - 0.1 * build.get_upgrade_stack("overclock")
        - 0.18 * build.get_upgrade_stack("thunder_echo")
    )

    var targets := _collect_chain_targets(1 + build.get_upgrade_stack("chain_voltage") + build.get_upgrade_stack("thunder_echo"))
    if targets.is_empty():
        return

    flash_points.clear()
    flash_points.append(Vector2.ZERO)
    for target in targets:
        flash_points.append(to_local(target.global_position))
        target.take_damage(1 + build.get_upgrade_stack("thunder_echo"))
    flash_left = 0.12
    queue_redraw()

func _draw() -> void:
    if flash_left <= 0.0 or flash_points.size() < 2:
        return
    for index in range(flash_points.size() - 1):
        draw_line(flash_points[index], flash_points[index + 1], Color(0.7, 0.92, 1.0, 0.9), 4.0)
    draw_circle(Vector2.ZERO, 8.0, Color(0.92, 1.0, 1.0, 0.85))

func _collect_chain_targets(extra_targets: int) -> Array[Node2D]:
    var damageables := _get_damageables()
    if damageables.is_empty():
        return []

    var targets: Array[Node2D] = []
    var anchor := global_position
    var first_target := _find_nearest_damageable(anchor, damageables, HIT_RANGE, targets)
    if first_target == null:
        return targets

    targets.append(first_target)
    anchor = first_target.global_position

    for _index in extra_targets:
        var chained_target := _find_nearest_damageable(anchor, damageables, CHAIN_RANGE, targets)
        if chained_target == null:
            break
        targets.append(chained_target)
        anchor = chained_target.global_position
    return targets

func _find_nearest_damageable(origin: Vector2, damageables: Array[Node2D], max_range: float, excluded: Array[Node2D]) -> Node2D:
    var best_target: Node2D
    var best_distance := max_range
    for damageable in damageables:
        if excluded.has(damageable):
            continue
        var distance := origin.distance_to(damageable.global_position)
        if distance > best_distance:
            continue
        best_distance = distance
        best_target = damageable
    return best_target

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
