class_name JungleMonster
extends BaseUnit

## JungleMonster
## Neutral river/jungle buff monster (Golden Naga / Jade Golem).

var home_pos: Vector2 = Vector2.ZERO
var buff_type: String = "atk" # "atk" or "regen"
var gold_value: int = 95
var xp_value: float = 120.0
var aggro_range: float = 220.0
var leash_range: float = 340.0
var active_target: BaseUnit = null


func setup(p_name: String, pos: Vector2, p_buff_type: String) -> void:
	unit_name = p_name
	team = 2 # Neutral
	position = pos
	home_pos = pos
	buff_type = p_buff_type
	body_radius = 28.0 if p_buff_type == "atk" else 25.0
	max_hp = 1150.0 if p_buff_type == "atk" else 980.0
	hp = max_hp
	atk = 44.0 if p_buff_type == "atk" else 34.0
	armor = 16.0
	move_speed = 165.0
	atk_range = 75.0
	atk_rate = 0.8
	z_index = 5


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if not is_alive or stun_timer > 0.0:
		queue_redraw()
		return

	if active_target != null:
		if not is_instance_valid(active_target) or not active_target.is_alive:
			active_target = null
		elif home_pos.distance_to(global_position) > leash_range:
			active_target = null

	if active_target == null and last_attacker != null and is_instance_valid(last_attacker):
		var la := last_attacker as BaseUnit
		if la != null and la.is_alive and global_position.distance_to(la.global_position) < leash_range:
			active_target = la

	if active_target != null:
		var to_t := active_target.global_position - global_position
		var dist := to_t.length()
		facing = to_t.normalized() if dist > 0.01 else facing
		if dist <= atk_range + active_target.body_radius:
			if atk_cooldown <= 0.0:
				atk_cooldown = 1.0 / atk_rate
				active_target.take_damage(atk, self, false)
		else:
			global_position += facing * get_effective_speed() * delta
	else:
		var to_home := home_pos - global_position
		if to_home.length() > 10.0:
			global_position += to_home.normalized() * get_effective_speed() * delta
			hp = minf(hp + 60.0 * delta, max_hp)

	queue_redraw()


func _die(killer: Node2D) -> void:
	super._die(killer)
	if killer != null and is_instance_valid(killer):
		if killer.has_method("gain_reward"):
			killer.gain_reward(gold_value, xp_value, false)
		if killer.has_method("apply_jungle_buff"):
			killer.apply_jungle_buff(buff_type)
	VfxEffect.spawn_blast(get_parent(), global_position, 90.0, Color("#facc15") if buff_type == "atk" else Color("#34d399"), 0.5)
	queue_free()


func _draw() -> void:
	var col := Color("#f59e0b") if buff_type == "atk" else Color("#10b981")
	if hit_flash > 0.1:
		col = Color.WHITE
	draw_circle(Vector2(0, 6), body_radius, Color(0, 0, 0, 0.3))
	draw_circle(Vector2.ZERO, body_radius, col)
	draw_arc(Vector2.ZERO, body_radius + 4.0, 0.0, TAU, 24, Color(col.r, col.g, col.b, 0.5), 2.5)
	var font := ThemeDB.fallback_font
	if font:
		var tag := "နဂါး" if buff_type == "atk" else "ကျောက်စိမ်း"
		draw_string(font, Vector2(-22, 6), tag, HORIZONTAL_ALIGNMENT_CENTER, 44, 12, Color("#111827"))
	draw_health_bar(-body_radius - 14.0, 56.0, 6.0, false)
