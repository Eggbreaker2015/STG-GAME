extends RefCounted

var tree: SceneTree

func _has_visible_visual(root: Node) -> bool:
    if (
        root.visible
        and (
            root is Polygon2D
            or root is Line2D
            or root is ColorRect
            or root is Sprite2D
        )
    ):
        return true
    for child in root.get_children():
        if _has_visible_visual(child):
            return true
    return false

func _get_visual_radius(root: Node) -> float:
    var radius := 0.0
    if root is Polygon2D:
        for point in root.polygon:
            radius = max(radius, point.length())
    for child in root.get_children():
        radius = max(radius, _get_visual_radius(child))
    return radius

func _assert_enemy_hit_radius_matches_visual(enemy: Node, label: String, failures: Array[String]) -> void:
    if enemy == null:
        failures.append("%s missing from visual hit radius harness" % label)
        return
    await tree.process_frame
    var visual_radius := _get_visual_radius(enemy)
    var hit_radius := float(enemy.get("collision_radius"))
    if hit_radius + 0.1 < visual_radius:
        failures.append(
            "%s hit radius %.1f is smaller than visible radius %.1f" % [
                label,
                hit_radius,
                visual_radius
            ]
        )

func run() -> Array[String]:
    var failures: Array[String] = []
    var player_scene := load("res://scenes/player/player.tscn")
    if player_scene == null:
        failures.append("player scene missing")
        return failures

    var player = player_scene.instantiate()
    player.position = Vector2(360, 1100)
    var sprite_anchor: Node = player.get_node_or_null("SpriteAnchor")
    if sprite_anchor == null:
        failures.append("player sprite anchor missing")
    else:
        var visible_body: Node = sprite_anchor.get_node_or_null("BodyVisual")
        if not (visible_body is CanvasItem):
            failures.append("player scene has no visible body node")
    player.apply_drag_target(Vector2(9999, -9999), Rect2(Vector2.ZERO, Vector2(720, 1280)))
    if player.position.x > 720 or player.position.y < 0:
        failures.append("player did not clamp to screen bounds")
    player.free()

    var game_root_scene := load("res://scenes/game/game_root.tscn")
    if game_root_scene == null:
        failures.append("game root scene missing")
        return failures

    var run_state_script := load("res://autoloads/run_state.gd")
    var run_state: Node = null if run_state_script == null else run_state_script.new()
    if run_state == null:
        failures.append("run state missing from player loop harness")
        return failures

    var base_max_hp := int(run_state.max_hp)
    run_state.max_hp = base_max_hp + 3
    run_state.hp = run_state.max_hp
    run_state.reset_run()
    if int(run_state.max_hp) != base_max_hp:
        failures.append("run state reset did not restore base max hp")
    if int(run_state.hp) != base_max_hp:
        failures.append("run state reset did not restore hp to base max hp")

    var game_root: Node2D = game_root_scene.instantiate()
    tree.root.add_child(game_root)
    tree.current_scene = game_root
    await tree.process_frame

    var runtime_player: Area2D = game_root.get_node("Player")
    var player_build: Node = runtime_player.get_node_or_null("PlayerBuild")
    if player_build == null:
        failures.append("player build missing from runtime player")
    elif not player_build.has_method("get_stack"):
        failures.append("player build missing required get_stack api")
    elif player_build.get_stack("split_blade") != 0:
        failures.append("player build get_stack api returned unexpected default value")

    if not game_root.has_method("apply_player_drag_target"):
        failures.append("game root does not drive player drag target")
    else:
        game_root.apply_player_drag_target(Vector2(9999, -9999))
        await tree.process_frame
        if runtime_player.position.x > 720 or runtime_player.position.y < 0:
            failures.append("runtime player drag target was not clamped")

    var weapon: Node2D = runtime_player.get_node("Weapon")
    weapon.fire()
    await tree.process_frame

    var bullet: Area2D = game_root.get_node_or_null("PlayerBullet")
    if bullet == null:
        failures.append("player weapon did not spawn bullet into game root")
    else:
        bullet.global_position = Vector2(360, -200)
        await tree.process_frame
        if is_instance_valid(bullet) and bullet.get_parent() != null:
            failures.append("player bullet was not reclaimed after leaving the screen")

    var bullet_scene := load("res://scenes/projectiles/player_bullet.tscn")
    var enemy_scene := load("res://scenes/enemies/enemy_base.tscn")
    if bullet_scene == null or enemy_scene == null:
        failures.append("projectile regression harness missing bullet or enemy scene")
    else:
        var bullet_probe: Node = bullet_scene.instantiate()
        if not _has_visible_visual(bullet_probe):
            failures.append("player bullet scene has no visible placeholder")
        bullet_probe.free()

        var enemy_probe: Node = enemy_scene.instantiate()
        if not _has_visible_visual(enemy_probe):
            failures.append("enemy scene has no visible placeholder")
        enemy_probe.free()

        var pierce_bullet: Area2D = bullet_scene.instantiate()
        pierce_bullet.name = "PlayerBulletPierce"
        pierce_bullet.speed = 0.0
        pierce_bullet.remaining_pierce = 1
        pierce_bullet.global_position = Vector2(320, 320)
        game_root.add_child(pierce_bullet)

        var pierce_enemy = enemy_scene.instantiate()
        pierce_enemy.name = "PierceEnemy"
        pierce_enemy.move_speed = 0.0
        pierce_enemy.max_hp = 2
        pierce_enemy.hp = 2
        pierce_enemy.global_position = Vector2(320, 320)
        game_root.add_child(pierce_enemy)
        await tree.process_frame

        if not is_instance_valid(pierce_bullet) or pierce_bullet.get_parent() == null:
            failures.append("pierce bullet did not survive its first hit")
        elif int(pierce_bullet.remaining_pierce) != 0:
            failures.append("pierce bullet did not spend one pierce charge")

        var ricochet_bullet: Area2D = bullet_scene.instantiate()
        ricochet_bullet.name = "PlayerBulletRicochet"
        ricochet_bullet.speed = 0.0
        ricochet_bullet.remaining_ricochet = 1
        ricochet_bullet.direction = Vector2.UP
        ricochet_bullet.global_position = Vector2(420, 320)
        game_root.add_child(ricochet_bullet)

        var first_enemy = enemy_scene.instantiate()
        first_enemy.name = "RicochetEnemyA"
        first_enemy.move_speed = 0.0
        first_enemy.max_hp = 2
        first_enemy.hp = 2
        first_enemy.global_position = Vector2(420, 320)
        game_root.add_child(first_enemy)

        var second_enemy = enemy_scene.instantiate()
        second_enemy.name = "RicochetEnemyB"
        second_enemy.move_speed = 0.0
        second_enemy.max_hp = 2
        second_enemy.hp = 2
        second_enemy.global_position = Vector2(500, 320)
        game_root.add_child(second_enemy)
        await tree.process_frame

        if not is_instance_valid(ricochet_bullet) or ricochet_bullet.get_parent() == null:
            failures.append("ricochet bullet did not survive to redirect after its first hit")
        elif int(ricochet_bullet.remaining_ricochet) != 0:
            failures.append("ricochet bullet did not spend one ricochet charge")
        elif ricochet_bullet.direction.dot((second_enemy.global_position - ricochet_bullet.global_position).normalized()) < 0.8:
            failures.append("ricochet bullet did not redirect toward a new target")

    var pickup_scene := load("res://scenes/pickups/xp_pickup.tscn")
    if pickup_scene == null:
        failures.append("xp pickup scene missing from magnetism harness")
    else:
        var base_pickup = pickup_scene.instantiate()
        base_pickup.drift_speed = 0.0
        base_pickup.absorb_speed = 0.0
        base_pickup.global_position = runtime_player.global_position + Vector2(210, 0)
        game_root.add_child(base_pickup)
        await tree.process_frame
        if base_pickup.target != null:
            failures.append("xp pickup absorbed before magnetism upgrade")
        base_pickup.queue_free()
        await tree.process_frame

        player_build.apply_upgrade("magnetism")
        var magnetized_pickup = pickup_scene.instantiate()
        magnetized_pickup.drift_speed = 0.0
        magnetized_pickup.absorb_speed = 0.0
        magnetized_pickup.global_position = runtime_player.global_position + Vector2(210, 0)
        game_root.add_child(magnetized_pickup)
        await tree.process_frame
        if magnetized_pickup.target == null:
            failures.append("magnetism upgrade did not change xp pickup absorb behavior")

    var enemy_bullet_scene := load("res://scenes/projectiles/enemy_bullet.tscn")
    if enemy_bullet_scene == null:
        failures.append("enemy bullet scene missing")
    else:
        var enemy_bullet_probe: Node = enemy_bullet_scene.instantiate()
        if not _has_visible_visual(enemy_bullet_probe):
            failures.append("enemy bullet scene has no visible placeholder")
        enemy_bullet_probe.free()

        var ranged_enemy = enemy_scene.instantiate()
        ranged_enemy.name = "RangedEnemy"
        ranged_enemy.configure_from_wave(
            "turret_medium",
            {
                "move_speed": 0.0,
                "max_hp": 4,
                "xp_value": 0,
                "fire_interval": 0.01,
                "bullet_speed": 0.0
            },
            pickup_scene,
            runtime_player.global_position + Vector2(0, -160),
            1.0
        )
        game_root.add_child(ranged_enemy)
        await tree.process_frame

        if not ranged_enemy.has_method("fire_at_target"):
            failures.append("ranged enemy fire hook missing")
        else:
            var enemy_bullet: Area2D = ranged_enemy.fire_at_target(runtime_player.global_position)
            if enemy_bullet == null:
                failures.append("ranged enemy did not spawn an enemy bullet")
            else:
                var hp_before := 0
                var live_run_state := game_root.get_node_or_null("/root/RunState")
                if live_run_state == null:
                    failures.append("enemy bullet threat harness missing live run state")
                else:
                    hp_before = int(live_run_state.hp)
                    enemy_bullet.global_position = runtime_player.global_position
                    await tree.process_frame
                    if int(live_run_state.hp) >= hp_before:
                        failures.append("enemy bullet did not threaten the player loop")

        var special_ranged_scenes := {
            "EliteSwordwheel": load("res://scenes/enemies/elite_swordwheel.tscn"),
            "EliteThunderSigils": load("res://scenes/enemies/elite_thunder_sigils.tscn"),
            "BossSwordDemon": load("res://scenes/bosses/boss_sword_demon.tscn"),
            "BossFallenImmortal": load("res://scenes/bosses/boss_fallen_immortal.tscn")
        }
        for enemy_name in special_ranged_scenes.keys():
            var special_scene: PackedScene = special_ranged_scenes[enemy_name]
            if special_scene == null:
                failures.append("%s scene missing from ranged pressure harness" % enemy_name)
                continue
            var special_enemy: Area2D = special_scene.instantiate()
            special_enemy.name = enemy_name
            game_root.add_child(special_enemy)
            await tree.process_frame
            if special_enemy.get("fire_interval") == null or float(special_enemy.get("fire_interval")) <= 0.0:
                failures.append("%s has no configured ranged cadence" % enemy_name)
            else:
                special_enemy.set("fire_cooldown", 0.0)
                special_enemy._process(0.05)
                var special_bullet: Area2D = special_enemy.fire_at_target(runtime_player.global_position)
                if special_bullet == null or special_bullet.get_parent() != game_root:
                    failures.append("%s did not produce automatic projectile pressure" % enemy_name)
            special_enemy.queue_free()
            await tree.process_frame

        var visual_hit_scenes := {
            "EnemyBase": enemy_scene,
            "EliteSwordwheel": special_ranged_scenes["EliteSwordwheel"],
            "EliteThunderSigils": special_ranged_scenes["EliteThunderSigils"],
            "BossSwordDemon": special_ranged_scenes["BossSwordDemon"],
            "BossFallenImmortal": special_ranged_scenes["BossFallenImmortal"]
        }
        for enemy_name in visual_hit_scenes.keys():
            var visual_scene: PackedScene = visual_hit_scenes[enemy_name]
            if visual_scene == null:
                failures.append("%s scene missing from visual hit radius harness" % enemy_name)
                continue
            var visual_enemy: Area2D = visual_scene.instantiate()
            visual_enemy.name = "%sVisualHitProbe" % enemy_name
            game_root.add_child(visual_enemy)
            await _assert_enemy_hit_radius_matches_visual(visual_enemy, enemy_name, failures)
            visual_enemy.queue_free()
            await tree.process_frame

    game_root.queue_free()
    await tree.process_frame
    run_state.free()

    return failures
