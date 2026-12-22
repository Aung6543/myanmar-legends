class_name GameHud
extends CanvasLayer

## GameHud
## In-game MOBA HUD: top scoreboard, timer, kill feed, minimap, player HP/Mana/XP,
## virtual joystick, Attack/Skill 1/Skill 2/Ult buttons, Item Shop modal, and End Screen.

var player: HeroUnit
var camera: Camera2D

var score_label: Label
var time_label: Label
var kda_gold_label: Label
var kill_feed_label: Label
var respawn_label: Label

var hp_bar: ProgressBar
var mana_bar: ProgressBar
var xp_bar: ProgressBar
var hp_text: Label
var lvl_label: Label

var skill_buttons: Array[Button] = []
var skill_cd_labels: Array[Label] = []
var attack_btn: Button
var joystick: VirtualJoystick
var minimap: Minimap

var shop_panel: PanelContainer
var shop_gold_label: Label
var end_overlay: ColorRect
var end_title: Label
var end_stats: Label

var _kill_feed_timer: float = 0.0
var _shop_open: bool = false


func setup(p_player: HeroUnit, p_camera: Camera2D) -> void:
	player = p_player
	camera = p_camera
	_build_ui()
	GameState.score_changed.connect(_on_score_changed)
	GameState.kill_feed_added.connect(_on_kill_feed)
	if player != null:
		player.stats_updated.connect(_refresh_player_stats)
		_refresh_player_stats(player)


