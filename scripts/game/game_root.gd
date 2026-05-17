extends Node2D

const PLAY_BOUNDS := Rect2(Vector2.ZERO, Vector2(720, 1280))
const SpawnDirectorScript := preload("res://scripts/game/spawn_director.gd")
const PlayerBuildScript := preload("res://scripts/player/player_build.gd")
const HudScene := preload("res://scenes/ui/hud.tscn")
const UpgradePopupScene := preload("res://scenes/ui/upgrade_popup.tscn")
const LEVEL_REQUIREMENTS := [100, 140, 180, 220, 270, 325, 385, 450, 520, 595, 675, 760]

@onready var player: Area2D = $Player

var hud: Control
var upgrade_popup: Control
var player_build: Node

func _ready() -> void:
    var run_state := get_node_or_null("/root/RunState")
    if run_state != null:
        run_state.reset_run()
    _ensure_player_build()
    _ensure_ui()
    if get_node_or_null("SpawnDirector") == null:
        var spawn_director := SpawnDirectorScript.new()
        spawn_director.name = "SpawnDirector"
        add_child(spawn_director)

func _process(delta: float) -> void:
    var run_state := get_node_or_null("/root/RunState")
    if run_state != null:
        run_state.run_time += delta
        while run_state.level < LEVEL_REQUIREMENTS.size() and run_state.xp >= LEVEL_REQUIREMENTS[run_state.level]:
            run_state.level += 1
            run_state.phase = "upgrade"
            var upgrade_catalog: Node = get_node_or_null("/root/UpgradeCatalog")
            var choices: Array[String] = []
            if upgrade_catalog != null and upgrade_catalog.has_method("get_regular_choices"):
                choices = upgrade_catalog.get_regular_choices(run_state.selected_upgrades, run_state.run_time)
            get_tree().paused = true
            if upgrade_popup != null and upgrade_popup.has_method("show_choices"):
                upgrade_popup.show_choices(choices)
            else:
                get_tree().paused = false
            break

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch and event.pressed:
        apply_player_drag_target(event.position)
    elif event is InputEventScreenDrag:
        apply_player_drag_target(event.position)
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        apply_player_drag_target(event.position)
    elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT != 0:
        apply_player_drag_target(event.position)

func apply_player_drag_target(target: Vector2) -> void:
    player.apply_drag_target(target, PLAY_BOUNDS)

func _ensure_player_build() -> void:
    player_build = player.get_node_or_null("PlayerBuild")
    if player_build != null:
        return

    player_build = PlayerBuildScript.new()
    player_build.name = "PlayerBuild"
    player.add_child(player_build)

func _ensure_ui() -> void:
    var canvas_layer := get_node_or_null("CanvasLayer")
    if canvas_layer == null:
        canvas_layer = CanvasLayer.new()
        canvas_layer.name = "CanvasLayer"
        add_child(canvas_layer)

    hud = canvas_layer.get_node_or_null("HUD")
    if hud == null:
        hud = HudScene.instantiate()
        hud.name = "HUD"
        canvas_layer.add_child(hud)

    upgrade_popup = canvas_layer.get_node_or_null("UpgradePopup")
    if upgrade_popup == null:
        upgrade_popup = UpgradePopupScene.instantiate()
        upgrade_popup.name = "UpgradePopup"
        canvas_layer.add_child(upgrade_popup)

    if upgrade_popup != null and upgrade_popup.has_method("configure"):
        upgrade_popup.configure(player_build)
