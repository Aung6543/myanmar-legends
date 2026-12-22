class_name VfxEffect
extends Node2D

## VfxEffect
## Lightweight custom-drawn visual effects: expanding rings, slashes, heal sparkles,
## target blasts, and floating combat numbers.

var kind: String = "ring" # "ring", "slash", "text", "blast", "beam"
var color: Color = Color.WHITE
var radius: float = 80.0
var duration: float = 0.35
var elapsed: float = 0.0
var text: String = ""
var direction: Vector2 = Vector2.RIGHT
var end_pos: Vector2 = Vector2.ZERO
var font_size: int = 18


static func spawn_ring(parent: Node, pos: Vector2, rad: float, col: Color, dur: float = 0.4) -> VfxEffect:
	var fx := VfxEffect.new()
	fx.kind = "ring"
	fx.position = pos
	fx.radius = rad
	fx.color = col
	fx.duration = dur
	fx.z_index = 20
	parent.add_child(fx)
	return fx


static func spawn_blast(parent: Node, pos: Vector2, rad: float, col: Color, dur: float = 0.45) -> VfxEffect:
	var fx := VfxEffect.new()
	fx.kind = "blast"
	fx.position = pos
	fx.radius = rad
	fx.color = col
	fx.duration = dur
	fx.z_index = 20
	parent.add_child(fx)
	return fx


static func spawn_slash(parent: Node, pos: Vector2, dir: Vector2, rad: float, col: Color, dur: float = 0.25) -> VfxEffect:
	var fx := VfxEffect.new()
	fx.kind = "slash"
	fx.position = pos
	fx.direction = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	fx.radius = rad
	fx.color = col
	fx.duration = dur
	fx.z_index = 21
	parent.add_child(fx)
	return fx


static func spawn_beam(parent: Node, from_pos: Vector2, to_pos: Vector2, col: Color, dur: float = 0.16) -> VfxEffect:
	var fx := VfxEffect.new()
	fx.kind = "beam"
	fx.position = from_pos
	fx.end_pos = to_pos - from_pos
	fx.color = col
	fx.duration = dur
	fx.z_index = 22
	parent.add_child(fx)
	return fx


static func spawn_text(parent: Node, pos: Vector2, label_text: String, col: Color, size: int = 18) -> VfxEffect:
	var fx := VfxEffect.new()
	fx.kind = "text"
	fx.position = pos + Vector2(randf_range(-16.0, 16.0), -28.0)
	fx.text = label_text
	fx.color = col
	fx.font_size = size
	fx.duration = 0.85
	fx.z_index = 35
	parent.add_child(fx)
	return fx


func _process(delta: float) -> void:
	elapsed += delta
	if kind == "text":
		position.y -= 42.0 * delta
	if elapsed >= duration:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var t := clampf(elapsed / duration, 0.0, 1.0)
	var alpha := 1.0 - t
	match kind:
		"ring":
			var r := lerpf(radius * 0.25, radius, t)
			draw_arc(Vector2.ZERO, r, 0.0, TAU, 36, Color(color.r, color.g, color.b, alpha), 4.0 * (1.0 - t * 0.5))
		"blast":
			var r := lerpf(radius * 0.2, radius, t)
			draw_circle(Vector2.ZERO, r, Color(color.r, color.g, color.b, alpha * 0.32))
			draw_arc(Vector2.ZERO, r, 0.0, TAU, 36, Color(color.r, color.g, color.b, alpha), 5.0)
		"slash":
			var angle := direction.angle()
			var arc_span := 1.5
			draw_arc(Vector2.ZERO, radius * (0.7 + 0.3 * t), angle - arc_span * 0.5, angle + arc_span * 0.5, 24, Color(color.r, color.g, color.b, alpha), 10.0 * (1.0 - t * 0.4))
			draw_arc(Vector2.ZERO, radius * (0.55 + 0.25 * t), angle - arc_span * 0.4, angle + arc_span * 0.4, 20, Color(1, 1, 1, alpha * 0.85), 4.0)
		"beam":
			draw_line(Vector2.ZERO, end_pos, Color(color.r, color.g, color.b, alpha), 6.0 * (1.0 - t * 0.5))
			draw_line(Vector2.ZERO, end_pos, Color(1, 1, 1, alpha * 0.8), 2.0)
		"text":
			var font := ThemeDB.fallback_font
			if font:
				var c := Color(color.r, color.g, color.b, alpha)
				var shadow := Color(0, 0, 0, alpha * 0.85)
				draw_string(font, Vector2(1, 1), text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size, shadow)
				draw_string(font, Vector2.ZERO, text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size, c)
