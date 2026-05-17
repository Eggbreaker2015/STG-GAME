extends RefCounted

var tree: SceneTree

func run() -> Array[String]:
    var failures: Array[String] = []
    var upgrade_catalog_script := load("res://autoloads/upgrade_catalog.gd")
    var upgrade_catalog: Node = null if upgrade_catalog_script == null else upgrade_catalog_script.new()

    if upgrade_catalog == null or not upgrade_catalog.has_method("get_regular_choices"):
        failures.append("upgrade catalog missing regular choice builder")
        return failures

    var choices: Array[String] = upgrade_catalog.get_regular_choices([], 0.0)
    if choices.size() != 3:
        failures.append("regular upgrade choice count is not 3")

    var prerequisite_choices: Array[String] = upgrade_catalog.get_regular_choices(["thunder_call", "life_return"], 400.0)
    if prerequisite_choices.has("multi_strike"):
        failures.append("prerequisite weapon card leaked before unlock")

    var gated_choices: Array[String] = upgrade_catalog.get_regular_choices(["thunder_call"], 400.0)
    if gated_choices.has("co_resonance"):
        failures.append("boss-only core card leaked into regular pool")

    if not upgrade_catalog.has_method("get_boss_reward_choices"):
        failures.append("upgrade catalog missing boss reward builder")
        return failures

    var starter_boss_rewards: Array[String] = upgrade_catalog.get_boss_reward_choices([])
    if starter_boss_rewards.is_empty():
        failures.append("stage boss reward flow produced no boss rewards for an empty starter build")
    elif starter_boss_rewards.any(func(id: String) -> bool:
        return String(upgrade_catalog.get_upgrade_definition(id).get("group", "")) != "boss_pool"
    ):
        failures.append("stage boss reward fallback leaked regular upgrades instead of boss-only rewards")

    var thunder_only_rewards: Array[String] = upgrade_catalog.get_boss_reward_choices(["thunder_call"])
    if thunder_only_rewards.size() != 1 or not thunder_only_rewards.has("thunder_echo"):
        failures.append("boss reward pool did not filter to eligible thunder reward")

    var dual_spell_rewards: Array[String] = upgrade_catalog.get_boss_reward_choices(["thunder_call", "sword_ring"])
    if dual_spell_rewards.has("phoenix_aegis") or dual_spell_rewards.has("shadow_sync"):
        failures.append("boss reward pool leaked cards without satisfied prerequisites")
    if dual_spell_rewards.has("co_resonance") == false:
        failures.append("boss reward pool hid an eligible core reward")

    var exhausted_boss_rewards: Array[String] = upgrade_catalog.get_boss_reward_choices([
        "thunder_call",
        "sword_ring",
        "co_resonance"
    ])
    if exhausted_boss_rewards.has("co_resonance"):
        failures.append("boss reward pool returned an already selected core reward")

    var exhausted_core_build: Array[String] = [
        "thunder_call",
        "sword_ring",
        "flame_talisman",
        "shadow_clone",
        "co_resonance",
        "thunder_echo",
        "phoenix_aegis",
        "shadow_sync"
    ]
    var fallback_rewards: Array[String] = upgrade_catalog.get_boss_reward_choices(exhausted_core_build)
    if fallback_rewards.is_empty():
        failures.append("stage boss reward flow produced no fallback reward when boss pool was exhausted")
    elif fallback_rewards.any(func(id: String) -> bool: return exhausted_core_build.has(id)):
        failures.append("stage boss fallback reward offered an already selected upgrade")

    await tree.process_frame
    var run_state: Node = tree.root.get_node_or_null("RunState")
    var popup_scene: PackedScene = load("res://scenes/ui/upgrade_popup.tscn")
    if run_state == null or popup_scene == null:
        failures.append("upgrade popup regression harness missing")
        return failures

    var popup: Control = popup_scene.instantiate()
    tree.root.add_child(popup)
    await tree.process_frame

    run_state.phase = "upgrade"
    tree.paused = true
    var exhausted_choices: Array[String] = []
    popup.show_choices(exhausted_choices)

    if run_state.phase != "normal":
        failures.append("empty upgrade choice fallback did not restore normal phase")
    if tree.paused:
        failures.append("empty upgrade choice fallback did not resume tree")

    popup.queue_free()
    await tree.process_frame
    tree.paused = false
    upgrade_catalog.free()

    return failures
