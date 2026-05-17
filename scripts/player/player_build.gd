extends Node

var stacks := {}

func apply_upgrade(id: String) -> void:
    stacks[id] = stacks.get(id, 0) + 1

func get_upgrade_stack(id: String) -> int:
    return stacks.get(id, 0)

func has_upgrade(id: String) -> bool:
    return int(stacks.get(id, 0)) > 0
