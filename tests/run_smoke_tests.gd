extends SceneTree

const TESTS := [
    preload("res://tests/test_bootstrap.gd")
]

func _init() -> void:
    var failures: Array[String] = []
    for test_script in TESTS:
        var test = test_script.new()
        failures.append_array(test.run())

    if failures.is_empty():
        print("PASS bootstrap")
        quit(0)
        return

    for failure in failures:
        push_error(failure)
    quit(1)
