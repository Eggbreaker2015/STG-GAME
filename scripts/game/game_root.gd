extends Node2D

const PLAY_BOUNDS := Rect2(Vector2.ZERO, Vector2(720, 1280))
const SpawnDirectorScript := preload("res://scripts/game/spawn_director.gd")
const PhaseControllerScript := preload("res://scripts/game/phase_controller.gd")
const PlayerBuildScript := preload("res://scripts/player/player_build.gd")
const HudScene := preload("res://scenes/ui/hud.tscn")
const UpgradePopupScene := preload("res://scenes/ui/upgrade_popup.tscn")
const ResultOverlayScene := preload("res://scenes/ui/result_overlay.tscn")
const EliteSwordwheelScene := preload("res://scenes/enemies/elite_swordwheel.tscn")
const EliteThunderSigilsScene := preload("res://scenes/enemies/elite_thunder_sigils.tscn")
const BossSwordDemonScene := preload("res://scenes/bosses/boss_sword_demon.tscn")
const BossFallenImmortalScene := preload("res://scenes/bosses/boss_fallen_immortal.tscn")
const LEVEL_REQUIREMENTS := [100, 140, 180, 220, 270, 325, 385, 450, 520, 595, 675, 760]

@onready var player: Area2D = $Player

var hud: Control
var upgrade_popup: Control
var result_overlay: Control
var player_build: Node
var phase_controller: Node
var elite_prep_requested := false
var boss_prep_requested := false
var final_boss_prep_requested := false
var pending_elite_spawn_after_upgrade := false
var pending_stage_boss_spawn_after_upgrade := false
var pending_final_boss_spawn_after_upgrade := false
var stage_boss_defeated := false
var final_boss_spawned := false
var result_shown := false

func _ready() -> void:
    var run_state := get_node_or_null("/root/RunState")
    if run_state != null:
        run_state.reset_run()
    _reset_special_flow()
    _ensure_player_build()
    _ensure_ui()
    if get_node_or_null("SpawnDirector") == null:
        var spawn_director := SpawnDirectorScript.new()
        spawn_director.name = "SpawnDirector"
        add_child(spawn_director)
    _ensure_phase_controller()

func _process(delta: float) -> void:
    var run_state := get_node_or_null("/root/RunState")
    if run_state != null:
        if run_state.result != "running":
            return
        run_state.run_time += delta
        if run_state.hp <= 0:
            on_player_defeated()
            return
        if _resume_pending_special_flow():
            return
        _refresh_special_phase_state()
        if boss_prep_requested and _can_enter_boss_prep():
            boss_prep_requested = false
            enter_boss_prep()
            return
        if final_boss_prep_requested and _can_enter_final_boss_prep():
            final_boss_prep_requested = false
            enter_final_boss_prep()
            return
        if elite_prep_requested and _can_enter_elite_prep():
            elite_prep_requested = false
            enter_elite_prep()
            return
        if run_state.phase == "normal" and can_level_up():
            open_regular_upgrade()
            return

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

    result_overlay = canvas_layer.get_node_or_null("ResultOverlay")
    if result_overlay == null:
        result_overlay = ResultOverlayScene.instantiate()
        result_overlay.name = "ResultOverlay"
        canvas_layer.add_child(result_overlay)

    if upgrade_popup != null and upgrade_popup.has_method("configure"):
        upgrade_popup.configure(player_build)

func _ensure_phase_controller() -> void:
    phase_controller = get_node_or_null("PhaseController")
    if phase_controller != null:
        return

    phase_controller = PhaseControllerScript.new()
    phase_controller.name = "PhaseController"
    add_child(phase_controller)
    if phase_controller.has_signal("elite_prep_entered"):
        phase_controller.elite_prep_entered.connect(_on_elite_prep_entered)
    if phase_controller.has_signal("boss_prep_entered"):
        phase_controller.boss_prep_entered.connect(_on_boss_prep_entered)
    if phase_controller.has_signal("final_boss_prep_entered"):
        phase_controller.final_boss_prep_entered.connect(_on_final_boss_prep_entered)

func _on_elite_prep_entered() -> void:
    elite_prep_requested = true

func _on_boss_prep_entered() -> void:
    boss_prep_requested = true

