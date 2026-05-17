extends RefCounted

const OPENING_WINDOW_SECONDS := 60.0
const FIRST_ELITE_TIME_SECONDS := 170.0
const MAX_OPENING_WAVE_GAP_SECONDS := 8.0
const MIN_OPENING_WAVES := 8
const MIN_OPENING_ENEMIES := 38
const MIN_PRE_ELITE_WAVES := 20

func run() -> Array[String]:
    var failures: Array[String] = []
    var wave_catalog_script := load("res://autoloads/wave_catalog.gd")
    var wave_catalog: Node = null if wave_catalog_script == null else wave_catalog_script.new()
    if wave_catalog == null or not wave_catalog.has_method("get_mvp_timeline"):
        failures.append("pacing probe could not load wave catalog")
        return failures

    var timeline: Array = wave_catalog.get_mvp_timeline()
    var opening_waves := 0
    var opening_enemies := 0
    var pre_elite_waves := 0
    var max_gap := 0.0
    var previous_wave_time := -1.0

    for entry in timeline:
        if String(entry.get("kind", "")) != "normal_wave":
            continue
        var time := float(entry.get("time", 0.0))
        if time > FIRST_ELITE_TIME_SECONDS:
            continue
        if previous_wave_time >= 0.0:
            max_gap = max(max_gap, time - previous_wave_time)
        previous_wave_time = time
        pre_elite_waves += 1
        if time <= OPENING_WINDOW_SECONDS:
            opening_waves += 1
            opening_enemies += int(entry.get("count", 0))

    if opening_waves < MIN_OPENING_WAVES:
        failures.append("opening minute has only %d waves; expected at least %d" % [opening_waves, MIN_OPENING_WAVES])
    if opening_enemies < MIN_OPENING_ENEMIES:
        failures.append("opening minute spawns only %d enemies; expected at least %d" % [opening_enemies, MIN_OPENING_ENEMIES])
    if pre_elite_waves < MIN_PRE_ELITE_WAVES:
        failures.append("pre-elite segment has only %d waves; expected at least %d" % [pre_elite_waves, MIN_PRE_ELITE_WAVES])
    if max_gap > MAX_OPENING_WAVE_GAP_SECONDS:
        failures.append("pre-elite wave gap is %.1fs; expected at most %.1fs" % [max_gap, MAX_OPENING_WAVE_GAP_SECONDS])

    wave_catalog.free()
    return failures
