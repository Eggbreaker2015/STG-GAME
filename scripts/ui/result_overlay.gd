extends Control

@onready var title_label: Label = $PanelContainer/MarginContainer/VBoxContainer/TitleLabel
@onready var subtitle_label: Label = $PanelContainer/MarginContainer/VBoxContainer/SubtitleLabel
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
    show()

func _on_restart_pressed() -> void:
    get_tree().paused = false
    get_tree().reload_current_scene()
