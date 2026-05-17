extends RefCounted

var tree: SceneTree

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

    var game_root_scene := load("res://scenes/game/game_root.tscn")
    if game_root_scene == null:
        failures.append("game root scene missing")
        return failures

    var game_root: Node2D = game_root_scene.instantiate()
    tree.root.add_child(game_root)
    tree.current_scene = game_root
    await tree.process_frame

    var runtime_player: Area2D = game_root.get_node("Player")
    var player_build: Node = runtime_player.get_node_or_null("PlayerBuild")
    if player_build == null:
        failures.append("player build missing from runtime player")
    elif not player_build.has_method("get_stack"):
        failures.append("player build missing required get_stack api")
    elif player_build.get_stack("split_blade") != 0:
        failures.append("player build get_stack api returned unexpected default value")

    if not game_root.has_method("apply_player_drag_target"):
        failures.append("game root does not drive player drag target")
    else:
        game_root.apply_player_drag_target(Vector2(9999, -9999))
        await tree.process_frame
        if runtime_player.position.x > 720 or runtime_player.position.y < 0:
            failures.append("runtime player drag target was not clamped")

    var weapon: Node2D = runtime_player.get_node("Weapon")
    weapon.fire()
    await tree.process_frame

    var bullet: Area2D = game_root.get_node_or_null("PlayerBullet")
    if bullet == null:
        failures.append("player weapon did not spawn bullet into game root")
    else:
        bullet.global_position = Vector2(360, -200)
        await tree.process_frame
        if is_instance_valid(bullet) and bullet.get_parent() != null:
            failures.append("player bullet was not reclaimed after leaving the screen")

    game_root.queue_free()
    await tree.process_frame

    return failures
