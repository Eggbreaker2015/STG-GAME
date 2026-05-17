extends Control

@onready var hp_label: Label = $MarginContainer/VBoxContainer/HpLabel
@onready var xp_label: Label = $MarginContainer/VBoxContainer/XpLabel
@onready var level_label: Label = $MarginContainer/VBoxContainer/LevelLabel
@onready var phase_label: Label = $MarginContainer/VBoxContainer/PhaseLabel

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
        level_label.text = "Level --"
        phase_label.text = "Phase --"
        return

    hp_label.text = "HP %d/%d" % [run_state.hp, run_state.max_hp]
    xp_label.text = "XP %d" % run_state.xp
    level_label.text = "Level %d" % run_state.level
    phase_label.text = "Phase %s" % run_state.phase.capitalize()
