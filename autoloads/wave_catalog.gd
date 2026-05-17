extends Node

const MVP_TIMELINE := [
    {"time": 0.0, "kind": "normal_wave", "enemy": "line_basic", "count": 6},
    {"time": 18.0, "kind": "normal_wave", "enemy": "side_dive", "count": 4},
    {"time": 42.0, "kind": "normal_wave", "enemy": "turret_medium", "count": 2},
    {"time": 150.0, "kind": "elite_prep"},
    {"time": 240.0, "kind": "boss_prep"}
]

func get_mvp_timeline() -> Array:
    return MVP_TIMELINE.duplicate(true)
