class_name TurretUnit
extends BaseUnit

## TurretUnit
## Defensive Myanmar pagoda tower and Base/Nexus crystal.

var current_target: BaseUnit = null
var pulse_time: float = 0.0


func setup(p_name: String, p_team: int, p_is_base: bool, pos: Vector2) -> void:
	unit_name = p_name
	team = p_team
	is_structure = true
	is_base = p_is_base
	position = pos
	body_radius = 52.0 if p_is_base else 36.0
	max_hp = 3600.0 if p_is_base else 1700.0
	hp = max_hp
	max_mana = 0.0
	mana = 0.0
	atk = 115.0 if p_is_base else 92.0
	armor = 28.0 if p_is_base else 20.0
	atk_range = 360.0 if p_is_base else 320.0
	atk_rate = 0.9 if p_is_base else 0.78
	z_index = 6


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if not is_alive:
		return
	pulse_time += delta

	# Validate current target
	if current_target != null:
		if not is_instance_valid(current_target) or not current_target.is_alive:
			current_target = null
		elif global_position.distance_to(current_target.global_position) > atk_range + current_target.body_radius:
			current_target = null

	if current_target == null:
		# Prioritize minions first like classic MOBA turrets
		current_target = _find_turret_target()

	if current_target != null and atk_cooldown <= 0.0:
		atk_cooldown = 1.0 / atk_rate
		_fire_at(current_target)

	queue_redraw()


func _find_turret_target() -> BaseUnit:
	var best_minion: BaseUnit = null
	var best_minion_dist := 999999.0
	var best_hero: BaseUnit = null
	var best_hero_dist := 999999.0
	for u in get_tree().get_nodes_in_group("combat_units"):
		if not is_instance_valid(u):
			continue
		var bu := u as BaseUnit
		if bu == null or not bu.is_alive or bu.team == team or bu.team == 2:
			continue
		var d := global_position.distance_to(bu.global_position)
		if d > atk_range + bu.body_radius:
			continue
		if bu.is_hero:
			if d < best_hero_dist:
				best_hero_dist = d
				best_hero = bu
		else:
			if d < best_minion_dist:
				best_minion_dist = d
				best_minion = bu
	return best_minion if best_minion != null else best_hero


func _fire_at(target: BaseUnit) -> void:
	var p := Projectile.new()
	p.source_unit = self
	p.target_unit = target
	p.team = team
	p.homing = true
	p.speed = 620.0
	p.damage = atk
	p.hit_radius = 18.0
	p.max_distance = atk_range + 150.0
	p.color = Color("#60a5fa") if team == 0 else Color("#f87171")
	p.global_position = global_position + Vector2(0, -18)
	get_parent().add_child(p)
	AudioManager.play_sfx("turret", -14.0)


func _die(killer: Node2D) -> void:
	super._die(killer)
	VfxEffect.spawn_blast(get_parent(), global_position, body_radius * 3.2, Color("#fbbf24"), 0.8)
	VfxEffect.spawn_text(get_parent(), global_position, "%s ပျက်စီး!" % unit_name, Color("#fde047"), 22)
	AudioManager.play_sfx("ult", -6.0)
	if not is_base:
		queue_free()
	else:
		visible = false


func _draw() -> void:
	if not is_alive:
		return
	var team_col := Color("#3b82f6") if team == 0 else Color("#ef4444")
	var gold := Color("#f59e0b")
	var light_gold := Color("#fde68a")

	# Range ring (subtle)
	draw_arc(Vector2.ZERO, atk_range, 0.0, TAU, 56, Color(team_col.r, team_col.g, team_col.b, 0.14), 2.0)

	# Shadow
	draw_circle(Vector2(0, 10), body_radius * 1.05, Color(0, 0, 0, 0.35))

	# Stone octagonal base
	var pts := PackedVector2Array()
	for i in range(8):
		var a := i * TAU / 8.0 + PI / 8.0
		pts.append(Vector2(cos(a), sin(a)) * body_radius)
	draw_colored_polygon(pts, Color("#4b3f35"))
	draw_polyline(pts + PackedVector2Array([pts[0]]), gold, 3.0)

	# Pagoda tiers
	var tier_count := 3 if is_base else 2
	for t in range(tier_count):
		var r := body_radius * (0.78 - t * 0.22)
		var y_off := -t * 10.0
		draw_circle(Vector2(0, y_off), r, team_col.darkened(0.15 * t) if t == 0 else gold.darkened(0.1 * t))
		draw_arc(Vector2(0, y_off), r, 0.0, TAU, 24, light_gold, 2.0)

	# Floating golden crystal spire
	var bob := sin(pulse_time * 3.0) * 4.0
	var crystal_y := (-30.0 if is_base else -22.0) + bob
	var c_pts := PackedVector2Array([
		Vector2(0, crystal_y - 16),
		Vector2(10, crystal_y),
		Vector2(0, crystal_y + 12),
		Vector2(-10, crystal_y),
	])
	draw_colored_polygon(c_pts, light_gold if hit_flash <= 0.05 else Color.WHITE)
	draw_polyline(c_pts + PackedVector2Array([c_pts[0]]), team_col, 2.0)

	# Target lock laser
	if current_target != null and is_instance_valid(current_target) and current_target.is_alive:
		var rel := current_target.global_position - global_position
		draw_line(Vector2(0, crystal_y), rel, Color(team_col.r, team_col.g, team_col.b, 0.45), 2.0)

	draw_health_bar(-body_radius - (32.0 if is_base else 24.0), body_radius * 2.1, 9.0, false)
