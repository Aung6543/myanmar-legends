class_name HeroUnit
extends BaseUnit

## HeroUnit
## Playable or AI-controlled Burmese Hero with Level/XP, Gold, Items, Passive,
## Basic Attack, Skill 1, Skill 2, Ultimate, Respawn, and smart MOBA AI.

signal stats_updated(hero: HeroUnit)

var hero_id: String = ""
var hero_data: Dictionary = {}
var is_player: bool = false

var level: int = 1
var xp: float = 0.0
var xp_to_next: float = 160.0
var gold: int = 150
var kills: int = 0
var deaths: int = 0
var owned_items: Array[Dictionary] = []

var skill_cooldowns: Array[float] = [0.0, 0.0, 0.0]
var skill_max_cds: Array[float] = [1.0, 1.0, 1.0]

var respawn_timer: float = 0.0
var spawn_pos: Vector2 = Vector2.ZERO
var enemy_base_pos: Vector2 = Vector2.ZERO
var ally_base_pos: Vector2 = Vector2.ZERO

var external_move_input: Vector2 = Vector2.ZERO
var passive_timer: float = 0.0
var jungle_buff_timer: float = 0.0
var jungle_buff_type: String = ""

var dash_velocity: Vector2 = Vector2.ZERO
var dash_timer: float = 0.0
var anim_time: float = 0.0


func setup(p_hero_id: String, p_team: int, p_is_player: bool, p_spawn: Vector2, p_enemy_base: Vector2) -> void:
	hero_id = p_hero_id
	hero_data = HeroDatabase.get_hero(p_hero_id)
	unit_name = hero_data["name_mm"]
	team = p_team
	is_player = p_is_player
	is_hero = true
	spawn_pos = p_spawn
	ally_base_pos = p_spawn
	enemy_base_pos = p_enemy_base
	position = p_spawn
	body_radius = 24.0
	z_index = 10

	_recompute_stats(true)
	var skills: Array = hero_data["skills"]
	for i in range(3):
		skill_max_cds[i] = float(skills[i]["cd"])
		skill_cooldowns[i] = 0.0


func _recompute_stats(full_restore: bool = false) -> void:
	var s: Dictionary = hero_data["stats"]
	var lvl_bonus := float(level - 1)
	var prev_max_hp := max_hp
	var prev_max_mana := max_mana

	max_hp = float(s["hp"]) + float(s["hp_growth"]) * lvl_bonus
	max_mana = float(s["mana"]) + float(s["mana_growth"]) * lvl_bonus
	atk = float(s["atk"]) + float(s["atk_growth"]) * lvl_bonus
	armor = float(s["armor"]) + float(s["armor_growth"]) * lvl_bonus
	move_speed = float(s["speed"])
	atk_range = float(s["range"])
	atk_rate = float(s["atk_rate"])

	for item in owned_items:
		max_hp += float(item.get("hp", 0.0))
		max_mana += float(item.get("mana", 0.0))
		atk += float(item.get("atk", 0.0))
		armor += float(item.get("armor", 0.0))
		move_speed += float(item.get("speed", 0.0))

	if full_restore:
		hp = max_hp
		mana = max_mana
	else:
		hp = clampf(hp + maxf(max_hp - prev_max_hp, 0.0), 1.0, max_hp)
		mana = clampf(mana + maxf(max_mana - prev_max_mana, 0.0), 0.0, max_mana)

	stats_updated.emit(self)


func get_effective_atk() -> float:
	var val := super.get_effective_atk()
	if hero_id == "kyansittha" and hp < max_hp * 0.4:
		val *= 1.25
	if jungle_buff_timer > 0.0 and jungle_buff_type == "atk":
		val *= 1.22
	return val


func take_damage(raw_amount: float, attacker: Node2D = null, is_crit: bool = false) -> void:
	var dmg := raw_amount
	if hero_id == "maha_bandula":
		dmg *= 0.85
	super.take_damage(dmg, attacker, is_crit)


func apply_jungle_buff(b_type: String) -> void:
	jungle_buff_type = b_type
	jungle_buff_timer = 45.0
	heal(max_hp * 0.25)
	if get_parent():
		var msg := "နဂါးစွမ်းအား ATK+22%" if b_type == "atk" else "ကျောက်စိမ်း HP Regen+"
		VfxEffect.spawn_text(get_parent(), global_position, msg, Color("#facc15"), 18)


