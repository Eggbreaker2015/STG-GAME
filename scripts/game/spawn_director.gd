extends Node

const ENEMY_SCENE := preload("res://scenes/enemies/enemy_base.tscn")
const XP_PICKUP_SCENE := preload("res://scenes/pickups/xp_pickup.tscn")
const ENEMY_PRESETS := {
    "line_basic": {"move_speed": 170.0, "max_hp": 2, "xp_value": 10},
    "dive": {"move_speed": 245.0, "max_hp": 3, "xp_value": 14},
    "hover_fire": {"move_speed": 155.0, "max_hp": 4, "xp_value": 18, "fire_interval": 1.1, "bullet_speed": 340.0},
    "side_dive": {"move_speed": 230.0, "max_hp": 2, "xp_value": 12},
    "turret_drift": {"move_speed": 125.0, "max_hp": 5, "xp_value": 22, "fire_interval": 1.0, "bullet_speed": 370.0},
    "turret_medium": {"move_speed": 115.0, "max_hp": 4, "xp_value": 20, "fire_interval": 1.2, "bullet_speed": 360.0}
}

var timeline: Array = []
var elapsed := 0.0
var next_event_index := 0

func _ready() -> void:
    var wave_catalog := get_node_or_null("/root/WaveCatalog")
    if wave_catalog != null and wave_catalog.has_method("get_mvp_timeline"):
        timeline = wave_catalog.get_mvp_timeline()

func _process(delta: float) -> void:
    var run_state := get_node_or_null("/root/RunState")
    if run_state != null and run_state.has_method("allows_normal_wave_spawns"):
        if not run_state.allows_normal_wave_spawns():
            return

    elapsed += delta
    while next_event_index < timeline.size():
        var entry: Dictionary = timeline[next_event_index]
        if float(entry.get("time", INF)) > elapsed:
            return
        _run_entry(entry)
        next_event_index += 1

func _run_entry(entry: Dictionary) -> void:
    if String(entry.get("kind", "")) != "normal_wave":
        return
    _spawn_wave(String(entry.get("enemy", "")), int(entry.get("count", 0)))

func _spawn_wave(enemy_id: String, count: int) -> void:
    if count <= 0:
        return

    for index in count:
        var enemy = ENEMY_SCENE.instantiate()
        if enemy == null or not enemy.has_method("configure_from_wave"):
            continue
        _configure_enemy(enemy, enemy_id, index, count)
        get_tree().current_scene.add_child(enemy)

func _configure_enemy(enemy, enemy_id: String, index: int, count: int) -> void:
    var preset: Dictionary = ENEMY_PRESETS.get(enemy_id, ENEMY_PRESETS["line_basic"])
    var spawn_side := 1.0
    var spawn_position := Vector2.ZERO

    match enemy_id:
        "side_dive":
            var from_left := index % 2 == 0
            spawn_side = 1.0 if from_left else -1.0
            spawn_position = Vector2(80.0 if from_left else 640.0, -80.0 - 36.0 * index)
        "dive":
            var dive_from_left := index % 2 == 0
            spawn_side = 1.0 if dive_from_left else -1.0
            spawn_position = Vector2(120.0 if dive_from_left else 600.0, -28.0 - 16.0 * index)
        "hover_fire":
            spawn_side = 1.0 if index % 2 == 0 else -1.0
            spawn_position = Vector2(170.0 + 96.0 * index, -40.0 - 14.0 * index)
        "turret_medium":
            spawn_side = 1.0 if index % 2 == 0 else -1.0
            spawn_position = Vector2(260.0 + 200.0 * index, -100.0)
        "turret_drift":
            spawn_side = 1.0 if index % 2 == 0 else -1.0
            spawn_position = Vector2(200.0 + 110.0 * index, -44.0 - 18.0 * index)
        _:
            spawn_side = -1.0 if index < count / 2 else 1.0
            var lane_positions: Array[float] = [120.0, 220.0, 320.0, 360.0, 460.0, 560.0]
            var lane_x: float = lane_positions[min(index, lane_positions.size() - 1)]
            spawn_position = Vector2(lane_x, -72.0 - 24.0 * index)

    enemy.configure_from_wave(enemy_id, preset, XP_PICKUP_SCENE, spawn_position, spawn_side)
