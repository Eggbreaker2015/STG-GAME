extends SceneTree

const GAME_ROOT_SCENE := preload("res://scenes/game/game_root.tscn")
const SIM_SECONDS := 180.0
const STEP_SECONDS := 0.25
const SAMPLE_SECONDS := 5.0
const XP_SWEEP_SECONDS := 8.0
const FLOW_MIN_THREATS := 4
const FLOW_MAX_THREATS := 18

var game_root: Node2D
var player: Area2D
var run_state: Node
var elapsed := 0.0
var sample_elapsed := 0.0
var xp_sweep_elapsed := 0.0
var samples := 0
var flow_samples := 0
var empty_samples := 0
var current_empty_streak := 0.0
var max_empty_streak := 0.0
var threat_sum := 0
var max_threats := 0
var hits_taken := 0
var last_hp := 0
var first_upgrade_time := -1.0
var upgrade_count := 0

func _init() -> void:
    await _run_probe()

func _run_probe() -> void:
    await process_frame
    run_state = root.get_node_or_null("RunState")
    if run_state == null:
        push_error("RunState autoload missing; cannot run flow probe")
        quit(1)
        return

    game_root = GAME_ROOT_SCENE.instantiate()
    root.add_child(game_root)
    current_scene = game_root
    await process_frame
    await process_frame

    player = game_root.get_node_or_null("Player")
    if player == null:
        push_error("Player missing; cannot run flow probe")
        quit(1)
        return

    run_state.max_hp = 999
    run_state.hp = 999
    last_hp = int(run_state.hp)
    while elapsed < SIM_SECONDS and run_state.result == "running":
        if paused:
            _resolve_upgrade_if_needed()
            await process_frame
            continue
        _drive_player()
        _tick_node(game_root, STEP_SECONDS)
        await process_frame
        elapsed += STEP_SECONDS
        _sweep_xp_if_due()
        _collect_sample()

    _print_report()
    quit(0)

func _drive_player() -> void:
    var aim_x := _nearest_enemy_x()
    var sway := sin(elapsed * 1.35) * 70.0
    var dodge := _nearest_enemy_bullet_offset()
    var target := Vector2(aim_x + sway + dodge, 1080.0 + sin(elapsed * 0.7) * 75.0)
    if game_root.has_method("apply_player_drag_target"):
        game_root.apply_player_drag_target(target)

func _nearest_enemy_x() -> float:
    var best_x := 360.0
    var best_distance := INF
    for child in game_root.get_children():
        if not (child is Node2D) or not child.has_method("take_damage"):
            continue
        if child.global_position.y > player.global_position.y:
            continue
        var distance: float = child.global_position.distance_to(player.global_position)
        if distance >= best_distance:
            continue
        best_distance = distance
        best_x = child.global_position.x
    return best_x

func _tick_node(node: Node, delta: float) -> void:
    if not is_instance_valid(node) or node.is_queued_for_deletion():
        return
    if node.has_method("_process"):
        node.call("_process", delta)
    for child in node.get_children():
        _tick_node(child, delta)

func _nearest_enemy_bullet_offset() -> float:
    var nearest_offset := 0.0
    var nearest_distance := INF
    for child in game_root.get_children():
        if not (child is Area2D):
            continue
        if not String(child.name).begins_with("EnemyBullet"):
            continue
        var distance: float = child.global_position.distance_to(player.global_position)
        if distance >= nearest_distance:
            continue
        nearest_distance = distance
        nearest_offset = -sign(child.global_position.x - player.global_position.x) * 150.0
    if nearest_distance > 220.0:
        return 0.0
    return nearest_offset

func _resolve_upgrade_if_needed() -> void:
    if not paused:
        return
    var popup := game_root.get_node_or_null("CanvasLayer/UpgradePopup")
    if popup == null or not popup.visible:
        paused = false
        return
    var button_list := popup.get_node_or_null("PanelContainer/MarginContainer/VBoxContainer/ButtonList")
    if button_list == null:
        paused = false
        return
    for child in button_list.get_children():
        if child is Button and child.visible and not child.disabled:
            child.emit_signal("pressed")
            upgrade_count += 1
            if first_upgrade_time < 0.0:
                first_upgrade_time = elapsed
            return
    paused = false

func _sweep_xp_if_due() -> void:
    xp_sweep_elapsed += STEP_SECONDS
    if xp_sweep_elapsed < XP_SWEEP_SECONDS:
        return
    xp_sweep_elapsed = 0.0
    if game_root.has_method("absorb_all_xp_pickups"):
        game_root.absorb_all_xp_pickups()

func _collect_sample() -> void:
    sample_elapsed += STEP_SECONDS
    if int(run_state.hp) < last_hp:
        hits_taken += last_hp - int(run_state.hp)
        last_hp = int(run_state.hp)
    elif int(run_state.hp) > last_hp:
        last_hp = int(run_state.hp)
    if sample_elapsed < SAMPLE_SECONDS:
        return
    sample_elapsed = 0.0

    var threats: int = _count_threats()
    samples += 1
    threat_sum += threats
    max_threats = max(max_threats, threats)
    if threats >= FLOW_MIN_THREATS and threats <= FLOW_MAX_THREATS:
        flow_samples += 1
    if threats == 0:
        empty_samples += 1
        current_empty_streak += SAMPLE_SECONDS
        max_empty_streak = max(max_empty_streak, current_empty_streak)
    else:
        current_empty_streak = 0.0

func _count_threats() -> int:
    var total := 0
    for child in game_root.get_children():
        if not (child is Area2D):
            continue
        if String(child.name).begins_with("EnemyBullet"):
            total += 1
        elif child.has_method("take_damage"):
            total += 1
    return total

func _print_report() -> void:
    var average_threats := 0.0
    var flow_coverage := 0.0
    var empty_coverage := 0.0
    if samples > 0:
        average_threats = float(threat_sum) / float(samples)
        flow_coverage = 100.0 * float(flow_samples) / float(samples)
        empty_coverage = 100.0 * float(empty_samples) / float(samples)

    print("FLOW_PROBE seconds=%.1f samples=%d" % [elapsed, samples])
    print("FLOW_PROBE flow_coverage=%.1f%% threat_range=%d-%d" % [flow_coverage, FLOW_MIN_THREATS, FLOW_MAX_THREATS])
    print("FLOW_PROBE avg_threats=%.1f max_threats=%d empty_coverage=%.1f%% max_empty_streak=%.1fs" % [
        average_threats,
        max_threats,
        empty_coverage,
        max_empty_streak
    ])
    print("FLOW_PROBE hits_taken=%d hp=%d first_upgrade=%.1fs upgrades=%d result=%s phase=%s" % [
        hits_taken,
        int(run_state.hp),
        first_upgrade_time,
        upgrade_count,
        String(run_state.result),
        String(run_state.phase)
    ])