func buy_item(item: Dictionary) -> bool:
	if owned_items.size() >= 6:
		return false
	var cost := int(item["cost"])
	if gold < cost:
		return false
	gold -= cost
	owned_items.append(item)
	_recompute_stats(false)
	AudioManager.play_sfx("gold", -6.0)
	if get_parent():
		VfxEffect.spawn_text(get_parent(), global_position, "ဝယ်ယူပြီး: %s" % item["name"], Color("#facc15"), 16)
	return true


func gain_reward(p_gold: int, p_xp: float, is_hero_kill: bool) -> void:
	gold += p_gold
	xp += p_xp
	if is_hero_kill:
		kills += 1
		if hero_id == "bayinnaung":
			heal(max_hp * 0.15)
			buff_timer = 3.0
			buff_speed_mult = 1.2

	while xp >= xp_to_next and level < 15:
		xp -= xp_to_next
		level += 1
		xp_to_next = 160.0 + float(level - 1) * 75.0
		_recompute_stats(false)
		heal(max_hp * 0.22)
		mana = minf(mana + max_mana * 0.3, max_mana)
		if is_player:
			AudioManager.play_sfx("level_up", -5.0)
		if get_parent():
			VfxEffect.spawn_ring(get_parent(), global_position, 82.0, Color("#fde047"), 0.5)
			VfxEffect.spawn_text(get_parent(), global_position, "LEVEL %d!" % level, Color("#fde047"), 22)

	stats_updated.emit(self)


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	anim_time += delta

	# Respawn handling
	if not is_alive:
		respawn_timer -= delta
		if respawn_timer <= 0.0:
			_respawn()
		return

	# Passive gold trickling + mana/hp regen
	gold += 0
	var mana_regen := 16.0 if hero_id == "naga_princess" else 10.5
	mana = minf(mana + mana_regen * delta, max_mana)

	# Fountain heal near own base
	if global_position.distance_to(ally_base_pos) < 210.0:
		hp = minf(hp + max_hp * 0.16 * delta, max_hp)
		mana = minf(mana + max_mana * 0.22 * delta, max_mana)

	# Jungle buff timer & regen
	if jungle_buff_timer > 0.0:
		jungle_buff_timer -= delta
		if jungle_buff_type == "regen":
			hp = minf(hp + 26.0 * delta, max_hp)

	# Passive ticks
	passive_timer += delta
	if passive_timer >= 1.0:
		passive_timer = 0.0
		gold += 3
		if hero_id == "bilu_min":
			hp = minf(hp + 18.0, max_hp)
		elif hero_id == "shin_sawbu":
			for u in get_tree().get_nodes_in_group("combat_units"):
				var ally := u as BaseUnit
				if ally != null and ally.is_alive and ally.team == team and global_position.distance_to(ally.global_position) < 240.0:
					ally.hp = minf(ally.hp + 12.0, ally.max_hp)
		elif hero_id == "anawrahta" and shield <= 0.0:
			if int(anim_time) % 8 == 0:
				apply_shield(120.0 + level * 15.0)

	# Skill cooldowns
	var cd_factor := 1.12 if hero_id == "shwe_hpyin_lay" else 1.0
	for i in range(3):
		if skill_cooldowns[i] > 0.0:
			skill_cooldowns[i] = maxf(0.0, skill_cooldowns[i] - delta * cd_factor)

	# Active dash movement
	if dash_timer > 0.0:
		dash_timer -= delta
		global_position += dash_velocity * delta
		clamp_to_world()
		queue_redraw()
		return

	if stun_timer > 0.0:
		queue_redraw()
		return

	if is_player:
		_process_player(delta)
	else:
		_process_ai(delta)

	clamp_to_world()
	queue_redraw()


func _process_player(delta: float) -> void:
	var move_vec := external_move_input
	if move_vec.length() < 0.05:
		move_vec = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if move_vec.length() > 0.05:
		move_vec = move_vec.normalized()
		facing = move_vec
		global_position += move_vec * get_effective_speed() * delta

	if Input.is_action_pressed("basic_attack"):
		trigger_basic_attack()
	if Input.is_action_just_pressed("skill_1"):
		cast_skill(0)
	if Input.is_action_just_pressed("skill_2"):
		cast_skill(1)
	if Input.is_action_just_pressed("skill_ult"):
		cast_skill(2)


