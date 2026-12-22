class_name MinionUnit
extends BaseUnit

## MinionUnit
## Lane minion that marches toward the enemy Base and fights nearby enemies.

var is_ranged: bool = false
var target_pos: Vector2 = Vector2.ZERO
var gold_value: int = 24
var xp_value: float = 42.0


func setup(p_team: int, ranged: bool, start_pos: Vector2, enemy_base_pos: Vector2) -> void:
	team = p_team
	is_ranged = ranged
	unit_name = "လေးသည်" if ranged else "တပ်သား"
	position = start_pos
	target_pos = enemy_base_pos
	body_radius = 13.0 if ranged else 15.0
	max_hp = 230.0 if ranged else 360.0
	hp = max_hp
	atk = 28.0 if ranged else 22.0
	armor = 5.0 if ranged else 10.0
	move_speed = 152.0
	atk_range = 200.0 if ranged else 55.0
	atk_rate = 0.85 if ranged else 0.95
	gold_value = 28 if ranged else 22
	xp_value = 46.0 if ranged else 38.0
	z_index = 4


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if not is_alive or stun_timer > 0.0:
		queue_redraw()
		return

	var enemy := find_nearest_enemy(260.0, false)
	if enemy != null:
		var to_enemy := enemy.global_position - global_position
		var dist := to_enemy.length()
		facing = to_enemy.normalized() if dist > 0.01 else facing
		if dist <= atk_range + enemy.body_radius:
			if atk_cooldown <= 0.0:
				atk_cooldown = 1.0 / atk_rate
				_attack(enemy)
		else:
			global_position += facing * get_effective_speed() * delta
	else:
		var to_base := target_pos - global_position
		if to_base.length() > 16.0:
			facing = to_base.normalized()
			global_position += facing * get_effective_speed() * delta

	clamp_to_world()
	queue_redraw()


func _attack(target: BaseUnit) -> void:
	if is_ranged:
		var p := Projectile.new()
		p.source_unit = self
		p.target_unit = target
		p.team = team
		p.homing = true
		p.speed = 460.0
		p.damage = get_effective_atk()
		p.hit_radius = 9.0
		p.max_distance = atk_range + 80.0
		p.color = Color("#93c5fd") if team == 0 else Color("#fca5a5")
		p.global_position = global_position
		get_parent().add_child(p)
	else:
		target.take_damage(get_effective_atk(), self, false)


func _die(killer: Node2D) -> void:
	super._die(killer)
	if killer != null and is_instance_valid(killer) and killer.has_method("gain_reward"):
		killer.gain_reward(gold_value, xp_value, false)
	else:
		# Nearby allied hero gets partial XP
		for u in get_tree().get_nodes_in_group("combat_units"):
			var h := u as HeroUnit
			if h != null and h.is_alive and h.team != team:
				if global_position.distance_to(h.global_position) < 340.0:
					h.gain_reward(int(gold_value * 0.4), xp_value * 0.7, false)
	VfxEffect.spawn_ring(get_parent(), global_position, body_radius * 1.8, Color("#e2e8f0"), 0.25)
	queue_free()


func _draw() -> void:
	var col := Color("#2563eb") if team == 0 else Color("#dc2626")
	if hit_flash > 0.1:
		col = Color.WHITE
	# Shadow
	draw_circle(Vector2(0, 5), body_radius, Color(0, 0, 0, 0.28))
	if is_ranged:
		# Diamond archer
		var pts := PackedVector2Array([
			facing * body_radius * 1.15,
			facing.orthogonal() * body_radius * 0.85,
			-facing * body_radius * 0.9,
			-facing.orthogonal() * body_radius * 0.85,
		])
		draw_colored_polygon(pts, col)
		draw_polyline(pts + PackedVector2Array([pts[0]]), Color("#fde68a"), 1.5)
	else:
		draw_circle(Vector2.ZERO, body_radius, col)
		draw_arc(Vector2.ZERO, body_radius, 0.0, TAU, 20, Color("#fde68a"), 2.0)
	draw_health_bar(-body_radius - 10.0, 28.0, 4.0, false)
