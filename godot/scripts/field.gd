@tool
extends Node2D

# Select Field in the editor to experiment with the sky density.
@export_range(0, 300) var star_count := 112:
    set(value):
        star_count = value
        queue_redraw()

const MINT := Color("67f8d4")
const ICE := Color("e7f3ff")
const GOLD := Color("ffd07a")
const PINK := Color("ff6288")
const SHIP := ["......1......",".....121.....",".....121.....","....11211....","....13331....",".1..13331..1.",".1.1122211.1.",".11222222211.","1122133312211","1221.111.1221","11.........11"]
const BUG := ["1.........1",".1.......1.","..1111111..",".122222221.","11233233211","11222222211","1.1111111.1","1..1...1..1","..1.....1.."]
const HEAVY := ["11.......11","12211111221","12222222221",".113333311.","11222222211","11211311211",".11.111.11.","..1.....1.."]
const LOGO := ["11110.11110.11111.11111.11111..11.11","11011.11011..111..11000..111...11.11","11011.11011..111..11000..111...11.11","11011.11110..111..11110..111...11.11","11011.11100..111..11000..111...11.11","11011.11010..111..11000..111...11.11","11110.11011.11111.11000..111...11.11"]
var sprites := []
var data := PackedInt32Array()
var clock := 0.0
var shake := 0.0
@onready var game = get_parent()

# Build the pixel textures once. All instances reuse these GPU resources.
func _ready() -> void:
    sprites = [_sprite(SHIP, [MINT, ICE, Color("315d9e")]),
        _sprite(BUG, [PINK, Color("ffb797"), Color("281c49")]),
        _sprite(HEAVY, [GOLD, Color("ff795a"), Color("371a4c")])]

func _sprite(rows: Array, palette: Array) -> ImageTexture:
    var img := Image.create(rows[0].length(), rows.size(), false, Image.FORMAT_RGBA8)
    for y in rows.size():
        for x in rows[y].length():
            var index := int(rows[y][x])
            if index > 0:
                img.set_pixel(x, y, palette[index - 1])
    return ImageTexture.create_from_image(img)

func accept(next: PackedInt32Array) -> void:
    if data.size() > 0 and next[1] < data[1]:
        shake = 0.22
    data = next
    queue_redraw()

func _process(delta: float) -> void:
    if Engine.is_editor_hint() or game.mode == game.Mode.PAUSE:
        return
    clock += delta
    shake = maxf(0.0, shake - delta)
    position = Vector2(roundf(sin(clock * 136.0) * shake * 20.0), 0)
    queue_redraw()

func _text(s: String, y: float, size: int, color: Color) -> void:
    draw_string(ThemeDB.fallback_font, Vector2(0, y), s, HORIZONTAL_ALIGNMENT_CENTER, 624, size, color)

func _ship(p: Vector2, scale_px: int, shielded: bool) -> void:
    var extent := Vector2(13, 11) * scale_px
    if shielded:
        draw_arc(p, 25, 0, TAU, 32, MINT, 2)
    for side in [-1, 1]:
        var jet := p + Vector2(side * 4 * scale_px, 4 * scale_px)
        draw_rect(Rect2(jet, Vector2(scale_px, scale_px * (2 + int(clock * 13) % 3))), GOLD)
    draw_texture_rect(sprites[0], Rect2(p - extent / 2, extent), false)

func _title() -> void:
    _text("S  A  L  V  A  G  E     /     P  A  T  R  O  L", 121, 14, MINT)
    for y in LOGO.size():
        for x in LOGO[y].length():
            if LOGO[y][x] != "1":
                continue
            var cell := Rect2(96 + x * 12, 153 + y * 12, 12, 12)
            draw_rect(Rect2(cell.position + Vector2(0, 7), cell.size), Color("286889"))
            draw_rect(cell, ICE.lerp(MINT, y / 7.0))
    _ship(Vector2(312, 332 + roundf(sin(clock * 2) * 6)), 6, false)
    draw_rect(Rect2(184, 442, 256, 48), MINT)
    _text("ENTER    /    LAUNCH", 473, 19, Color("101831"))
    _text("N   •   Explore one tick at a time", 522, 16, ICE)

