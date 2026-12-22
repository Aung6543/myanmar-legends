class_name Minimap
extends Control

## Minimap
## Live tactical overview showing bases, turrets, minions, jungle camps, and heroes.

var map_size := Vector2(ArenaMap.MAP_WIDTH, ArenaMap.MAP_HEIGHT)


func _ready() -> void:
	custom_minimum_size = Vector2(210, 108)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	# Background frame
	draw_rect(Rect2(Vector2.ZERO, size), Color("#0f172a", 0.88))
	draw_rect(Rect2(Vector2.ZERO, size), Color("#f59e0b", 0.85), false, 2.0)

	# River
	var rx := (1495.0 / map_size.x) * size.x
	var rw := (210.0 / map_size.x) * size.x
	draw_rect(Rect2(rx, 2, rw, size.y - 4), Color("#0e7490", 0.55))

	# Main lane
	var ly := (ArenaMap.LANE_Y / map_size.y) * size.y
	draw_rect(Rect2(8, ly - 8, size.x - 16, 16), Color("#786246", 0.65))

	# Draw units
	for u in get_tree().get_nodes_in_group("combat_units"):
		if not is_instance_valid(u):
			continue
		var bu := u as BaseUnit
		if bu == null or not bu.is_alive:
			continue
		var p := Vector2(
			clampf(bu.global_position.x / map_size.x, 0.0, 1.0) * size.x,
			clampf(bu.global_position.y / map_size.y, 0.0, 1.0) * size.y
		)
		var col := Color("#3b82f6") if bu.team == 0 else (Color("#ef4444") if bu.team == 1 else Color("#f59e0b"))
		var r := 2.0
		if bu.is_base:
			r = 6.0
		elif bu.is_structure:
			r = 4.0
		elif bu.is_hero:
			r = 4.5
			var hu := bu as HeroUnit
			if hu != null and hu.is_player:
				col = Color("#fde047")
				r = 5.5
		draw_circle(p, r, col)
