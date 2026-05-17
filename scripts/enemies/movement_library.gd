extends RefCounted

static func get_velocity(
    movement_kind: String,
    position: Vector2,
    age: float,
    move_speed: float,
    player_position: Vector2,
    side: float
) -> Vector2:
    match movement_kind:
        "dive":
            var dive_target := Vector2(side * 0.52, 1.0).normalized()
            if player_position != Vector2.ZERO:
                dive_target = dive_target.lerp((player_position - position).normalized(), min(age * 1.35, 0.82)).normalized()
            return dive_target * move_speed
        "hover_fire":
            var hover_anchor_y: float = 310.0 + sin(age * 1.1) * 24.0
            var vertical: float = clamp((hover_anchor_y - position.y) / 160.0, -0.45, 0.7)
            var lateral: float = side * 0.5 + sin(age * 2.3 + position.x * 0.01) * 0.35
            return Vector2(lateral, vertical + 0.25).normalized() * move_speed
        "side_dive":
            var dive_direction := Vector2(side * 0.35, 1.0).normalized()
            if player_position != Vector2.ZERO:
                var target_direction := (player_position - position).normalized()
                dive_direction = dive_direction.lerp(target_direction, min(age * 0.8, 0.7)).normalized()
            return dive_direction * move_speed
        "turret_drift":
            var drift: float = side * (0.45 + 0.15 * sin(age * 1.8))
            var descent: float = 0.48 + 0.08 * cos(age * 1.4)
            return Vector2(drift, descent).normalized() * move_speed
        "turret_medium":
            return Vector2.DOWN * move_speed * 0.55
        _:
            return Vector2.DOWN * move_speed
