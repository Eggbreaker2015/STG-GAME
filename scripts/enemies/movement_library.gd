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
        "side_dive":
            var dive_direction := Vector2(side * 0.35, 1.0).normalized()
            if player_position != Vector2.ZERO:
                var target_direction := (player_position - position).normalized()
                dive_direction = dive_direction.lerp(target_direction, min(age * 0.8, 0.7)).normalized()
            return dive_direction * move_speed
        "turret_medium":
            return Vector2.DOWN * move_speed * 0.55
        _:
            return Vector2.DOWN * move_speed
