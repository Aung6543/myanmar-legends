extends Control

## MainMenu (Hero Select Screen)
## Showcases all 15 Burmese Heroes with role filters, stat preview, Passive + 3 Skills,
## and instant 3v3 vs AI battle launch.

var active_role: String = "All"
var hero_grid: GridContainer
var detail_name: Label
var detail_title: Label
var detail_role: Label
var detail_stats: Label
var detail_passive: Label
var detail_skills: VBoxContainer
var detail_badge: ColorRect
var detail_emblem: Label


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	_populate_grid()
	_select_hero(GameState.selected_hero_id)


func _build_ui() -> void:
	# Rich Myanmar royal background
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color("#12101e")
	add_child(bg)

	var accent_top := ColorRect.new()
	accent_top.position = Vector2(0, 0)
	accent_top.size = Vector2(1280, 6)
	accent_top.color = Color("#f59e0b")
	add_child(accent_top)

	# Title bar
	var header := Label.new()
	header.position = Vector2(36, 18)
	header.text = "⚔  MYANMAR LEGENDS  •  မြန်မာလဂျန့်စ် (Hero 15 ကောင်)"
	header.add_theme_font_size_override("font_size", 28)
	header.add_theme_color_override("font_color", Color("#fde047"))
	add_child(header)

	var sub := Label.new()
	sub.position = Vector2(38, 56)
	sub.text = "Godot 4  •  3v3 MOBA vs AI  •  PC (WASD + Q/E/R/Space) & Mobile Touch"
	sub.add_theme_font_size_override("font_size", 14)
	sub.add_theme_color_override("font_color", Color("#94a3b8"))
	add_child(sub)

	# Role filter tabs
	var filter_row := HBoxContainer.new()
	filter_row.position = Vector2(36, 92)
	filter_row.add_theme_constant_override("separation", 8)
	add_child(filter_row)

	for r in ["All", "Fighter", "Tank", "Marksman", "Assassin", "Mage", "Support"]:
		var btn := Button.new()
		btn.text = "အားလုံး" if r == "All" else r
		btn.custom_minimum_size = Vector2(92, 34)
		btn.add_theme_stylebox_override("normal", _make_box(Color("#1e293b"), Color("#f59e0b"), 8))
		btn.add_theme_stylebox_override("hover", _make_box(Color("#334155"), Color("#fde047"), 8))
		var role_key := r
		btn.pressed.connect(func():
			active_role = role_key
			_populate_grid()
		)
		filter_row.add_child(btn)

	# Scrollable 15-hero grid (left side)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(36, 138)
	scroll.size = Vector2(730, 550)
	add_child(scroll)

	hero_grid = GridContainer.new()
	hero_grid.columns = 3
	hero_grid.add_theme_constant_override("h_separation", 12)
	hero_grid.add_theme_constant_override("v_separation", 12)
	scroll.add_child(hero_grid)

	# Right-side Hero Detail Panel
	var detail_panel := PanelContainer.new()
	detail_panel.position = Vector2(790, 92)
	detail_panel.size = Vector2(454, 596)
	detail_panel.add_theme_stylebox_override("panel", _make_box(Color("#18162a"), Color("#f59e0b"), 16))
	add_child(detail_panel)

	var d_vbox := VBoxContainer.new()
	d_vbox.add_theme_constant_override("separation", 10)
	detail_panel.add_child(d_vbox)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 14)
	d_vbox.add_child(top_row)

	detail_badge = ColorRect.new()
	detail_badge.custom_minimum_size = Vector2(78, 78)
	detail_badge.color = Color("#d99a29")
	top_row.add_child(detail_badge)

	detail_emblem = Label.new()
	detail_emblem.size = Vector2(78, 78)
	detail_emblem.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detail_emblem.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	detail_emblem.add_theme_font_size_override("font_size", 24)
	detail_emblem.add_theme_color_override("font_color", Color("#111827"))
	detail_badge.add_child(detail_emblem)

	var name_col := VBoxContainer.new()
	name_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(name_col)

	detail_name = Label.new()
	detail_name.add_theme_font_size_override("font_size", 24)
	detail_name.add_theme_color_override("font_color", Color("#fde047"))
	name_col.add_child(detail_name)

	detail_title = Label.new()
	detail_title.add_theme_font_size_override("font_size", 14)
	detail_title.add_theme_color_override("font_color", Color("#cbd5e1"))
	name_col.add_child(detail_title)

	detail_role = Label.new()
	detail_role.add_theme_font_size_override("font_size", 13)
	detail_role.add_theme_color_override("font_color", Color("#38bdf8"))
	name_col.add_child(detail_role)

	detail_stats = Label.new()
	detail_stats.add_theme_font_size_override("font_size", 14)
	detail_stats.add_theme_color_override("font_color", Color("#e2e8f0"))
	d_vbox.add_child(detail_stats)

	detail_passive = Label.new()
	detail_passive.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_passive.add_theme_font_size_override("font_size", 13)
	detail_passive.add_theme_color_override("font_color", Color("#fde68a"))
	d_vbox.add_child(detail_passive)

	detail_skills = VBoxContainer.new()
	detail_skills.add_theme_constant_override("separation", 8)
	detail_skills.size_flags_vertical = Control.SIZE_EXPAND_FILL
	d_vbox.add_child(detail_skills)

	var play_btn := Button.new()
	play_btn.text = "⚔  စတင်တိုက်ခိုက်မည် (3v3 Battle)"
	play_btn.custom_minimum_size = Vector2(0, 56)
	play_btn.add_theme_font_size_override("font_size", 19)
	play_btn.add_theme_color_override("font_color", Color("#111827"))
	play_btn.add_theme_stylebox_override("normal", _make_box(Color("#f59e0b"), Color("#fef08a"), 12))
	play_btn.add_theme_stylebox_override("hover", _make_box(Color("#fbbf24"), Color.WHITE, 12))
	play_btn.pressed.connect(_start_battle)
	d_vbox.add_child(play_btn)


