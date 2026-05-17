extends Node

const ThunderSpellScript := preload("res://scripts/spells/thunder_spell.gd")
const FlameTalismanSpellScript := preload("res://scripts/spells/flame_talisman_spell.gd")
const FrostTalismanSpellScript := preload("res://scripts/spells/frost_talisman_spell.gd")
const SwordRingSpellScript := preload("res://scripts/spells/sword_ring_spell.gd")
const ShadowCloneSpellScript := preload("res://scripts/spells/shadow_clone_spell.gd")

var stacks := {}
var spell_nodes := {}

func _ready() -> void:
    _sync_weapon()
    _sync_spells()

func apply_upgrade(id: String) -> void:
    stacks[id] = get_upgrade_stack(id) + 1
    _apply_run_state_upgrade(id)
    _sync_weapon()
    _sync_spells()

func get_stack(id: String) -> int:
    return get_upgrade_stack(id)

func get_upgrade_stack(id: String) -> int:
    return int(stacks.get(id, 0))

func has_upgrade(id: String) -> bool:
    return get_upgrade_stack(id) > 0

func _apply_run_state_upgrade(id: String) -> void:
    var run_state := get_node_or_null("/root/RunState")
    if run_state == null:
        return

    match id:
        "life_return":
            run_state.hp = min(run_state.hp + 1, run_state.max_hp)
        "bulwark":
            run_state.max_hp += 1
            run_state.hp += 1
        "phoenix_aegis":
            run_state.max_hp += 2
            run_state.hp = min(run_state.hp + 2, run_state.max_hp)
        "jade_aegis":
            run_state.max_hp += 1
            run_state.hp = min(run_state.hp + 1, run_state.max_hp)
        _:
            pass

func _sync_weapon() -> void:
    var player := get_parent()
    if player == null:
        return
    var weapon := player.get_node_or_null("Weapon")
    if weapon != null and weapon.has_method("refresh_from_build"):
        weapon.refresh_from_build()

func _sync_spells() -> void:
    _sync_spell("thunder_call", "ThunderSpell", ThunderSpellScript)
    _sync_spell("flame_talisman", "FlameTalismanSpell", FlameTalismanSpellScript)
    _sync_spell("frost_talisman", "FrostTalismanSpell", FrostTalismanSpellScript)
    _sync_spell("sword_ring", "SwordRingSpell", SwordRingSpellScript)
    _sync_spell("shadow_clone", "ShadowCloneSpell", ShadowCloneSpellScript)

func _sync_spell(upgrade_id: String, node_name: String, script_resource: GDScript) -> void:
    if has_upgrade(upgrade_id):
        if spell_nodes.has(upgrade_id):
            return
        var player := get_parent()
        if player == null:
            return
        var spell = script_resource.new()
        spell.name = node_name
        player.add_child(spell)
        spell_nodes[upgrade_id] = spell
        return

    if not spell_nodes.has(upgrade_id):
        return
    var stale_spell: Node = spell_nodes[upgrade_id]
    spell_nodes.erase(upgrade_id)
    if is_instance_valid(stale_spell):
        stale_spell.queue_free()
