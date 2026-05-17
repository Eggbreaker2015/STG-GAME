extends RefCounted

func run() -> Array[String]:
    var failures: Array[String] = []
    var upgrade_catalog: Node = Engine.get_main_loop().root.get_node_or_null("UpgradeCatalog")

    if upgrade_catalog == null or not upgrade_catalog.has_method("get_regular_choices"):
        failures.append("upgrade catalog missing regular choice builder")
        return failures

    var choices: Array[String] = upgrade_catalog.get_regular_choices([], 0.0)
    if choices.size() != 3:
        failures.append("regular upgrade choice count is not 3")

    return failures