func _process_ai(delta: float) -> void:
	# Retreat to base when low HP
	if hp < max_hp * 0.28:
		var to_home := ally_base_pos - global_position
		if to_home.length() > 90.0:
			facing = to_home.normalized()
			global_position += facing * get_effective_speed() * delta
		# Cast heal/shield if available
		var skills: Array = hero_data["skills"]
		for i in range(3):
			if skills[i]["type"] == "heal_shield" and skill_cooldowns[i] <= 0.0:
				cast_skill(i)
		return

	# Auto-buy affordable items for AI
	if gold >= 380 and owned_items.size() < 6:
		for item in HeroDatabase.items:
			if gold >= int(item["cost"]):
				buy_item(item)
				break

	var target := find_nearest_enemy(460.0, true)
	if target != null:
		var to_t := target.global_position - global_position
		var dist := to_t.length()
		facing = to_t.normalized() if dist > 0.01 else facing

		# Smart skill usage
		if dist < 320.0:
			for i in [2, 1, 0]:
				if skill_cooldowns[i] <= 0.0 and mana >= float(hero_data["skills"][i]["mana"]):
					if target.is_hero or i < 2:
						cast_skill(i)
						break

		if dist <= atk_range + target.body_radius:
			trigger_basic_attack()
		else:
			global_position += facing * get_effective_speed() * delta
	else:
		# Advance toward enemy base
		var to_enemy := enemy_base_pos - global_position
		if to_enemy.length() > 120.0:
			facing = to_enemy.normalized()
			global_position += facing * get_effective_speed() * delta


func trigger_basic_attack() -> void:
	if not is_alive or stun_timer > 0.0 or atk_cooldown > 0.0:
		return
	var target := find_nearest_enemy(atk_range + 45.0, true)
	if target == null:
		return

	facing = (target.global_position - global_position).normalized()
	atk_cooldown = 1.0 / maxf(atk_rate, 0.3)

	var crit_chance := 0.25 if hero_id == "white_tiger" else (0.20 if hero_id == "pyusawhti" else 0.08)
	var is_crit := randf() < crit_chance
	var dmg := get_effective_atk() * (1.75 if is_crit else 1.0)

	if atk_range >= 180.0:
		var p := Projectile.new()
		p.source_unit = self
		p.target_unit = target
		p.team = team
		p.homing = true
		p.speed = 650.0
		p.damage = dmg
		p.is_crit = is_crit
		p.hit_radius = 12.0
		p.max_distance = atk_range + 120.0
		p.color = hero_data["primary_color"]
		p.global_position = global_position
		get_parent().add_child(p)
	else:
		target.take_damage(dmg, self, is_crit)
		VfxEffect.spawn_slash(get_parent(), global_position, facing, atk_range * 0.9, hero_data["primary_color"], 0.22)

	if is_player:
		AudioManager.play_sfx("attack", -11.0)