func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# --- TOP SCORE BAR ---
	var top_bar := PanelContainer.new()
	top_bar.position = Vector2(410, 10)
	top_bar.size = Vector2(460, 52)
	top_bar.add_theme_stylebox_override("panel", _make_panel_style(Color("#0f172a", 0.88), Color("#f59e0b"), 12))
	root.add_child(top_bar)

	var top_hbox := HBoxContainer.new()
	top_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	top_hbox.add_theme_constant_override("separation", 22)
	top_bar.add_child(top_hbox)

	score_label = Label.new()
	score_label.text = "ပြာ 0  ⚔  0 နီ"
	score_label.add_theme_font_size_override("font_size", 20)
	score_label.add_theme_color_override("font_color", Color("#fde68a"))
	top_hbox.add_child(score_label)

	time_label = Label.new()
	time_label.text = "00:00"
	time_label.add_theme_font_size_override("font_size", 18)
	time_label.add_theme_color_override("font_color", Color("#e2e8f0"))
	top_hbox.add_child(time_label)

	kda_gold_label = Label.new()
	kda_gold_label.text = "💰 150"
	kda_gold_label.add_theme_font_size_override("font_size", 16)
	kda_gold_label.add_theme_color_override("font_color", Color("#facc15"))
	top_hbox.add_child(kda_gold_label)

	# --- KILL FEED ---
	kill_feed_label = Label.new()
	kill_feed_label.position = Vector2(410, 68)
	kill_feed_label.size = Vector2(460, 32)
	kill_feed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kill_feed_label.add_theme_font_size_override("font_size", 18)
	root.add_child(kill_feed_label)

	# --- MINIMAP (TOP LEFT) ---
	minimap = Minimap.new()
	minimap.position = Vector2(16, 14)
	minimap.size = Vector2(210, 108)
	root.add_child(minimap)

	# --- TOP RIGHT BUTTONS (SHOP, MUTE, MENU) ---
	var tr_hbox := HBoxContainer.new()
	tr_hbox.position = Vector2(960, 14)
	tr_hbox.add_theme_constant_override("separation", 10)
	root.add_child(tr_hbox)

	var shop_btn := _make_styled_button("🛒 ဆိုင်", Color("#b45309"), Color("#fde68a"))
	shop_btn.custom_minimum_size = Vector2(96, 40)
	shop_btn.pressed.connect(_toggle_shop)
	tr_hbox.add_child(shop_btn)

	var mute_btn := _make_styled_button("🔊", Color("#1e293b"), Color("#e2e8f0"))
	mute_btn.custom_minimum_size = Vector2(54, 40)
	mute_btn.pressed.connect(func():
		AudioManager.set_muted(not AudioManager.is_muted())
		mute_btn.text = "🔇" if AudioManager.is_muted() else "🔊"
	)
	tr_hbox.add_child(mute_btn)

	var menu_btn := _make_styled_button("ထွက်မည်", Color("#7f1d1d"), Color("#fecaca"))
	menu_btn.custom_minimum_size = Vector2(96, 40)
	menu_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
	tr_hbox.add_child(menu_btn)

	# --- BOTTOM CENTER PLAYER BAR ---
	var p_panel := PanelContainer.new()
	p_panel.position = Vector2(400, 622)
	p_panel.size = Vector2(480, 86)
	p_panel.add_theme_stylebox_override("panel", _make_panel_style(Color("#0f172a", 0.88), Color("#f59e0b"), 14))
	root.add_child(p_panel)

	var p_vbox := VBoxContainer.new()
	p_vbox.add_theme_constant_override("separation", 6)
	p_panel.add_child(p_vbox)

	var p_top := HBoxContainer.new()
	p_vbox.add_child(p_top)
	lvl_label = Label.new()
	lvl_label.text = "Lv.1  " + (player.unit_name if player else "")
	lvl_label.add_theme_font_size_override("font_size", 15)
	lvl_label.add_theme_color_override("font_color", Color("#fde047"))
	lvl_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_top.add_child(lvl_label)

	hp_text = Label.new()
	hp_text.text = "HP 0/0"
	hp_text.add_theme_font_size_override("font_size", 13)
	hp_text.add_theme_color_override("font_color", Color("#e2e8f0"))
	p_top.add_child(hp_text)

	hp_bar = _make_bar(Color("#22c55e"), 16)
	p_vbox.add_child(hp_bar)
	mana_bar = _make_bar(Color("#38bdf8"), 10)
	p_vbox.add_child(mana_bar)
	xp_bar = _make_bar(Color("#facc15"), 6)
	p_vbox.add_child(xp_bar)

	# --- VIRTUAL JOYSTICK (BOTTOM LEFT) ---
	joystick = VirtualJoystick.new()
	joystick.position = Vector2(36, 510)
	joystick.size = Vector2(180, 180)
	joystick.direction_changed.connect(func(v: Vector2):
		if player != null:
			player.external_move_input = v
	)
	root.add_child(joystick)

	# --- ATTACK & SKILLS (BOTTOM RIGHT) ---
	attack_btn = _make_styled_button("⚔\nတိုက်မည်", Color("#b91c1c"), Color("#fef08a"))
	attack_btn.position = Vector2(1110, 565)
	attack_btn.size = Vector2(126, 126)
	attack_btn.add_theme_stylebox_override("normal", _make_circle_style(Color("#991b1b", 0.92), Color("#fde047")))
	attack_btn.add_theme_stylebox_override("pressed", _make_circle_style(Color("#dc2626", 1.0), Color.WHITE))
	attack_btn.pressed.connect(func():
		if player != null:
			player.trigger_basic_attack()
	)
	root.add_child(attack_btn)

	var skill_offsets := [
		Vector2(980, 600), # Skill 1 (Q)
		Vector2(1010, 495), # Skill 2 (E)
		Vector2(1115, 455), # Ult (R)
	]
	var key_hints := ["Q", "E", "R"]
	var skills_data: Array = player.hero_data["skills"] if player != null else []

	for i in range(3):
		var sk_col := Color("#1d4ed8") if i < 2 else Color("#7e22ce")
		if i < skills_data.size():
			sk_col = skills_data[i].get("color", sk_col).darkened(0.35)
		var btn := Button.new()
		btn.position = skill_offsets[i]
		btn.size = Vector2(92, 92) if i < 2 else Vector2(100, 100)
		var s_name := String(skills_data[i]["name"]) if i < skills_data.size() else "Skill"
		btn.text = "%s\n[%s]" % [s_name.left(6), key_hints[i]]
		btn.add_theme_font_size_override("font_size", 13)
		btn.add_theme_stylebox_override("normal", _make_circle_style(sk_col, Color("#fde68a")))
		btn.add_theme_stylebox_override("pressed", _make_circle_style(sk_col.lightened(0.25), Color.WHITE))
		var idx := i
		btn.pressed.connect(func():
			if player != null:
				player.cast_skill(idx)
		)
		root.add_child(btn)
		skill_buttons.append(btn)

		var cd_lbl := Label.new()
		cd_lbl.position = Vector2.ZERO
		cd_lbl.size = btn.size
		cd_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cd_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		cd_lbl.add_theme_font_size_override("font_size", 22)
		cd_lbl.add_theme_color_override("font_color", Color("#fef08a"))
		btn.add_child(cd_lbl)
		skill_cd_labels.append(cd_lbl)

	# --- RESPAWN COUNTDOWN ---
	respawn_label = Label.new()
	respawn_label.position = Vector2(440, 290)
	respawn_label.size = Vector2(400, 60)
	respawn_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	respawn_label.add_theme_font_size_override("font_size", 32)
	respawn_label.add_theme_color_override("font_color", Color("#fde047"))
	respawn_label.visible = false
	root.add_child(respawn_label)

	_build_shop_panel(root)
	_build_end_overlay(root)


