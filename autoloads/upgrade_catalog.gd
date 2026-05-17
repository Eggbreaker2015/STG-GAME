extends Node

const REGULAR_UPGRADES := {
    "split_blade": {"rarity": "common", "group": "weapon"},
    "multi_strike": {"rarity": "rare", "group": "weapon"},
    "thunder_call": {"rarity": "rare", "group": "spell"},
    "life_return": {"rarity": "common", "group": "survival"},
    "co_resonance": {"rarity": "core", "group": "boss_pool"}
}

func get_regular_choices(selected: Array, run_time: float) -> Array[String]:
    var _unused_run_time := run_time
    var pool: Array[String] = ["split_blade", "multi_strike", "thunder_call", "life_return"]
    var available: Array[String] = []
    for id in pool:
        if not selected.has(id):
            available.append(id)
    available.shuffle()
    return available.slice(0, 3)