func cast_skill(index: int) -> bool:
	if not is_alive or stun_timer > 0.0 or index < 0 or index >= 3:
		return false
	var sk: Dictionary = hero_data["skills"][index]
	var mana_cost := float(sk["mana"])
	if skill_cooldowns[index] > 0.0 or mana < mana_cost:
		return false

	mana -= mana_cost
	skill_cooldowns[index] = float(sk["cd"])
	skill_max_cds[index] = float(sk["cd"])

	if hero_id == "zawgyi":
		buff_timer = maxf(buff_timer, 2.0)
		buff_speed_mult = maxf(buff_speed_mult, 1.25)

	var aim_dir := facing
	var target := find_nearest_enemy(float(sk.get("range", 360.0)) + 90.0, true)
	if target != null:
		aim_dir = (target.global_position - global_position).normalized()
		facing = aim_dir

	var dmg_bonus := 1.1 if hero_id == "gambira_sayar" else 1.0
	var base_dmg := (float(sk.get("dmg", 0.0)) + get_effective_atk() * float(sk.get("scale", 0.0))) * dmg_bonus
	var col: Color = sk.get("color", hero_data["primary_color"])
	var radius := float(sk.get("radius", 120.0))
	var stun := float(sk.get("stun", 0.0))
	var slow := float(sk.get("slow", 0.0))
	var slow_dur := float(sk.get("slow_dur", 1.5))

	match String(sk["type"]):
		"projectile":
			var count := int(sk.get("count", 1))
			var spread := float(sk.get("spread", 0.14))
			for i in range(count):
				var offset_ang := (float(i) - float(count - 1) * 0.5) * spread
				var p := Projectile.new()
				p.source_unit = self
				p.team = team
				p.direction = aim_dir.rotated(offset_ang)
				p.speed = float(sk.get("speed", 600.0))
				p.damage = base_dmg
				p.hit_radius = radius
				p.max_distance = float(sk.get("range", 380.0))
				p.slow_amount = slow
				p.slow_duration = slow_dur
				p.stun_duration = stun
				p.color = col
				p.global_position = global_position
				get_parent().add_child(p)
		"cone_slash":
			VfxEffect.spawn_slash(get_parent(), global_position, aim_dir, radius * 1.15, col, 0.3)
			_damage_enemies_in_radius(global_position + aim_dir * 60.0, radius, base_dmg, stun, slow, slow_dur)
		"aoe_self":
			VfxEffect.spawn_blast(get_parent(), global_position, radius, col, 0.45)
			_damage_enemies_in_radius(global_position, radius, base_dmg, stun, slow, slow_dur)
			if sk.has("shield"):
				apply_shield(float(sk["shield"]))
			if sk.has("heal"):
				heal(float(sk["heal"]))
		"aoe_target":
			var blast_pos := target.global_position if target != null else global_position + aim_dir * minf(float(sk.get("range", 320.0)) * 0.7, 260.0)
			VfxEffect.spawn_blast(get_parent(), blast_pos, radius, col, 0.5)
			_damage_enemies_in_radius(blast_pos, radius, base_dmg, stun, slow, slow_dur)
		"dash_strike":
			var dash_dist := float(sk.get("range", 220.0))
			var dur := 0.18
			dash_velocity = aim_dir * (dash_dist / dur)
			dash_timer = dur
			VfxEffect.spawn_ring(get_parent(), global_position, radius, col, 0.35)
			_damage_enemies_in_radius(global_position + aim_dir * dash_dist * 0.55, radius * 1.15, base_dmg, stun, slow, slow_dur)
			if sk.has("shield"):
				apply_shield(float(sk["shield"]))
		"heal_shield":
			VfxEffect.spawn_blast(get_parent(), global_position, radius, col, 0.5)
			var h_amt := float(sk.get("heal", 0.0))
			var s_amt := float(sk.get("shield", 0.0))
			for u in get_tree().get_nodes_in_group("combat_units"):
				var ally := u as BaseUnit
				if ally != null and ally.is_alive and ally.team == team and ally.is_hero:
					if global_position.distance_to(ally.global_position) <= radius:
						if h_amt > 0.0:
							ally.heal(h_amt)
						if s_amt > 0.0:
							ally.apply_shield(s_amt)
			if base_dmg > 10.0:
				_damage_enemies_in_radius(global_position, radius, base_dmg, stun, slow, slow_dur)
			if is_player:
				AudioManager.play_sfx("heal", -6.0)
		"buff":
			buff_timer = float(sk.get("duration", 3.5))
			buff_speed_mult = float(sk.get("speed_mult", 1.3))
			buff_atk_mult = float(sk.get("atk_mult", 1.25))
			if sk.has("shield"):
				apply_shield(float(sk["shield"]))
			VfxEffect.spawn_ring(get_parent(), global_position, 72.0, col, 0.4)

	if is_player:
		AudioManager.play_sfx("ult" if index == 2 else "skill", -6.0)
		var voice_ev := "ult" if index == 2 else ("skill1" if index == 0 else "skill2")
		AudioManager.play_hero_voice(hero_id, voice_ev)

	stats_updated.emit(self)
	return true


func _damage_enemies_in_radius(center: Vector2, radius: float, dmg: float, stun: float, slow: float, slow_dur: float) -> void:
	for u in get_tree().get_nodes_in_group("combat_units"):
		if not is_instance_valid(u):
			continue
		var enemy := u as BaseUnit
		if enemy == null or not enemy.is_alive or enemy.team == team:
			continue
		if center.distance_to(enemy.global_position) <= radius + enemy.body_radius:
			enemy.take_damage(dmg, self, false)
			if stun > 0.0:
				enemy.apply_stun(stun)
			if slow > 0.0:
				enemy.apply_slow(slow, slow_dur)


