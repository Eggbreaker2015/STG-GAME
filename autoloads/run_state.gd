extends Node

var max_hp := 4
var hp := 4
var xp := 0
var level := 0
var selected_upgrades: Array[String] = []
var phase := "normal"
var run_time := 0.0
var result := "running"

func reset_run() -> void:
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
