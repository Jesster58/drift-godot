extends SceneTree

func _initialize() -> void:
    run.call_deferred()

func run() -> void:
    var scene = load("res://scenes/patrol.tscn").instantiate()
    scene.persist = false
    root.add_child(scene)
    tap(scene, KEY_N)
    if scene.data.size() != 14 or scene.data[0] != 8:
        return fail("Opening formation")
    tap(scene, KEY_SPACE)
    for i in 13:
        tap(scene, KEY_N)
    if scene.data[2] != 10 or scene.data[4] != 14:
        return fail("First hit")
    for i in 40:
        tap(scene, KEY_N)
    if scene.data[2] != 35 or scene.data[5] != 1:
        return fail("Cell pickup")
    var locked := false
    for i in range(10, scene.data.size(), 4):
        if scene.data[i] == 5 and scene.data[i + 3] == 8:
            locked = true
    if not locked:
        return fail("Missing aimed shot")
    tap(scene, KEY_LEFT)
    if scene.data[0] != 7 or scene.mode != scene.Mode.PAUSE:
        return fail("Left step")
    for i in 13:
        tap(scene, KEY_N)
    if scene.data[1] != 3 or scene.data[5] != 1:
        return fail("Dodging the first volley")
    tap(scene, KEY_R)
    if scene.mode != scene.Mode.PLAY or scene.data[2] != 0:
        return fail("Restart")
    tap(scene, KEY_F)
    scene._physics_process(0.05)
    if scene.data[8] != 4:
        return fail("Auto fire")
    print("PASS: scene, native formation, tick 14 hit, tick 54 shield")
    scene.free()
    quit()

func fail(reason: String) -> void:
    push_error(reason)
    quit(1)

func tap(scene: Node, key: Key) -> void:
    var event := InputEventKey.new()
    event.keycode = key
    event.pressed = true
    scene._unhandled_input(event)
