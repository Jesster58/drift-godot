extends SceneTree

func _initialize() -> void:
    run.call_deferred()

func run() -> void:
    var scene = load("res://scenes/patrol.tscn").instantiate()
    scene.best = 0
    root.add_child(scene)
    scene.start(true)
    if scene.data.size() != 30 or scene.data[0] != 8:
        return fail("Opening formation")
    scene.advance(0, true)
    for i in 13:
        scene.advance(0, false)
    if scene.data[2] != 10 or scene.data[4] != 14:
        return fail("First hit")
    for i in 40:
        scene.advance(0, false)
    if scene.data[2] != 35 or scene.data[5] != 1:
        return fail("Cell pickup")
    print("PASS: scene, native formation, tick 14 hit, tick 54 shield")
    scene.best = 0
    scene.free()
    quit()

func fail(reason: String) -> void:
    push_error(reason)
    quit(1)