func _populate_grid() -> void:
	for child in hero_grid.get_children():
		child.queue_free()

	var list := HeroDatabase.get_heroes_by_role(active_role)
	for h in list:
		var role_col: Color = HeroDatabase.ROLE_COLORS.get(h["role"], Color("#f59e0b"))
		var card := Button.new()
		card.custom_minimum_size = Vector2(228, 96)
		card.alignment = HORIZONTAL_ALIGNMENT_LEFT
		card.text = "  %s\n  %s\n  [%s]" % [h["name_mm"], h["name_en"], h["role"]]
		card.add_theme_font_size_override("font_size", 15)
		var is_sel := (h["id"] == GameState.selected_hero_id)
		var bg := h["primary_color"].darkened(0.55) if not is_sel else h["primary_color"].darkened(0.25)
		var border := Color("#fde047") if is_sel else role_col
		card.add_theme_stylebox_override("normal", _make_box(bg, border, 12))
		card.add_theme_stylebox_override("hover", _make_box(bg.lightened(0.18), Color.WHITE, 12))
		var hid := String(h["id"])
		card.pressed.connect(func(): _select_hero(hid))
		hero_grid.add_child(card)


func _select_hero(hero_id: String) -> void:
	GameState.selected_hero_id = hero_id
	var h := HeroDatabase.get_hero(hero_id)
	detail_badge.color = h["primary_color"]
	detail_emblem.text = String(h.get("emblem", "★"))
	detail_name.text = "%s (%s)" % [h["name_mm"], h["name_en"]]
	detail_title.text = String(h["title_mm"])
	var r_mm := String(HeroDatabase.ROLE_NAMES_MM.get(h["role"], h["role"]))
	detail_role.text = "%s • %s" % [h["role"], r_mm]

	var s: Dictionary = h["stats"]
	detail_stats.text = "HP: %d   |   ATK: %d   |   Armor: %d\nMana: %d   |   Speed: %d   |   Range: %d" % [
		int(s["hp"]), int(s["atk"]), int(s["armor"]),
		int(s["mana"]), int(s["speed"]), int(s["range"])
	]

	var p: Dictionary = h["passive"]
	detail_passive.text = "★ Passive: %s — %s" % [p["name"], p["desc"]]

	for child in detail_skills.get_children():
		child.queue_free()

	var keys := ["Q", "E", "R (Ult)"]
	var skills: Array = h["skills"]
	for i in range(skills.size()):
		var sk: Dictionary = skills[i]
		var box := PanelContainer.new()
		box.add_theme_stylebox_override("panel", _make_box(Color("#1e293b"), sk.get("color", Color("#f59e0b")), 10))
		var lbl := Label.new()
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.text = "[%s] %s  (CD: %.1fs | MP: %d)\n%s" % [keys[i], sk["name"], float(sk["cd"]), int(sk["mana"]), sk["desc"]]
		lbl.add_theme_font_size_override("font_size", 13)
		lbl.add_theme_color_override("font_color", Color("#f1f5f9"))
		box.add_child(lbl)
		detail_skills.add_child(box)

	AudioManager.play_hero_voice(hero_id, "select")
	_populate_grid()


func _start_battle() -> void:
	GameState.prepare_match()
	AudioManager.play_sfx("ult", -7.0)
	get_tree().change_scene_to_file("res://scenes/game_arena.tscn")


func _make_box(bg_col: Color, border_col: Color, radius: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb
