extends RefCounted

var tree: SceneTree

func run() -> Array[String]:
    var failures: Array[String] = []
    var upgrade_catalog: Node = Engine.get_main_loop().root.get_node_or_null("UpgradeCatalog")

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

    var run_state: Node = Engine.get_main_loop().root.get_node_or_null("RunState")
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

    return failures
