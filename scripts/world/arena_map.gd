class_name ArenaMap
extends Node2D

## ArenaMap
## Stylized Myanmar-themed 3v3 MOBA battlefield drawn cleanly with CanvasItem primitives.
## Map size: 3200 x 1600.

const MAP_WIDTH := 3200.0
const MAP_HEIGHT := 1600.0
const LANE_Y := 800.0
const BLUE_BASE := Vector2(310.0, 800.0)
const RED_BASE := Vector2(2890.0, 800.0)

var _water_time: float = 0.0
var _trees: Array[Vector2] = []
var _lanterns: Array[Vector2] = []
var _lotuses: Array[Vector2] = []


func _ready() -> void:
	z_index = -10
	# Place decorative trees framing the arena and jungle clearings
	for i in range(42):
		var x := 140.0 + float(i) * 72.0
		_trees.append(Vector2(x, 120.0 + fmod(float(i * 37), 90.0)))
		_trees.append(Vector2(x, MAP_HEIGHT - 120.0 - fmod(float(i * 29), 90.0)))

	# Side jungle accents
	for pos in [
		Vector2(860, 440), Vector2(1180, 310), Vector2(2020, 310), Vector2(2340, 440),
		Vector2(860, 1160), Vector2(1180, 1290), Vector2(2020, 1290), Vector2(2340, 1160),
	]:
		_trees.append(pos)

	# Golden stone lanterns lining the main lane
	for x in [620, 960, 1300, 1900, 2240, 2580]:
		_lanterns.append(Vector2(x, LANE_Y - 145))
		_lanterns.append(Vector2(x, LANE_Y + 145))

	# Floating lotus pads in the central Irrawaddy river
	for y in [260, 440, 1080, 1240, 1380]:
		_lotuses.append(Vector2(1600.0 + sin(y * 0.03) * 48.0, y))


func _process(delta: float) -> void:
	_water_time += delta
	if int(_water_time * 10.0) % 2 == 0:
		queue_redraw()


