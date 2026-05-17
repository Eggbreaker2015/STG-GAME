extends Control

@onready var title_label: Label = $PanelContainer/MarginContainer/VBoxContainer/TitleLabel
@onready var subtitle_label: Label = $PanelContainer/MarginContainer/VBoxContainer/SubtitleLabel
@onready var summary_label: Label = $PanelContainer/MarginContainer/VBoxContainer/SummaryLabel
@onready var restart_button: Button = $PanelContainer/MarginContainer/VBoxContainer/RestartButton

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    hide()
    restart_button.pressed.connect(_on_restart_pressed)

func show_victory() -> void:
    _show_result("Victory", "The fallen immortal has been cut down.")

func show_defeat() -> void:
    _show_result("Defeat", "Your run ended before the final ascension.")

func _show_result(title: String, subtitle: String) -> void:
    title_label.text = title
    subtitle_label.text = subtitle
    summary_label.text = _build_summary()
    show()

func _on_restart_pressed() -> void:
    get_tree().paused = false
    get_tree().reload_current_scene()

func _build_summary() -> String:
    var run_state: Node = get_node_or_null("/root/RunState")
    if run_state == null:
        return "Time --:-- | Level -- | Upgrades --"
    return "Time %s | Level %d | Upgrades %d" % [
        _format_time(float(run_state.run_time)),
        int(run_state.level),
        run_state.selected_upgrades.size()
    ]

func _format_time(total_seconds: float) -> String:
    var seconds: int = max(int(total_seconds), 0)
    return "%02d:%02d" % [seconds / 60, seconds % 60]
