extends Node2D

const PLAY_BOUNDS := Rect2(Vector2.ZERO, Vector2(720, 1280))
const SpawnDirectorScript := preload("res://scripts/game/spawn_director.gd")

@onready var player: Area2D = $Player

func _ready() -> void:
    var run_state := get_node_or_null("/root/RunState")
    if run_state != null:
        run_state.reset_run()
    if get_node_or_null("SpawnDirector") == null:
        var spawn_director := SpawnDirectorScript.new()
        spawn_director.name = "SpawnDirector"
        add_child(spawn_director)

func _process(delta: float) -> void:
    var run_state := get_node_or_null("/root/RunState")
    if run_state != null:
        run_state.run_time += delta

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