func _on_final_boss_prep_entered() -> void:
    final_boss_prep_requested = true

func enter_elite_prep() -> void:
    var run_state := get_node_or_null("/root/RunState")
    if run_state == null:
        return

    absorb_all_xp_pickups()
    run_state.phase = "elite_prep"
    if can_level_up():
        pending_elite_spawn_after_upgrade = true
        open_regular_upgrade()
        return
    spawn_elites()

func enter_boss_prep() -> void:
    var run_state := get_node_or_null("/root/RunState")
    if run_state != null:
        run_state.phase = "boss_prep"
    absorb_all_xp_pickups()
    if can_level_up():
        pending_stage_boss_spawn_after_upgrade = true
        open_regular_upgrade()
        return
    call_deferred("_finish_boss_prep")

func enter_final_boss_prep() -> void:
    var run_state := get_node_or_null("/root/RunState")
    if run_state != null:
        run_state.phase = "final_boss_prep"
    absorb_all_xp_pickups()
    if can_level_up():
        pending_final_boss_spawn_after_upgrade = true
        open_regular_upgrade()
        return
    spawn_final_boss()

func can_level_up() -> bool:
    var run_state := get_node_or_null("/root/RunState")
    if run_state == null:
        return false
    return run_state.level < LEVEL_REQUIREMENTS.size() and run_state.xp >= LEVEL_REQUIREMENTS[run_state.level]

func open_regular_upgrade() -> void:
    var run_state := get_node_or_null("/root/RunState")
    if run_state == null or run_state.level >= LEVEL_REQUIREMENTS.size():
        return

    run_state.level += 1
    run_state.phase = "upgrade"
    var upgrade_catalog: Node = get_node_or_null("/root/UpgradeCatalog")
    var choices: Array[String] = []
    if upgrade_catalog != null and upgrade_catalog.has_method("get_regular_choices"):
        choices = upgrade_catalog.get_regular_choices(run_state.selected_upgrades, run_state.run_time)
    _show_upgrade_popup("Choose an upgrade", choices)

func absorb_all_xp_pickups() -> void:
    var current_scene := get_tree().current_scene
    if current_scene == null:
        return

    for child in current_scene.get_children():
        if child == player:
            continue
        if not child.has_method("collect"):
            continue
        if child.has_method("start_absorb"):
            child.start_absorb(player)
        child.collect()

func spawn_elites() -> void:
    var run_state := get_node_or_null("/root/RunState")
    if run_state != null:
        run_state.phase = "elite"

    _spawn_special(EliteSwordwheelScene, "EliteSwordwheel", Vector2(220, -120))
    _spawn_special(EliteThunderSigilsScene, "EliteThunderSigils", Vector2(500, -180))

func spawn_boss() -> void:
    spawn_stage_boss()

func spawn_stage_boss() -> void:
    var run_state := get_node_or_null("/root/RunState")
    if run_state != null:
        run_state.phase = "boss"
    _spawn_special(BossSwordDemonScene, "BossSwordDemon", Vector2(360, -220))

func spawn_final_boss() -> void:
    if final_boss_spawned:
        return
    var run_state := get_node_or_null("/root/RunState")
    if run_state != null:
        run_state.phase = "final_boss"
    final_boss_spawned = true
    _spawn_special(BossFallenImmortalScene, "BossFallenImmortal", Vector2(360, -260))

func on_stage_boss_defeated() -> void:
    var run_state := get_node_or_null("/root/RunState")
    if run_state == null or stage_boss_defeated:
        return

    stage_boss_defeated = true
    run_state.phase = "boss_reward"
    var upgrade_catalog: Node = get_node_or_null("/root/UpgradeCatalog")
    var choices: Array[String] = []
    if upgrade_catalog != null and upgrade_catalog.has_method("get_boss_reward_choices"):
        choices = upgrade_catalog.get_boss_reward_choices(run_state.selected_upgrades)
    _show_upgrade_popup("Choose a boss reward", choices)

func on_final_boss_defeated() -> void:
    var run_state := get_node_or_null("/root/RunState")
    if run_state == null or result_shown:
        return

    run_state.result = "victory"
    run_state.phase = "result"
    result_shown = true
    get_tree().paused = true
    if result_overlay != null and result_overlay.has_method("show_victory"):
        result_overlay.show_victory()

func on_player_defeated() -> void:
    var run_state := get_node_or_null("/root/RunState")
    if run_state == null or result_shown:
        return

    run_state.result = "defeat"
    run_state.phase = "result"
    result_shown = true
    get_tree().paused = true
    if result_overlay != null and result_overlay.has_method("show_defeat"):
        result_overlay.show_defeat()

func _resume_pending_special_flow() -> bool:
    if get_tree().paused:
        return false

    var run_state := get_node_or_null("/root/RunState")
    if run_state == null or run_state.phase != "normal":
        return false

    if pending_stage_boss_spawn_after_upgrade:
        if can_level_up():
            open_regular_upgrade()
            return true
        pending_stage_boss_spawn_after_upgrade = false
        run_state.phase = "boss_prep"
        call_deferred("_finish_boss_prep")
        return true
    if pending_final_boss_spawn_after_upgrade:
        if can_level_up():
            open_regular_upgrade()
            return true
        pending_final_boss_spawn_after_upgrade = false
        run_state.phase = "final_boss_prep"
        spawn_final_boss()
        return true
    if pending_elite_spawn_after_upgrade:
        if can_level_up():
            open_regular_upgrade()
            return true
        pending_elite_spawn_after_upgrade = false
        run_state.phase = "elite_prep"
        spawn_elites()
        return true
    return false

func _refresh_special_phase_state() -> void:
    var run_state := get_node_or_null("/root/RunState")
    if run_state == null:
        return
    if run_state.phase == "elite" and not _has_active_elites():
        run_state.phase = "normal"

func _can_enter_elite_prep() -> bool:
    var run_state := get_node_or_null("/root/RunState")
    return run_state != null and run_state.phase == "normal" and not _has_active_elites() and not _has_active_boss()

func _can_enter_boss_prep() -> bool:
    var run_state := get_node_or_null("/root/RunState")
    return run_state != null and run_state.phase == "normal" and not _has_active_elites() and not _has_active_boss()

func _can_enter_final_boss_prep() -> bool:
    var run_state := get_node_or_null("/root/RunState")
    return (
        run_state != null
        and run_state.phase == "normal"
        and stage_boss_defeated
        and not final_boss_spawned
        and not _has_active_elites()
        and not _has_active_boss()
    )

func _has_active_elites() -> bool:
    return _has_named_child("EliteSwordwheel") or _has_named_child("EliteThunderSigils")

func _has_active_boss() -> bool:
    return _has_named_child("BossSwordDemon") or _has_named_child("BossFallenImmortal")

func _has_named_child(node_name: String) -> bool:
    return is_instance_valid(get_node_or_null(node_name))

func _spawn_special(scene: PackedScene, node_name: String, spawn_position: Vector2) -> void:
    if _has_named_child(node_name):
        return
    var instance := scene.instantiate()
    instance.name = node_name
    instance.global_position = spawn_position
    add_child(instance)

func _show_upgrade_popup(title: String, choices: Array[String]) -> void:
    get_tree().paused = true
    if upgrade_popup == null or not upgrade_popup.has_method("show_choices"):
        get_tree().paused = false
        return
    _set_upgrade_popup_title(title)
    upgrade_popup.show_choices(choices)

func _set_upgrade_popup_title(title: String) -> void:
    if upgrade_popup == null:
        return
    var title_label := upgrade_popup.get_node_or_null("PanelContainer/MarginContainer/VBoxContainer/TitleLabel")
    if title_label is Label:
        title_label.text = title

func _finish_boss_prep() -> void:
    var run_state := get_node_or_null("/root/RunState")
    if run_state == null or run_state.result != "running":
        return
    if run_state.phase != "boss_prep":
        return
    spawn_boss()

func _reset_special_flow() -> void:
    elite_prep_requested = false
    boss_prep_requested = false
    final_boss_prep_requested = false
    pending_elite_spawn_after_upgrade = false
    pending_stage_boss_spawn_after_upgrade = false
    pending_final_boss_spawn_after_upgrade = false
    stage_boss_defeated = false
    final_boss_spawned = false
    result_shown = false
