extends RefCounted

func run() -> Array[String]:
    var failures: Array[String] = []
    var player_scene := load("res://scenes/player/player.tscn")
    if player_scene == null:
        failures.append("player scene missing")
        return failures

    var player = player_scene.instantiate()
    player.position = Vector2(360, 1100)
    player.apply_drag_target(Vector2(9999, -9999), Rect2(Vector2.ZERO, Vector2(720, 1280)))
    if player.position.x > 720 or player.position.y < 0:
        failures.append("player did not clamp to screen bounds")
    player.free()

    return failures
