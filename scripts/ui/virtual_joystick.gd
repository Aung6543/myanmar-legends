class_name VirtualJoystick
extends Control

## VirtualJoystick
## Responsive touch & mouse drag joystick for Mobile and Desktop play.

signal direction_changed(vec: Vector2)

@export var outer_radius: float = 68.0
@export var knob_radius: float = 28.0

var output: Vector2 = Vector2.ZERO
var _active: bool = false
var _pointer_id: int = -1
var _knob_pos: Vector2 = Vector2.ZERO


func _ready() -> void:
	custom_minimum_size = Vector2(outer_radius * 2.3, outer_radius * 2.3)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _center() -> Vector2:
	return size * 0.5


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and not _active:
			_active = true
			_pointer_id = event.index
			_update_knob(event.position)
		elif not event.pressed and event.index == _pointer_id:
			_release()
	elif event is InputEventScreenDrag:
		if _active and event.index == _pointer_id:
			_update_knob(event.position)
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_active = true
				_update_knob(event.position)
			else:
				_release()
	elif event is InputEventMouseMotion and _active:
		_update_knob(event.position)


func _update_knob(local_pos: Vector2) -> void:
	var delta := local_pos - _center()
	var dist := delta.length()
	if dist > outer_radius:
		delta = delta / dist * outer_radius
	_knob_pos = delta
	output = delta / outer_radius
	direction_changed.emit(output)
	queue_redraw()


func _release() -> void:
	_active = false
	_pointer_id = -1
	_knob_pos = Vector2.ZERO
	output = Vector2.ZERO
	direction_changed.emit(output)
	queue_redraw()


func _draw() -> void:
	var c := _center()
	draw_circle(c, outer_radius, Color(0.05, 0.07, 0.12, 0.45))
	draw_arc(c, outer_radius, 0.0, TAU, 36, Color(0.96, 0.75, 0.25, 0.65), 3.0)
	draw_arc(c, outer_radius * 0.45, 0.0, TAU, 24, Color(1, 1, 1, 0.12), 1.5)
	draw_circle(c + _knob_pos, knob_radius, Color(0.96, 0.75, 0.25, 0.85))
	draw_arc(c + _knob_pos, knob_radius, 0.0, TAU, 24, Color.WHITE, 2.0)
