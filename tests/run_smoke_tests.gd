extends SceneTree

const TESTS := [
    preload("res://tests/test_bootstrap.gd"),
    preload("res://tests/test_player_loop.gd"),
    preload("res://tests/test_wave_flow.gd"),
    preload("res://tests/test_pacing_probe.gd"),
    preload("res://tests/test_upgrade_catalog.gd")
]

func _init() -> void:
    await _run_tests()

func _run_tests() -> void:
    var failures: Array[String] = []
    for test_script in TESTS:
        var test = test_script.new()
        for property_info in test.get_property_list():
            if property_info.name == "tree":
                test.set("tree", self)
                break
        var test_failures: Array[String] = await test.run()
        if test_failures.is_empty():
            print("PASS ", test_script.resource_path.get_file().trim_suffix(".gd").trim_prefix("test_"))
        else:
            failures.append_array(test_failures)

    if failures.is_empty():
        quit(0)
        return

    for failure in failures:
        push_error(failure)
    quit(1)