func _draw() -> void:
	# Outer emerald grass base
	draw_rect(Rect2(0, 0, MAP_WIDTH, MAP_HEIGHT), Color("#1b3a2b"))

	# Subtle turf strips
	for i in range(0, int(MAP_WIDTH), 160):
		var col := Color("#1f4331") if (i / 160) % 2 == 0 else Color("#183325")
		draw_rect(Rect2(i, 0, 160, MAP_HEIGHT), col)

	# Golden-blue and crimson territory tint halves
	draw_rect(Rect2(0, 0, MAP_WIDTH * 0.5, MAP_HEIGHT), Color(0.10, 0.25, 0.45, 0.08))
	draw_rect(Rect2(MAP_WIDTH * 0.5, 0, MAP_WIDTH * 0.5, MAP_HEIGHT), Color(0.45, 0.12, 0.16, 0.08))

	# Central river (Irrawaddy inspired)
	var river_rect := Rect2(1495, 0, 210, MAP_HEIGHT)
	draw_rect(river_rect, Color("#155e75"))
	draw_rect(Rect2(1515, 0, 170, MAP_HEIGHT), Color("#0e7490"))
	# River shimmer lines
	for i in range(18):
		var ry := fmod(float(i) * 95.0 + _water_time * 38.0, MAP_HEIGHT)
		draw_line(Vector2(1535, ry), Vector2(1665, ry + 18), Color(0.65, 0.92, 1.0, 0.16), 3.0)

	# Lotuses
	for lp in _lotuses:
		draw_circle(lp, 16.0, Color("#166534"))
		draw_circle(lp, 7.0, Color("#f472b6"))
		draw_circle(lp, 3.0, Color("#fde047"))

	# Side jungle clearings (top Naga & bottom Jade Golem)
	draw_circle(Vector2(1600, 320), 145.0, Color("#3f3a2c", 0.72))
	draw_arc(Vector2(1600, 320), 145.0, 0.0, TAU, 36, Color("#f59e0b", 0.4), 3.0)
	draw_circle(Vector2(1600, 1280), 145.0, Color("#243d33", 0.78))
	draw_arc(Vector2(1600, 1280), 145.0, 0.0, TAU, 36, Color("#10b981", 0.45), 3.0)

	# Jungle stone trails
	draw_line(Vector2(450, 740), Vector2(1600, 320), Color("#6b5c43", 0.45), 64.0)
	draw_line(Vector2(1600, 320), Vector2(2750, 740), Color("#6b5c43", 0.45), 64.0)
	draw_line(Vector2(450, 860), Vector2(1600, 1280), Color("#6b5c43", 0.45), 64.0)
	draw_line(Vector2(1600, 1280), Vector2(2750, 860), Color("#6b5c43", 0.45), 64.0)

	# Grand central Bagan stone lane
	draw_rect(Rect2(120, LANE_Y - 125, MAP_WIDTH - 240, 250), Color("#6c5840"))
	draw_rect(Rect2(120, LANE_Y - 108, MAP_WIDTH - 240, 216), Color("#856d4f"))
	# Decorative golden center trim
	draw_line(Vector2(140, LANE_Y - 108), Vector2(MAP_WIDTH - 140, LANE_Y - 108), Color("#f59e0b", 0.45), 3.0)
	draw_line(Vector2(140, LANE_Y + 108), Vector2(MAP_WIDTH - 140, LANE_Y + 108), Color("#f59e0b", 0.45), 3.0)
	# Subtle stone tiles
	for tx in range(200, int(MAP_WIDTH) - 200, 120):
		draw_line(Vector2(tx, LANE_Y - 105), Vector2(tx, LANE_Y + 105), Color(0.2, 0.14, 0.08, 0.22), 2.0)

	# Teak bridge over river
	draw_rect(Rect2(1485, LANE_Y - 132, 230, 264), Color("#78350f"))
	for bx in range(1495, 1715, 22):
		draw_line(Vector2(bx, LANE_Y - 128), Vector2(bx, LANE_Y + 128), Color("#451a03", 0.5), 2.0)
	draw_rect(Rect2(1485, LANE_Y - 132, 230, 14), Color("#b45309"))
	draw_rect(Rect2(1485, LANE_Y + 118, 230, 14), Color("#b45309"))

	# Center duel medallion
	draw_circle(Vector2(1600, LANE_Y), 84.0, Color("#78350f", 0.45))
	draw_arc(Vector2(1600, LANE_Y), 84.0, 0.0, TAU, 40, Color("#fbbf24", 0.7), 3.5)
	draw_arc(Vector2(1600, LANE_Y), 52.0, 0.0, TAU, 32, Color("#fde68a", 0.55), 2.0)

	# Team Base sanctuaries
	draw_circle(BLUE_BASE, 230.0, Color("#1e3a5f", 0.65))
	draw_arc(BLUE_BASE, 230.0, 0.0, TAU, 48, Color("#60a5fa", 0.75), 5.0)
	draw_circle(RED_BASE, 230.0, Color("#5f1e29", 0.65))
	draw_arc(RED_BASE, 230.0, 0.0, TAU, 48, Color("#f87171", 0.75), 5.0)

	# Golden stone lanterns
	for lp in _lanterns:
		draw_circle(lp, 16.0, Color(1.0, 0.85, 0.35, 0.16))
		draw_circle(lp, 7.0, Color("#44403c"))
		draw_circle(lp, 4.0, Color("#fde047"))

	# Foliage trees
	for tp in _trees:
		draw_circle(tp + Vector2(6, 8), 32.0, Color(0, 0, 0, 0.25))
		draw_circle(tp, 30.0, Color("#14532d"))
		draw_circle(tp + Vector2(-6, -6), 20.0, Color("#166534"))
		draw_circle(tp + Vector2(-8, -8), 10.0, Color("#22c55e", 0.45))

	# Outer border wall
	draw_rect(Rect2(24, 24, MAP_WIDTH - 48, MAP_HEIGHT - 48), Color("#d97706", 0.55), false, 8.0)
