extends RefCounted

var tree: SceneTree

func _press_first_visible_upgrade_button(popup: Control) -> bool:
    if popup == null:
        return false
    var button_list := popup.get_node_or_null("PanelContainer/MarginContainer/VBoxContainer/ButtonList")
    if button_list == null:
        return false
    for child in button_list.get_children():
        if child is Button and child.visible and not child.disabled:
            child.emit_signal("pressed")
            return true
    return false

func _count_runtime_enemies(root: Node) -> int:
    var total := 0
    for child in root.get_children():
        if child is Area2D and child.has_method("configure_from_wave"):
            total += 1
    return total

func run() -> Array[String]:
    var failures: Array[String] = []
    await tree.process_frame

    var upgrade_catalog: Node = tree.root.get_node_or_null("UpgradeCatalog")
    if upgrade_catalog == null or not upgrade_catalog.has_method("get_boss_reward_choices"):
        failures.append("boss reward choice builder missing")
    elif upgrade_catalog.get_boss_reward_choices(["co_resonance"]).has("co_resonance"):
        failures.append("selected boss reward was not removed from boss pool")

    var wave_catalog := tree.root.get_node_or_null("WaveCatalog")
    if wave_catalog == null or not wave_catalog.has_method("get_mvp_timeline"):
        failures.append("wave catalog missing MVP timeline")
    else:
        var timeline: Array = wave_catalog.get_mvp_timeline()
        if timeline.is_empty():
            failures.append("wave timeline is empty")
        else:
            var last_time := float(timeline[timeline.size() - 1].get("time", 0.0))
            if last_time < 720.0:
                failures.append("wave timeline still undershoots the intended long-form arc")

            var boss_prep_time := -1.0
            var final_boss_prep_time := -1.0
            var post_boss_waves := 0
            for entry in timeline:
                var kind := String(entry.get("kind", ""))
                if kind == "boss_prep" and boss_prep_time < 0.0:
                    boss_prep_time = float(entry.get("time", -1.0))
                elif kind == "final_boss_prep" and final_boss_prep_time < 0.0:
                    final_boss_prep_time = float(entry.get("time", -1.0))
                elif kind == "normal_wave" and boss_prep_time >= 0.0 and float(entry.get("time", 0.0)) > boss_prep_time:
                    post_boss_waves += 1

            if boss_prep_time < 0.0:
                failures.append("stage boss prep event missing from timeline")
            if final_boss_prep_time < 0.0:
                failures.append("final boss prep event missing from timeline")
            elif final_boss_prep_time < 720.0:
                failures.append("final boss prep still arrives too early in the run arc")
            elif boss_prep_time >= 0.0 and final_boss_prep_time <= boss_prep_time + 60.0:
                failures.append("final boss still arrives too soon after the stage boss node")
            if post_boss_waves == 0:
                failures.append("timeline has no combat waves after the stage boss node")

    var pickup_scene := load("res://scenes/pickups/xp_pickup.tscn")
    if pickup_scene == null:
        failures.append("xp pickup scene missing")
        return failures

    var game_root_scene := load("res://scenes/game/game_root.tscn")
    if game_root_scene == null:
        failures.append("game root scene missing")
        return failures

    var movement_library := load("res://scripts/enemies/movement_library.gd")
    if movement_library == null:
        failures.append("movement library missing")
    else:
        var dive_velocity: Vector2 = movement_library.get_velocity("dive", Vector2(160, 180), 0.35, 200.0, Vector2(520, 860), 1.0)
        if abs(dive_velocity.x) < 0.01:
            failures.append("dive movement did not produce a distinct lateral dive vector")

        var hover_velocity: Vector2 = movement_library.get_velocity("hover_fire", Vector2(300, 340), 1.1, 180.0, Vector2(360, 980), -1.0)
        if hover_velocity.length() <= 0.01 or hover_velocity.y <= 0.0:
            failures.append("hover fire movement did not keep a readable hovering descent")

        var turret_drift_velocity: Vector2 = movement_library.get_velocity("turret_drift", Vector2(420, 260), 0.9, 180.0, Vector2.ZERO, 1.0)
        if abs(turret_drift_velocity.x) < 0.01:
            failures.append("turret drift movement did not add a lateral drift pattern")

    var elite_swordwheel_scene := load("res://scenes/enemies/elite_swordwheel.tscn")
    if elite_swordwheel_scene == null:
        failures.append("elite swordwheel scene missing")

    var elite_thunder_sigils_scene := load("res://scenes/enemies/elite_thunder_sigils.tscn")
    if elite_thunder_sigils_scene == null:
        failures.append("elite thunder sigils scene missing")

    var boss_sword_demon_scene := load("res://scenes/bosses/boss_sword_demon.tscn")
    if boss_sword_demon_scene == null:
        failures.append("boss sword demon scene missing")

    var boss_fallen_immortal_scene := load("res://scenes/bosses/boss_fallen_immortal.tscn")
    if boss_fallen_immortal_scene == null:
        failures.append("boss fallen immortal scene missing")

    var result_overlay_scene := load("res://scenes/ui/result_overlay.tscn")
    if result_overlay_scene == null:
        failures.append("result overlay scene missing")

    var game_root: Node2D = game_root_scene.instantiate()
    tree.root.add_child(game_root)
    tree.current_scene = game_root
    await tree.process_frame
    await tree.process_frame

    if not game_root.has_method("enter_boss_prep"):
        failures.append("game root boss prep entry missing")
    var background_visual: Node = game_root.get_node_or_null("Background")
    if not (background_visual is ColorRect):
        failures.append("game root missing high-contrast background placeholder")
    if game_root.get_node_or_null("PhaseController") == null:
        failures.append("phase controller missing from runtime game root")
    if game_root.get_node_or_null("CanvasLayer/ResultOverlay") == null:
        failures.append("result overlay missing from runtime game root")

    var spawn_director := game_root.get_node_or_null("SpawnDirector")
    if spawn_director == null:
        failures.append("spawn director missing from runtime game root")

    var spawned_enemy := game_root.get_node_or_null("EnemyBase")
    if spawned_enemy == null:
        failures.append("opening wave did not spawn an enemy")
    elif spawned_enemy.get("is_wave_configured") != true:
        failures.append("spawned enemy was not configured through wave setup")
    elif spawn_director != null:
        for child in game_root.get_children():
            if child is Area2D and child.has_method("configure_from_wave"):
                child.queue_free()
        await tree.process_frame
        await tree.process_frame

        var survival_expectations := {
            "dive": 5,
            "hover_fire": 4,
            "turret_drift": 4
        }
        for enemy_id in survival_expectations.keys():
            spawn_director._spawn_wave(enemy_id, survival_expectations[enemy_id])
            await tree.process_frame
            await tree.process_frame
            if _count_runtime_enemies(game_root) != int(survival_expectations[enemy_id]):
                failures.append("%s wave lost members immediately after spawn" % enemy_id)
            for child in game_root.get_children():
                if child is Area2D and child.has_method("configure_from_wave"):
                    child.queue_free()
            await tree.process_frame
            await tree.process_frame

    var run_state: Node = tree.root.get_node_or_null("RunState")
    if run_state == null:
        failures.append("run state missing from smoke harness")
    else:
        var phase_controller: Node = game_root.get_node_or_null("PhaseController")
        var player_build: Node = game_root.get_node_or_null("Player/PlayerBuild")
        var weapon: Node = game_root.get_node_or_null("Player/Weapon")
        if player_build == null or weapon == null:
            failures.append("player build or weapon missing from boss reward regression harness")
        else:
            weapon.refresh_from_build()
            var base_bullet_count := int(weapon.get("current_bullet_count"))
            player_build.apply_upgrade("thunder_call")
            player_build.apply_upgrade("sword_ring")
            weapon.refresh_from_build()
            var prerequisite_bullet_count := int(weapon.get("current_bullet_count"))
            player_build.apply_upgrade("co_resonance")
            weapon.refresh_from_build()
            var resonance_bullet_count := int(weapon.get("current_bullet_count"))
            if base_bullet_count != prerequisite_bullet_count:
                failures.append("co resonance regression harness changed weapon before boss reward")
            if resonance_bullet_count <= prerequisite_bullet_count:
                failures.append("co resonance boss reward did not change weapon output")

        var pickup = pickup_scene.instantiate()
        pickup.set("xp_value", 25)
        pickup.global_position = Vector2(320, 320)
        game_root.add_child(pickup)
        var xp_before := int(run_state.xp)
        game_root.absorb_all_xp_pickups()
        await tree.process_frame
        if int(run_state.xp) != xp_before + 25:
            failures.append("boss prep pickup vacuum did not collect xp")

        run_state.phase = "normal"
        run_state.xp = 0
        game_root.enter_boss_prep()
        if run_state.phase != "boss_prep":
            failures.append("boss prep did not mark the run state as boss_prep")
        await tree.process_frame
        if game_root.get_node_or_null("BossSwordDemon") == null:
            failures.append("boss prep did not spawn the stage boss")

        game_root.on_final_boss_defeated()
        await tree.process_frame
        var victory_overlay := game_root.get_node_or_null("CanvasLayer/ResultOverlay")
        if run_state.result != "victory":
            failures.append("final boss defeat did not mark the run as victory")
        if victory_overlay == null or not victory_overlay.visible:
            failures.append("victory result overlay did not appear")
        else:
            var summary_label := victory_overlay.get_node_or_null("PanelContainer/MarginContainer/VBoxContainer/SummaryLabel")
            if not (summary_label is Label) or String(summary_label.text).strip_edges().is_empty():
                failures.append("victory result overlay did not show a post-run summary")
            elif not String(summary_label.text).contains("Level"):
                failures.append("victory result overlay summary omitted run progression details")
        tree.paused = false

        if phase_controller == null:
            failures.append("phase controller missing from runtime scheduler harness")
        else:
            phase_controller.timeline = [{"time": 0.0, "kind": "elite_prep"}]
            phase_controller.elapsed = 0.0
            phase_controller.next_event_index = 0
            run_state.phase = "boss"
            phase_controller._process(0.1)
            if int(phase_controller.next_event_index) != 0:
                failures.append("phase controller advanced special-node timeline during an active boss phase")

    game_root.queue_free()
    await tree.process_frame

    var boss_prep_root: Node2D = game_root_scene.instantiate()
    tree.root.add_child(boss_prep_root)
    tree.current_scene = boss_prep_root
    await tree.process_frame
    await tree.process_frame

    var boss_prep_run_state: Node = tree.root.get_node_or_null("RunState")
    var boss_prep_popup: Control = boss_prep_root.get_node_or_null("CanvasLayer/UpgradePopup")
    if boss_prep_run_state == null or boss_prep_popup == null:
        failures.append("boss prep settlement harness missing run state or upgrade popup")
    else:
        boss_prep_run_state.xp = 150
        boss_prep_run_state.level = 0
        boss_prep_run_state.phase = "normal"
        boss_prep_root.enter_boss_prep()
        await tree.process_frame
        if not boss_prep_popup.visible:
            failures.append("boss prep did not open the first owed upgrade")
        elif not _press_first_visible_upgrade_button(boss_prep_popup):
            failures.append("boss prep settlement could not choose the first upgrade")
        else:
            await tree.process_frame
            await tree.process_frame
            if boss_prep_run_state.level < 2:
                failures.append("boss prep did not keep resolving owed level ups")
            if boss_prep_root.get_node_or_null("BossSwordDemon") != null:
                failures.append("boss prep spawned the boss before owed level ups were settled")
            if not boss_prep_popup.visible:
                failures.append("boss prep did not present the second owed upgrade before boss spawn")
            elif not _press_first_visible_upgrade_button(boss_prep_popup):
                failures.append("boss prep settlement could not choose the second upgrade")
            else:
                await tree.process_frame
                await tree.process_frame
                if boss_prep_root.get_node_or_null("BossSwordDemon") == null:
                    failures.append("boss prep did not spawn the boss after owed level ups were settled")
        tree.paused = false

    boss_prep_root.queue_free()
    await tree.process_frame

    var gated_spawn_root: Node2D = game_root_scene.instantiate()
    tree.root.add_child(gated_spawn_root)
    tree.current_scene = gated_spawn_root
    await tree.process_frame
    await tree.process_frame

    var gated_run_state: Node = tree.root.get_node_or_null("RunState")
    var gated_spawn_director: Node = gated_spawn_root.get_node_or_null("SpawnDirector")
    if gated_run_state == null or gated_spawn_director == null:
        failures.append("special-node spawn gate harness missing run state or spawn director")
    else:
        for child in gated_spawn_root.get_children():
            if String(child.name).begins_with("EnemyBase"):
                child.queue_free()
        await tree.process_frame

        gated_spawn_director.timeline = [{"time": 0.0, "kind": "normal_wave", "enemy": "line_basic", "count": 1}]
        gated_spawn_director.elapsed = 0.0
        gated_spawn_director.next_event_index = 0
        gated_run_state.phase = "boss"
        gated_spawn_director._process(0.1)
        await tree.process_frame
        if gated_spawn_root.get_node_or_null("EnemyBase") != null:
            failures.append("normal wave spawned while a special boss node was active")
        if int(gated_spawn_director.next_event_index) != 0:
            failures.append("spawn director advanced normal-wave timeline during a special boss node")

        gated_run_state.phase = "normal"
        gated_spawn_director._process(0.1)
        await tree.process_frame
        if gated_spawn_root.get_node_or_null("EnemyBase") == null:
            failures.append("gated normal wave did not resume once the special node ended")
    gated_spawn_root.queue_free()
    await tree.process_frame

    var stage_reward_root: Node2D = game_root_scene.instantiate()
    tree.root.add_child(stage_reward_root)
    tree.current_scene = stage_reward_root
    await tree.process_frame
    await tree.process_frame

    var stage_reward_run_state: Node = tree.root.get_node_or_null("RunState")
    var stage_reward_popup: Control = stage_reward_root.get_node_or_null("CanvasLayer/UpgradePopup")
    if stage_reward_run_state == null or stage_reward_popup == null:
        failures.append("stage boss reward harness missing run state or upgrade popup")
    else:
        stage_reward_run_state.selected_upgrades.clear()
        stage_reward_run_state.selected_upgrades.append("thunder_call")
        if not stage_reward_root.has_method("enter_final_boss_prep"):
            failures.append("game root missing explicit final boss prep entry")
        stage_reward_root.on_stage_boss_defeated()
        await tree.process_frame
        if not stage_reward_popup.visible:
            failures.append("stage boss reward did not open the reward popup")
        elif not _press_first_visible_upgrade_button(stage_reward_popup):
            failures.append("stage boss reward could not choose a reward")
        else:
            await tree.process_frame
            await tree.process_frame
            if stage_reward_root.get_node_or_null("BossFallenImmortal") != null:
                failures.append("final boss spawned immediately after the stage boss reward")
            if stage_reward_root.has_method("enter_final_boss_prep"):
                stage_reward_root.enter_final_boss_prep()
                await tree.process_frame
                await tree.process_frame
                if stage_reward_root.get_node_or_null("BossFallenImmortal") == null:
                    failures.append("final boss prep did not spawn the final boss")
        tree.paused = false

    stage_reward_root.queue_free()
    await tree.process_frame

    var elite_prep_root: Node2D = game_root_scene.instantiate()
    tree.root.add_child(elite_prep_root)
    tree.current_scene = elite_prep_root
    await tree.process_frame
    await tree.process_frame

    var elite_prep_run_state: Node = tree.root.get_node_or_null("RunState")
    var elite_prep_popup: Control = elite_prep_root.get_node_or_null("CanvasLayer/UpgradePopup")
    if elite_prep_run_state == null or elite_prep_popup == null:
        failures.append("elite prep settlement harness missing run state or upgrade popup")
    else:
        elite_prep_run_state.xp = 150
        elite_prep_run_state.level = 0
        elite_prep_run_state.phase = "normal"
        elite_prep_root.enter_elite_prep()
        await tree.process_frame
        if not elite_prep_popup.visible:
            failures.append("elite prep did not open the first owed upgrade")
        elif not _press_first_visible_upgrade_button(elite_prep_popup):
            failures.append("elite prep settlement could not choose the first upgrade")
        else:
            await tree.process_frame
            await tree.process_frame
            if elite_prep_run_state.level < 2:
                failures.append("elite prep did not keep resolving owed level ups")
            if elite_prep_root.get_node_or_null("EliteSwordwheel") != null:
                failures.append("elite prep spawned elites before owed level ups were settled")
            if not elite_prep_popup.visible:
                failures.append("elite prep did not present the second owed upgrade before elite spawn")
            elif not _press_first_visible_upgrade_button(elite_prep_popup):
                failures.append("elite prep settlement could not choose the second upgrade")
            else:
                await tree.process_frame
                await tree.process_frame
                if elite_prep_root.get_node_or_null("EliteSwordwheel") == null:
                    failures.append("elite prep did not spawn elites after owed level ups were settled")
        tree.paused = false

    elite_prep_root.queue_free()
    await tree.process_frame

    var defeat_root: Node2D = game_root_scene.instantiate()
    tree.root.add_child(defeat_root)
    tree.current_scene = defeat_root
    await tree.process_frame

    var defeat_run_state: Node = tree.root.get_node_or_null("RunState")
    if defeat_run_state == null:
        failures.append("run state missing for defeat overlay verification")
    else:
        defeat_run_state.hp = 0
        defeat_root.on_player_defeated()
        await tree.process_frame
        var defeat_overlay := defeat_root.get_node_or_null("CanvasLayer/ResultOverlay")
        if defeat_run_state.result != "defeat":
            failures.append("player defeat did not mark the run as defeat")
        if defeat_overlay == null or not defeat_overlay.visible:
            failures.append("defeat result overlay did not appear")
        tree.paused = false

    defeat_root.queue_free()
    await tree.process_frame

    return failures
