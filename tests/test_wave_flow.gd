extends RefCounted

var tree: SceneTree

func run() -> Array[String]:
    var failures: Array[String] = []
    var wave_catalog := tree.root.get_node_or_null("WaveCatalog")
    if wave_catalog == null or not wave_catalog.has_method("get_mvp_timeline"):
        failures.append("wave catalog missing MVP timeline")

    var pickup_scene := load("res://scenes/pickups/xp_pickup.tscn")
    if pickup_scene == null:
        failures.append("xp pickup scene missing")
        return failures

    var game_root_scene := load("res://scenes/game/game_root.tscn")
    if game_root_scene == null:
        failures.append("game root scene missing")
        return failures

    var game_root: Node2D = game_root_scene.instantiate()
    tree.root.add_child(game_root)
    tree.current_scene = game_root
    await tree.process_frame
    await tree.process_frame

    var spawn_director := game_root.get_node_or_null("SpawnDirector")
    if spawn_director == null:
        failures.append("spawn director missing from runtime game root")

    var spawned_enemy := game_root.get_node_or_null("EnemyBase")
    if spawned_enemy == null:
        failures.append("opening wave did not spawn an enemy")
    elif spawned_enemy.get("is_wave_configured") != true:
        failures.append("spawned enemy was not configured through wave setup")

    game_root.queue_free()
    await tree.process_frame

    return failures