func _draw() -> void:
    if data.is_empty() and not Engine.is_editor_hint():
        return
    for i in star_count:
        var p := Vector2((i * 173 + i * i * 19) % 614 + 5, fmod(i * 89 + clock * (9 + 9 * (i % 3)), 630) + 5)
        draw_rect(Rect2(p.floor(), Vector2.ONE * (1 + i % 2)), Color(0.68, 0.81, 1, 0.18 + (i % 6) * 0.09))
    if Engine.is_editor_hint() or game.mode == game.Mode.TITLE:
        _title()
        return
    # Absolute coordinates make the same snapshot render identically in step mode.
    for lane in 17:
        draw_rect(Rect2(54 + lane * 32, 586, 4, 3), MINT if lane == data[0] else Color("484979"))
    draw_rect(Rect2(55 + data[0] * 32, 61, 2, 475), Color(0.3, 1, 0.9, 0.095))
    for i in range(10, data.size(), 4):
        var p := Vector2(56 + data[i + 1] * 32, 76 + data[i + 2] * 32)
        var hp := data[i + 3]
        match data[i]:
            0, 4:
                var boss := data[i] == 4
                var size := Vector2(22, 18) * (2 if boss else 1)
                draw_texture_rect(sprites[2 if hp > 1 or boss else 1], Rect2(p - size/2, size), false)
                if boss:
                    draw_rect(Rect2(p.x - 21, p.y - 25, hp * 7, 3), PINK)
            1:
                draw_rect(Rect2(p - Vector2(4, 10), Vector2(8, 20)), Color(0.2, 1, 0.8, 0.25))
                draw_rect(Rect2(p - Vector2(2, 8), Vector2(4, 16)), MINT)
            2:
                draw_arc(p, 12, 0, TAU, 4, GOLD, 2)
                draw_rect(Rect2(p - Vector2(5, 1), Vector2(10, 2)), GOLD)
                draw_rect(Rect2(p - Vector2(1, 5), Vector2(2, 10)), GOLD)
            5:
                # A coral chevron marks the projectile. Its landing lane stays fixed.
                var landing := 56 + data[i + 3] * 32
                draw_rect(Rect2(landing - 13, 583, 26, 6), PINK)
                draw_line(Vector2(landing - 6, 595), Vector2(landing, 601), PINK, 3)
                draw_line(Vector2(landing + 6, 595), Vector2(landing, 601), PINK, 3)
                draw_line(p + Vector2(-5, -6), p + Vector2(0, 5), PINK, 4)
                draw_line(p + Vector2(5, -6), p + Vector2(0, 5), PINK, 4)
                draw_rect(Rect2(p.x - 2, p.y - 5, 4, 6), ICE)
            3:
                for j in 8:
                    var offset := Vector2.RIGHT.rotated(j * TAU / 8) * (6 - hp) * 4
                    draw_rect(Rect2((p + offset).floor(), Vector2.ONE * hp), GOLD if j % 2 else PINK)
    if data[9] > 0:
        draw_arc(Vector2(56 + data[0] * 32, 556), 19 + data[9] / 2.0, 0, TAU, 24, GOLD, 2)
    _ship(Vector2(56 + data[0] * 32, 556), 2, data[5] == 1)
    if Engine.is_editor_hint() or game.mode == game.Mode.PAUSE:
        _text("PAUSED    /    TICK %03d      •      N STEP      •      P RESUME" % data[4], 35, 15, MINT)
    elif game.mode == game.Mode.PLAY:
        _text("WAVE  %02d     /     SQUAD  %02d" % [data[3], data[7]], 35, 14, ICE)
    else:
        draw_rect(Rect2(0, 206, 624, 214), Color("080c21ef"))
        var won: bool = game.mode == game.Mode.WON
        _text("SECTOR CLEAR" if won else "SIGNAL LOST", 283, 38, MINT if won else PINK)
        _text("%06d  POINTS" % data[2], 326, 20, ICE)
        _text("ENTER   /   FLY AGAIN", 379, 17, GOLD)
