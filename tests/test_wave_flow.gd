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
