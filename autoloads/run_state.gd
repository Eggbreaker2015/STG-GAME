extends Node

const BASE_MAX_HP := 4

var max_hp := BASE_MAX_HP
var hp := BASE_MAX_HP
var xp := 0
var level := 0
var selected_upgrades: Array[String] = []
var phase := "normal"
var run_time := 0.0
var result := "running"

func reset_run() -> void:
    max_hp = BASE_MAX_HP
    hp = max_hp
    xp = 0
    level = 0
    selected_upgrades.clear()
    phase = "normal"
    run_time = 0.0
    result = "running"

func register_upgrade(id: String) -> void:
    if not selected_upgrades.has(id):
        selected_upgrades.append(id)

func allows_normal_wave_spawns() -> bool:
    return phase == "normal"
