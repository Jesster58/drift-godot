extends Node2D

# Godot owns input and presentation. DriftFlight owns every gameplay decision.
signal frame_changed(data: PackedInt32Array)
enum Mode { TITLE, PLAY, PAUSE, LOST, WON }
const DT := 0.05
var mode := Mode.TITLE
var flight := DriftFlight.new()
var data := PackedInt32Array()
var accumulator := 0.0
var automatic := false
var best := 0
var pending_dir := 0
var pending_shot := false
var record := ConfigFile.new()
var persist := true

func _ready() -> void:
    _bind("left_lane", [KEY_A, KEY_LEFT], JOY_BUTTON_DPAD_LEFT)
    _bind("right_lane", [KEY_D, KEY_RIGHT], JOY_BUTTON_DPAD_RIGHT)
    _bind("blast", [KEY_SPACE], JOY_BUTTON_A)
    _bind("launch", [KEY_ENTER, KEY_KP_ENTER], JOY_BUTTON_START)
    _bind("automatic", [KEY_F], JOY_BUTTON_X)
    _bind("pause_game", [KEY_P, KEY_ESCAPE], JOY_BUTTON_Y)
    _bind("step_game", [KEY_N], JOY_BUTTON_RIGHT_SHOULDER)
    _bind("restart", [KEY_R], JOY_BUTTON_BACK)
    if persist and record.load("user://flight.cfg") == OK:
        best = int(record.get_value("flight", "best", 0))
    frame_changed.connect($Field.accept)
    frame_changed.connect($Console.accept)
    refresh()

func _bind(action: String, keys: Array, button: int) -> void:
    if InputMap.has_action(action):
        return
    InputMap.add_action(action)
    for code in keys:
        var key := InputEventKey.new()
        key.keycode = code
        InputMap.action_add_event(action, key)
    var pad := InputEventJoypadButton.new()
    pad.button_index = button
    InputMap.action_add_event(action, pad)

func refresh() -> void:
    data = flight.snapshot()
    frame_changed.emit(data)

func start(paused := false) -> void:
    flight = DriftFlight.new()
    automatic = false
    change_mode(Mode.PAUSE if paused else Mode.PLAY)
    refresh()

func change_mode(next: int) -> void:
    mode = next
    accumulator = 0.0
    pending_dir = 0
    pending_shot = false
    if mode != Mode.PLAY:
        save_record()
    queue_redraw()
    $Field.queue_redraw()
    $Console.queue_redraw()

func _notification(what: int) -> void:
    if what == NOTIFICATION_APPLICATION_FOCUS_OUT and mode == Mode.PLAY:
        change_mode(Mode.PAUSE)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        if mode == Mode.TITLE and Rect2(184, 442, 256, 48).has_point(event.position):
            start()
        return
    if event.is_echo() or not event.is_pressed():
        return
    if event is InputEventKey and event.keycode == KEY_Q:
        change_mode(Mode.PAUSE)
        get_tree().quit()
        return
    if mode in [Mode.TITLE, Mode.LOST, Mode.WON]:
        if event.is_action_pressed("launch") or event.is_action_pressed("restart"):
            start()
        elif event.is_action_pressed("step_game"):
            start(true)
        return
    if event.is_action_pressed("pause_game") or event.is_action_pressed("launch"):
        change_mode(Mode.PAUSE if mode == Mode.PLAY else Mode.PLAY)
    elif event.is_action_pressed("automatic"):
        automatic = not automatic
        $Console.queue_redraw()
    elif event.is_action_pressed("restart") and mode == Mode.PAUSE:
        start()
    else:
        # Latch fast taps that start and finish between two simulation ticks.
        var direction := int(event.is_action_pressed("right_lane")) - int(event.is_action_pressed("left_lane"))
        var shot := event.is_action_pressed("blast")
        if mode == Mode.PAUSE:
            if direction or shot or event.is_action_pressed("step_game"):
                advance(direction, shot)
        elif direction or shot:
            if direction:
                pending_dir = direction
            pending_shot = pending_shot or shot

func _physics_process(delta: float) -> void:
    if mode != Mode.PLAY:
        return
    accumulator = minf(accumulator + delta, 3.0 * DT)
    while accumulator + 0.000001 >= DT and mode == Mode.PLAY:
        accumulator -= DT
        var held := int(Input.is_action_pressed("right_lane")) - int(Input.is_action_pressed("left_lane"))
        advance(pending_dir if pending_dir else held, pending_shot or Input.is_action_pressed("blast"))
        pending_dir = 0
        pending_shot = false

func advance(direction: int, fire: bool) -> void:
    flight.advance(direction, fire or automatic)
    refresh()
    best = maxi(best, data[2])
    if data[1] == 0:
        change_mode(Mode.LOST)
    elif data[6] == 1:
        change_mode(Mode.WON)

func _exit_tree() -> void:
    save_record()

func save_record() -> void:
    # OS close can bypass Q. Save a new record even in the middle of a flight.
    if persist and best > int(record.get_value("flight", "best", 0)):
        record.set_value("flight", "best", best)
        if record.save("user://flight.cfg") != OK:
            push_warning("Could not save the personal best")
