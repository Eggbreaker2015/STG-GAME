extends Area2D

const PLAYER_ABSORB_RADIUS := 160.0
const COLLECT_RADIUS := 18.0

@export var xp_value := 10
@export var drift_speed := 80.0
@export var absorb_speed := 520.0

var target: Node2D

func _process(delta: float) -> void:
    if target == null:
        global_position += Vector2.DOWN * drift_speed * delta
        var player := _get_player()
        if player != null and global_position.distance_to(player.global_position) <= PLAYER_ABSORB_RADIUS:
            start_absorb(player)
        return

    global_position = global_position.move_toward(target.global_position, absorb_speed * delta)
    if global_position.distance_to(target.global_position) <= COLLECT_RADIUS:
        collect()

func start_absorb(player: Node2D) -> void:
    target = player

func collect() -> void:
    var run_state := get_node_or_null("/root/RunState")
    if run_state != null:
        run_state.xp += xp_value
    queue_free()

func _get_player() -> Node2D:
    var current_scene := get_tree().current_scene
    if current_scene == null:
        return null
    return current_scene.get_node_or_null("Player")
