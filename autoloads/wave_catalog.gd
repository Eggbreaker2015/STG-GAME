extends Node

const MVP_TIMELINE := [
    {"time": 0.0, "kind": "normal_wave", "enemy": "line_basic", "count": 6},
    {"time": 18.0, "kind": "normal_wave", "enemy": "side_dive", "count": 4},
    {"time": 42.0, "kind": "normal_wave", "enemy": "turret_medium", "count": 2},
    {"time": 72.0, "kind": "normal_wave", "enemy": "line_basic", "count": 8},
    {"time": 102.0, "kind": "normal_wave", "enemy": "side_dive", "count": 6},
    {"time": 132.0, "kind": "normal_wave", "enemy": "turret_medium", "count": 3},
    {"time": 170.0, "kind": "elite_prep"},
    {"time": 205.0, "kind": "normal_wave", "enemy": "side_dive", "count": 7},
    {"time": 238.0, "kind": "normal_wave", "enemy": "turret_medium", "count": 4},
    {"time": 285.0, "kind": "boss_prep"},
    {"time": 340.0, "kind": "normal_wave", "enemy": "line_basic", "count": 10},
    {"time": 372.0, "kind": "normal_wave", "enemy": "side_dive", "count": 8},
    {"time": 404.0, "kind": "normal_wave", "enemy": "turret_medium", "count": 4},
    {"time": 442.0, "kind": "elite_prep"},
    {"time": 475.0, "kind": "normal_wave", "enemy": "side_dive", "count": 10},
    {"time": 510.0, "kind": "normal_wave", "enemy": "turret_medium", "count": 5},
    {"time": 548.0, "kind": "normal_wave", "enemy": "line_basic", "count": 12},
    {"time": 585.0, "kind": "normal_wave", "enemy": "side_dive", "count": 10},
    {"time": 620.0, "kind": "normal_wave", "enemy": "turret_medium", "count": 6},
    {"time": 660.0, "kind": "elite_prep"},
    {"time": 698.0, "kind": "normal_wave", "enemy": "line_basic", "count": 14},
    {"time": 735.0, "kind": "normal_wave", "enemy": "side_dive", "count": 12},
    {"time": 770.0, "kind": "normal_wave", "enemy": "turret_medium", "count": 6},
    {"time": 810.0, "kind": "final_boss_prep"}
]

func get_mvp_timeline() -> Array:
    return MVP_TIMELINE.duplicate(true)
