@tool
extends Node2D

const WHITE := Color("ecf1ff")
const GREY := Color("99aacf")
const MINT := Color("67f8d4")
var data := PackedInt32Array()
@onready var game = get_parent()

func _ready() -> void:
    if Engine.is_editor_hint():
        data = PackedInt32Array([8, 3, 0, 1, 0, 0, 0, 1, 0, 1])

func accept(next: PackedInt32Array) -> void:
    data = next
    queue_redraw()

func text(x: int, y: int, s: String, color := WHITE, size := 16) -> void:
    draw_string(ThemeDB.fallback_font, Vector2(x, y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func _draw() -> void:
    if data.is_empty():
        return
    draw_rect(Rect2(624, 0, 336, 640), Color("0d142b"))
    draw_rect(Rect2(624, 0, 2, 640), Color("263451"))
    text(660, 49, "D R I F T   /   I I", MINT, 20)
    text(660, 91, "SCORE", GREY, 13)
    text(658, 137, "%06d" % data[2], WHITE, 44)
    text(660, 166, "PERSONAL BEST     %06d" % (0 if Engine.is_editor_hint() else game.best), GREY, 14)
    for y in [192, 359, 526]:
        draw_rect(Rect2(660, y, 264, 1), Color("304064"))
    text(660, 228, "HULL", GREY, 14)
    for i in 3:
        draw_rect(Rect2(797 + 44 * i, 215, 38, 13), Color("ff738c") if i < data[1] else Color("34334e"))
    text(660, 262, "WAVE", GREY, 14)
    for i in 5:
        draw_rect(Rect2(797 + 26 * i, 251, 22, 10), MINT if i < data[3] else Color("293758"))
    text(660, 296, "SHIELD", GREY, 14)
    text(797, 296, "2x DAMAGE" if data[5] else "OFFLINE", Color("ffd07a") if data[5] else WHITE, 14)
    text(660, 330, "AUTO FIRE", GREY, 14)
    text(797, 330, "ON" if not Engine.is_editor_hint() and game.automatic else "OFF", MINT if not Engine.is_editor_hint() and game.automatic else WHITE, 14)
    var keys := ["A   D", "SPACE", "F", "P   /   N", "R   /   Q"]
    var actions := ["Steer", "Fire", "Auto fire", "Pause / Step", "Reset paused / Quit"]
    for i in keys.size():
        text(660, 391 + 27 * i, keys[i], MINT, 14)
        text(766, 391 + 27 * i, actions[i], WHITE, 15)
    text(660, 561, "FLIGHT DIRECTIVE", Color("ffd07a"), 13)
    if data[3] == 5:
        text(660, 588, "Destroy the six-hit flagship.", WHITE)
        text(660, 612, "Dodge the red landing marks.", GREY)
    else:
        text(660, 588, "Dodge the red landing marks.", WHITE)
        text(660, 612, "Catch gold cells for a shield.", GREY)
