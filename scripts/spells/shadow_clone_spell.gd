extends Node2D

var volley_cooldown := 0.0

func _process(delta: float) -> void:
    volley_cooldown -= delta
    queue_redraw()

    if volley_cooldown > 0.0:
        return
    volley_cooldown = max(
        0.3,
        1.0
        - 0.12 * _get_build_stack("echo_trigger")
        - 0.16 * _get_build_stack("shadow_sync")
    )
    _fire_clone_volley()

func _draw() -> void:
    for offset in _get_clone_offsets():
        draw_circle(offset, 16.0, Color(0.35, 0.2, 0.48, 0.35))
        draw_rect(Rect2(offset + Vector2(-8, -20), Vector2(16, 36)), Color(0.6, 0.48, 0.74, 0.28), true)

func _fire_clone_volley() -> void:
    var weapon := get_parent().get_node_or_null("Weapon")
    if weapon == null:
        return
    var bullet_scene: PackedScene = weapon.get("bullet_scene")
    if bullet_scene == null:
        return

    var current_scene := get_tree().current_scene
    if current_scene == null:
        return

    var bullet_speed := 1350.0 + 80.0 * _get_build_stack("mirror_arsenal") + 120.0 * _get_build_stack("shadow_sync")
    for offset in _get_clone_offsets():
        var bullet = bullet_scene.instantiate()
        bullet.global_position = global_position + offset
        bullet.direction = Vector2.UP
        bullet.speed = bullet_speed
        bullet.remaining_pierce = 0
        bullet.remaining_ricochet = 0
        current_scene.add_child(bullet)

func _get_clone_offsets() -> Array[Vector2]:
    var offsets: Array[Vector2] = [Vector2(-42, -8), Vector2(42, -8)]
    if _get_build_stack("mirror_arsenal") > 0:
        offsets.append(Vector2(0, -48))
    if _get_build_stack("shadow_sync") > 0:
        offsets.append(Vector2(-18, -56))
        offsets.append(Vector2(18, -56))
    return offsets

func _get_build() -> Node:
    return get_parent().get_node_or_null("PlayerBuild")

func _get_build_stack(id: String) -> int:
    var build := _get_build()
    if build == null:
        return 0
    return build.get_upgrade_stack(id)
