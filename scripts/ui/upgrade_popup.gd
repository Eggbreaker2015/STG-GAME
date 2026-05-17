extends Control

@onready var title_label: Label = $PanelContainer/MarginContainer/VBoxContainer/TitleLabel
@onready var button_list: VBoxContainer = $PanelContainer/MarginContainer/VBoxContainer/ButtonList

var player_build: Node
var choice_buttons: Array[Button] = []

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    hide()
    title_label.text = "Choose an upgrade"
    for child in button_list.get_children():
        if child is Button:
            choice_buttons.append(child)
            child.pressed.connect(_on_choice_pressed.bind(child))

func configure(next_player_build: Node) -> void:
    player_build = next_player_build

func show_choices(choices: Array[String]) -> void:
    if choices.is_empty():
        var run_state: Node = get_node_or_null("/root/RunState")
        if run_state != null:
            run_state.phase = "normal"
        _resume_run()
        return

    show()
    for index in choice_buttons.size():
        var button := choice_buttons[index]
        if index < choices.size():
            var upgrade_id := choices[index]
            button.text = _format_upgrade_name(upgrade_id)
            button.set_meta("upgrade_id", upgrade_id)
            button.show()
            button.disabled = false
        else:
            button.hide()
            button.disabled = true
            button.set_meta("upgrade_id", "")

    for button in choice_buttons:
        if button.visible:
            button.grab_focus()
            break

func _on_choice_pressed(button: Button) -> void:
    var upgrade_id := String(button.get_meta("upgrade_id", ""))
    if upgrade_id.is_empty():
        return

    if player_build != null and player_build.has_method("apply_upgrade"):
        player_build.apply_upgrade(upgrade_id)

    var run_state: Node = get_node_or_null("/root/RunState")
    if run_state != null:
        if run_state.has_method("register_upgrade"):
            run_state.register_upgrade(upgrade_id)
        elif not run_state.selected_upgrades.has(upgrade_id):
            run_state.selected_upgrades.append(upgrade_id)
        run_state.phase = "normal"

    _resume_run()

func _resume_run() -> void:
    hide()
    get_tree().paused = false

func _format_upgrade_name(upgrade_id: String) -> String:
    return upgrade_id.replace("_", " ").capitalize()