func _build_shop_panel(root: Control) -> void:
	shop_panel = PanelContainer.new()
	shop_panel.position = Vector2(360, 140)
	shop_panel.size = Vector2(560, 410)
	shop_panel.visible = false
	shop_panel.add_theme_stylebox_override("panel", _make_panel_style(Color("#0f172a", 0.96), Color("#f59e0b"), 16))
	root.add_child(shop_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	shop_panel.add_child(vbox)

	var header := HBoxContainer.new()
	vbox.add_child(header)
	var title := Label.new()
	title.text = "🛒 စစ်လက်နက်ပစ္စည်းဆိုင်"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color("#fde047"))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	shop_gold_label = Label.new()
	shop_gold_label.text = "ရွှေ: 150"
	shop_gold_label.add_theme_font_size_override("font_size", 18)
	shop_gold_label.add_theme_color_override("font_color", Color("#facc15"))
	header.add_child(shop_gold_label)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	vbox.add_child(grid)

	for item in HeroDatabase.items:
		var card := _make_styled_button(
			"%s\n%s\n💰 %d" % [item["name"], item["desc"], int(item["cost"])],
			Color("#1e293b"),
			Color("#e2e8f0")
		)
		card.custom_minimum_size = Vector2(256, 90)
		var it: Dictionary = item
		card.pressed.connect(func():
			if player != null and player.buy_item(it):
				_refresh_player_stats(player)
		)
		grid.add_child(card)

	var close_btn := _make_styled_button("ပိတ်မည်", Color("#7f1d1d"), Color.WHITE)
	close_btn.custom_minimum_size = Vector2(140, 38)
	close_btn.pressed.connect(_toggle_shop)
	vbox.add_child(close_btn)


func _build_end_overlay(root: Control) -> void:
	end_overlay = ColorRect.new()
	end_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	end_overlay.color = Color(0.03, 0.04, 0.08, 0.85)
	end_overlay.visible = false
	root.add_child(end_overlay)

	var vbox := VBoxContainer.new()
	vbox.position = Vector2(390, 200)
	vbox.size = Vector2(500, 300)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 18)
	end_overlay.add_child(vbox)

	end_title = Label.new()
	end_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_title.add_theme_font_size_override("font_size", 46)
	vbox.add_child(end_title)

	end_stats = Label.new()
	end_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_stats.add_theme_font_size_override("font_size", 22)
	end_stats.add_theme_color_override("font_color", Color("#e2e8f0"))
	vbox.add_child(end_stats)

	var hbox := HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 20)
	vbox.add_child(hbox)

	var replay_btn := _make_styled_button("ပြန်ကစားမည်", Color("#15803d"), Color.WHITE)
	replay_btn.custom_minimum_size = Vector2(180, 50)
	replay_btn.pressed.connect(func():
		GameState.prepare_match()
		get_tree().change_scene_to_file("res://scenes/game_arena.tscn")
	)
	hbox.add_child(replay_btn)

	var menu_btn := _make_styled_button("Hero ရွေးရန်", Color("#b45309"), Color.WHITE)
	menu_btn.custom_minimum_size = Vector2(180, 50)
	menu_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
	hbox.add_child(menu_btn)


