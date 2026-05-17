extends SceneTree

const TESTS := [
    preload("res://tests/test_bootstrap.gd"),
    preload("res://tests/test_player_loop.gd")
]

func _init() -> void:
    var failures: Array[String] = []
    for test_script in TESTS:
        var test = test_script.new()
        var test_failures: Array[String] = test.run()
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
