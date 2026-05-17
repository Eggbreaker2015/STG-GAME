extends Control

@onready var hp_label: Label = $MarginContainer/VBoxContainer/HpLabel
@onready var xp_label: Label = $MarginContainer/VBoxContainer/XpLabel
@onready var timer_label: Label = $MarginContainer/VBoxContainer/TimerLabel
@onready var level_label: Label = $MarginContainer/VBoxContainer/LevelLabel
@onready var phase_label: Label = $MarginContainer/VBoxContainer/PhaseLabel
@onready var node_label: Label = $MarginContainer/VBoxContainer/NodeLabel

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    _refresh()

func _process(_delta: float) -> void:
    _refresh()

func _refresh() -> void:
    var run_state: Node = get_node_or_null("/root/RunState")
    if run_state == null:
        hp_label.text = "HP --"
        xp_label.text = "XP --"
        timer_label.text = "Time --:--"
        level_label.text = "Level --"
        phase_label.text = "Phase --"
        node_label.text = "Node --"
        return

    hp_label.text = "HP %d/%d" % [run_state.hp, run_state.max_hp]
    xp_label.text = "XP %d" % run_state.xp
    timer_label.text = "Time %s" % _format_time(float(run_state.run_time))
    level_label.text = "Level %d" % run_state.level
    phase_label.text = "Phase %s" % run_state.phase.capitalize()
    node_label.text = "Node %s" % _format_node_state(String(run_state.phase))

func _format_time(total_seconds: float) -> String:
    var seconds: int = max(int(total_seconds), 0)
    return "%02d:%02d" % [seconds / 60, seconds % 60]

func _format_node_state(phase: String) -> String:
    match phase:
        "elite_prep", "elite":
            return "Elite"
        "boss_prep", "boss", "boss_reward":
            return "Stage Boss"
        "final_boss_prep", "final_boss":
            return "Final Boss"
        "result":
            return "Result"
        _:
            return "Skirmish"
