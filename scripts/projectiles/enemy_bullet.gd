extends Area2D

const CULL_BOUNDS := Rect2(Vector2(-96, -128), Vector2(912, 1600))
const HIT_RADIUS := 12.0
const PLAYER_RADIUS := 24.0

var direction := Vector2.DOWN
var speed := 360.0

func _process(delta: float) -> void:
    global_position += direction.normalized() * speed * delta
    _check_player_hit()
    if not CULL_BOUNDS.has_point(global_position):
        queue_free()

func _check_player_hit() -> void:
    var current_scene := get_tree().current_scene
    if current_scene == null:
        return
    var player := current_scene.get_node_or_null("Player")
    if player == null:
        return
    if player.global_position.distance_to(global_position) > HIT_RADIUS + PLAYER_RADIUS:
        return
    if player.has_method("take_hit"):
        player.take_hit()
    queue_free()
