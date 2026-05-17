extends Node

const UPGRADE_DEFS := {
    "split_blade": {"rarity": "common", "group": "weapon", "prerequisites": []},
    "wide_arc": {"rarity": "common", "group": "weapon", "prerequisites": ["split_blade"]},
    "multi_strike": {"rarity": "rare", "group": "weapon", "prerequisites": ["split_blade"]},
    "rapid_reload": {"rarity": "common", "group": "weapon", "prerequisites": []},
    "heavy_rounds": {"rarity": "common", "group": "weapon", "prerequisites": []},
    "pierce_rounds": {"rarity": "rare", "group": "weapon", "prerequisites": []},
    "ricochet_rounds": {"rarity": "rare", "group": "weapon", "prerequisites": ["pierce_rounds"]},
    "twin_barrel": {"rarity": "epic", "group": "weapon", "prerequisites": ["multi_strike"]},
    "thunder_call": {"rarity": "rare", "group": "spell", "prerequisites": []},
    "storm_drum": {"rarity": "rare", "group": "spell", "prerequisites": ["thunder_call"]},
    "chain_voltage": {"rarity": "epic", "group": "spell", "prerequisites": ["thunder_call"]},
    "flame_talisman": {"rarity": "rare", "group": "spell", "prerequisites": []},
    "talisman_forge": {"rarity": "rare", "group": "spell", "prerequisites": ["flame_talisman"]},
    "frost_talisman": {"rarity": "rare", "group": "spell", "prerequisites": []},
    "frostbite_seal": {"rarity": "rare", "group": "spell", "prerequisites": ["frost_talisman"]},
    "sword_ring": {"rarity": "rare", "group": "spell", "prerequisites": []},
    "ring_forge": {"rarity": "epic", "group": "spell", "prerequisites": ["sword_ring"]},
    "shadow_clone": {"rarity": "rare", "group": "spell", "prerequisites": []},
    "mirror_arsenal": {"rarity": "rare", "group": "spell", "prerequisites": ["shadow_clone"]},
    "echo_trigger": {"rarity": "epic", "group": "spell", "prerequisites": ["shadow_clone"]},
    "life_return": {"rarity": "common", "group": "survival", "prerequisites": []},
    "bulwark": {"rarity": "common", "group": "survival", "prerequisites": []},
    "magnetism": {"rarity": "common", "group": "resource", "prerequisites": []},
    "overclock": {"rarity": "rare", "group": "resource", "prerequisites": []},
    "co_resonance": {"rarity": "core", "group": "boss_pool", "prerequisites": ["thunder_call", "sword_ring"]},
    "thunder_echo": {"rarity": "core", "group": "boss_pool", "prerequisites": ["thunder_call"]},
    "phoenix_aegis": {"rarity": "core", "group": "boss_pool", "prerequisites": ["flame_talisman"]},
    "shadow_sync": {"rarity": "core", "group": "boss_pool", "prerequisites": ["shadow_clone"]},
    "jade_aegis": {"rarity": "core", "group": "boss_pool", "prerequisites": []},
    "astral_forge": {"rarity": "core", "group": "boss_pool", "prerequisites": []}
}

const BOSS_REWARD_POOL: Array[String] = [
    "co_resonance",
    "thunder_echo",
    "phoenix_aegis",
    "shadow_sync"
]

const BOSS_FALLBACK_POOL: Array[String] = [
    "jade_aegis",
    "astral_forge"
]

func get_regular_choices(selected: Array, run_time: float) -> Array[String]:
    var _unused_run_time := run_time
    var available: Array[String] = []
    for id in UPGRADE_DEFS.keys():
        if selected.has(id):
            continue
        var definition: Dictionary = UPGRADE_DEFS[id]
        if String(definition.get("group", "")) == "boss_pool":
            continue
        if not _prerequisites_met(definition, selected):
            continue
        available.append(id)
    available.shuffle()
    return available.slice(0, min(3, available.size()))

func get_boss_reward_choices(selected: Array) -> Array[String]:
    var pool: Array[String] = BOSS_REWARD_POOL.filter(func(id: String) -> bool:
        if selected.has(id):
            return false
        var definition: Dictionary = UPGRADE_DEFS.get(id, {})
        return _prerequisites_met(definition, selected)
    ) as Array[String]
    if not pool.is_empty():
        pool.shuffle()
        return pool.slice(0, min(3, pool.size()))
    pool = BOSS_FALLBACK_POOL.filter(func(id: String) -> bool:
        return not selected.has(id)
    ) as Array[String]
    if pool.is_empty():
        return []
    pool.shuffle()
    return pool.slice(0, min(3, pool.size()))

func get_upgrade_definition(id: String) -> Dictionary:
    return UPGRADE_DEFS.get(id, {})

func _prerequisites_met(definition: Dictionary, selected: Array) -> bool:
    var prerequisites: Array = definition.get("prerequisites", [])
    for prerequisite in prerequisites:
        if not selected.has(prerequisite):
            return false
    return true
