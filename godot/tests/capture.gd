extends SceneTree

func _initialize() -> void:
    run.call_deferred()

func run() -> void:
    var scene = load("res://scenes/patrol.tscn").instantiate()
    scene.persist = false
    root.add_child(scene)
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../docs/title.png")
    scene.start(true)
    for i in 66:
        scene.advance(0, true)
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../docs/flight.png")
    quit()
