extends Node

signal elite_prep_entered
signal boss_prep_entered
signal final_boss_prep_entered

var timeline: Array = []
var elapsed := 0.0
var next_event_index := 0

func _ready() -> void:
    var wave_catalog := get_node_or_null("/root/WaveCatalog")
    if wave_catalog != null and wave_catalog.has_method("get_mvp_timeline"):
        timeline = wave_catalog.get_mvp_timeline()

func _process(delta: float) -> void:
    var run_state := get_node_or_null("/root/RunState")
    if run_state != null and run_state.has_method("allows_normal_wave_spawns"):
        if not run_state.allows_normal_wave_spawns():
            return

    elapsed += delta
    while next_event_index < timeline.size():
        var entry: Dictionary = timeline[next_event_index]
        if float(entry.get("time", INF)) > elapsed:
            return

        next_event_index += 1
        match String(entry.get("kind", "")):
            "elite_prep":
                elite_prep_entered.emit()
            "boss_prep":
                boss_prep_entered.emit()
            "final_boss_prep":
                final_boss_prep_entered.emit()
            _:
                pass