func _process(delta: float) -> void:
	var mins := int(GameState.match_time) / 60
	var secs := int(GameState.match_time) % 60
	time_label.text = "%02d:%02d" % [mins, secs]

	if _kill_feed_timer > 0.0:
		_kill_feed_timer -= delta
		if _kill_feed_timer <= 0.0:
			kill_feed_label.text = ""

	if player != null and is_instance_valid(player):
		kda_gold_label.text = "K:%d D:%d  |  💰%d" % [player.kills, player.deaths, player.gold]
		if shop_panel.visible:
			shop_gold_label.text = "ရွှေ: %d  (ပစ္စည်း %d/6)" % [player.gold, player.owned_items.size()]
		hp_bar.max_value = player.max_hp
		hp_bar.value = player.hp
		mana_bar.max_value = player.max_mana
		mana_bar.value = player.mana
		xp_bar.max_value = player.xp_to_next
		xp_bar.value = player.xp
		hp_text.text = "HP %d/%d  |  MP %d" % [int(player.hp), int(player.max_hp), int(player.mana)]
		lvl_label.text = "Lv.%d  %s" % [player.level, player.unit_name]

		if not player.is_alive and not GameState.match_over:
			respawn_label.visible = true
			respawn_label.text = "ပြန်လည်မွေးဖွားရန်: %.1fs" % maxf(player.respawn_timer, 0.0)
		else:
			respawn_label.visible = false

		for i in range(3):
			var cd := player.skill_cooldowns[i]
			if cd > 0.05:
				skill_cd_labels[i].text = "%.1f" % cd
				skill_buttons[i].modulate = Color(0.55, 0.55, 0.55, 1.0)
			else:
				skill_cd_labels[i].text = ""
				skill_buttons[i].modulate = Color.WHITE


func _toggle_shop() -> void:
	_shop_open = not _shop_open
	shop_panel.visible = _shop_open


func _refresh_player_stats(_h: HeroUnit) -> void:
	if player != null and shop_gold_label != null:
		shop_gold_label.text = "ရွှေ: %d  (ပစ္စည်း %d/6)" % [player.gold, player.owned_items.size()]


func _on_score_changed(blue_k: int, red_k: int) -> void:
	score_label.text = "ပြာ %d  ⚔  %d နီ" % [blue_k, red_k]


func _on_kill_feed(text: String, color: Color) -> void:
	kill_feed_label.text = text
	kill_feed_label.add_theme_color_override("font_color", color)
	_kill_feed_timer = 3.2


func show_end_screen(player_won: bool) -> void:
	end_overlay.visible = true
	end_title.text = "🎉 အောင်နိုင်ပြီ! (VICTORY)" if player_won else "💔 ရှုံးနိမ့်ပြီ (DEFEAT)"
	end_title.add_theme_color_override("font_color", Color("#fde047") if player_won else Color("#f87171"))
	var pk := player.kills if player else 0
	var pd := player.deaths if player else 0
	end_stats.text = "အဖွဲ့ရမှတ်: %d - %d\nသင့်ရလဒ်: Kill %d / Death %d\nကြာချိန်: %s" % [
		GameState.blue_kills, GameState.red_kills, pk, pd, time_label.text
	]


func _make_bar(fill_col: Color, h: float) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, h)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("#1e293b")
	bg.corner_radius_top_left = 4
	bg.corner_radius_top_right = 4
	bg.corner_radius_bottom_left = 4
	bg.corner_radius_bottom_right = 4
	var fg := StyleBoxFlat.new()
	fg.bg_color = fill_col
	fg.corner_radius_top_left = 4
	fg.corner_radius_top_right = 4
	fg.corner_radius_bottom_left = 4
	fg.corner_radius_bottom_right = 4
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fg)
	return bar


func _make_panel_style(bg_col: Color, border_col: Color, radius: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb


func _make_circle_style(bg_col: Color, border_col: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(64)
	return sb


func _make_styled_button(text: String, bg_col: Color, text_col: Color) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_color_override("font_color", text_col)
	b.add_theme_font_size_override("font_size", 14)
	b.add_theme_stylebox_override("normal", _make_panel_style(bg_col, Color("#fbbf24"), 10))
	b.add_theme_stylebox_override("hover", _make_panel_style(bg_col.lightened(0.15), Color.WHITE, 10))
	b.add_theme_stylebox_override("pressed", _make_panel_style(bg_col.darkened(0.15), Color("#fde047"), 10))
	return b
