extends RefCounted

func run() -> Array[String]:
    var failures: Array[String] = []

    if not FileAccess.file_exists("res://project.godot"):
        failures.append("project.godot missing")

    if not FileAccess.file_exists("res://autoloads/run_state.gd"):
        failures.append("autoloads/run_state.gd missing")

    if not ProjectSettings.has_setting("autoload/RunState"):
        failures.append("RunState autoload missing")

    return failures