func _die(killer: Node2D) -> void:
	super._die(killer)
	deaths += 1
	respawn_timer = 4.5 + float(level) * 1.1
	visible = false

	var k_team := 1 - team
	var k_name := "ရန်သူ"
	var k_is_player := false
	if killer != null and is_instance_valid(killer):
		var kb := killer as BaseUnit
		if kb != null:
			k_team = kb.team
			k_name = kb.unit_name
		var kh := killer as HeroUnit
		if kh != null:
			k_is_player = kh.is_player
			kh.gain_reward(210, 220.0, true)

	GameState.register_kill(k_team, k_name, unit_name, k_is_player, is_player)
	VfxEffect.spawn_blast(get_parent(), global_position, 95.0, Color("#f87171"), 0.55)
	if is_player or k_is_player:
		AudioManager.play_sfx("kill", -5.0)
		if is_player:
			AudioManager.play_hero_voice(hero_id, "death")


func _respawn() -> void:
	is_alive = true
	visible = true
	position = spawn_pos
	hp = max_hp
	mana = max_mana
	shield = 0.0
	stun_timer = 0.0
	slow_timer = 0.0
	slow_amount = 0.0
	VfxEffect.spawn_ring(get_parent(), global_position, 70.0, Color("#38bdf8"), 0.5)
	stats_updated.emit(self)


func _draw() -> void:
	if not is_alive:
		return
	var primary: Color = hero_data["primary_color"]
	var secondary: Color = hero_data["secondary_color"]
	var team_ring := Color("#3b82f6") if team == 0 else Color("#ef4444")

	# Shadow
	draw_circle(Vector2(0, 7), body_radius * 1.04, Color(0, 0, 0, 0.35))

	# Player highlight halo
	if is_player:
		draw_arc(Vector2.ZERO, body_radius + 8.0 + sin(anim_time * 4.0) * 2.0, 0.0, TAU, 36, Color("#fde047", 0.78), 2.5)

	# Jungle buff aura
	if jungle_buff_timer > 0.0:
		var bcol := Color("#facc15") if jungle_buff_type == "atk" else Color("#34d399")
		draw_arc(Vector2.ZERO, body_radius + 5.0, anim_time * 2.0, anim_time * 2.0 + PI * 1.3, 24, bcol, 3.0)

	# Body & team border
	var body_col := Color.WHITE if hit_flash > 0.1 else primary
	draw_circle(Vector2.ZERO, body_radius, body_col)
	draw_arc(Vector2.ZERO, body_radius, 0.0, TAU, 28, secondary, 3.5)
	draw_arc(Vector2.ZERO, body_radius + 2.5, 0.0, TAU, 28, team_ring, 2.5)

	# Direction weapon indicator
	var tip := facing * (body_radius + 12.0)
	draw_line(facing * (body_radius * 0.5), tip, Color("#fde68a"), 4.0)
	draw_circle(tip, 4.0, secondary)

	# Center Burmese Emblem
	var font := ThemeDB.fallback_font
	if font:
		var emblem := String(hero_data.get("emblem", "★"))
		draw_string(font, Vector2(-18, 5), emblem, HORIZONTAL_ALIGNMENT_CENTER, 36, 12, Color("#111827"))
		# Level pill
		draw_circle(Vector2(-body_radius - 6, -body_radius - 14), 9.0, Color("#1f2937"))
		draw_arc(Vector2(-body_radius - 6, -body_radius - 14), 9.0, 0.0, TAU, 16, Color("#facc15"), 1.5)
		draw_string(font, Vector2(-body_radius - 12, -body_radius - 10), str(level), HORIZONTAL_ALIGNMENT_CENTER, 12, 10, Color.WHITE)
		# Hero Name
		draw_string(font, Vector2(-60, -body_radius - 26), unit_name, HORIZONTAL_ALIGNMENT_CENTER, 120, 12, Color.WHITE)

	# Stun stars
	if stun_timer > 0.0:
		for s in range(3):
			var a := anim_time * 6.0 + s * TAU / 3.0
			draw_circle(Vector2(cos(a) * 18.0, -body_radius - 4.0 + sin(a) * 5.0), 3.5, Color("#fde047"))

	draw_health_bar(-body_radius - 19.0, 56.0, 7.0, true)
