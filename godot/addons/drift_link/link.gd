@tool
extends EditorPlugin

# The stdio server and this editor share a local mailbox, never a TCP listener.
# Process only known verbs and direct scene descendants. No eval or shell.
const BOX := "res://.godot/drift_link"
var timer: Timer

func _enter_tree() -> void:
    if DisplayServer.get_name() == "headless":
        return
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(BOX))
    timer = Timer.new()
    add_child(timer)
    timer.timeout.connect(poll)
    timer.start(0.2)

func _exit_tree() -> void:
    if is_instance_valid(timer):
        timer.queue_free()

func poll() -> void:
    var dir := DirAccess.open(BOX)
    if not dir:
        return
    for name in dir.get_files():
        if not name.ends_with(".req"):
            continue
        var path := BOX.path_join(name)
        var msg = JSON.parse_string(FileAccess.get_file_as_string(path))
        dir.remove(name)
        if not msg is Dictionary or absf(Time.get_unix_time_from_system() - float(msg.get("time", 0))) > 5:
            continue
        var result := dispatch(msg)
        var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
        if file:
            file.store_string(JSON.stringify(result))
            file.close()
            dir.rename(name + ".tmp", name + ".out")

func describe(node: Node, root: Node) -> Dictionary:
    var children := []
    for child in node.get_children():
        children.append(describe(child, root))
    var script = node.get_script()
    return {"path": str(root.get_path_to(node)), "type": node.get_class(),
        "script": script.resource_path if script else "", "children": children}

func dispatch(msg: Dictionary) -> Dictionary:
    var root := EditorInterface.get_edited_scene_root()
    if not root or root.scene_file_path != "res://scenes/patrol.tscn":
        return {"error": "Open the Patrol scene in the Drift II editor."}
    match msg.get("action"):
        "inspect":
            return {"scene": root.scene_file_path, "tree": describe(root, root),
                "playing": EditorInterface.is_playing_scene()}
        "select":
            var path := str(msg.get("path"))
            if path not in [".", "Console", "Horizon", "Field"]:
                return {"error": "Choose ., Console, Horizon or Field."}
            var node := root.get_node_or_null(NodePath(path))
            if not node:
                return {"error": "Missing node"}
            var selection := EditorInterface.get_selection()
            selection.clear()
            selection.add_node(node)
            EditorInterface.edit_node(node)
            return {"selected": path}
        "play":
            if not EditorInterface.is_playing_scene():
                EditorInterface.play_main_scene()
            return {"requested": "play"}
        "stop":
            EditorInterface.stop_playing_scene()
            return {"requested": "stop"}
    return {"error": "Unknown action"}
