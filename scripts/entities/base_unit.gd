class_name BaseUnit
extends Node2D

## BaseUnit
## Shared base class for Heroes, Minions, Turrets, Bases, and Jungle Monsters.

signal died(unit: BaseUnit, killer: Node2D)

@export var unit_name: String = "Unit"
@export var team: int = 0 # 0 = Blue (Player side), 1 = Red (Enemy side), 2 = Neutral
@export var is_structure: bool = false
@export var is_hero: bool = false
@export var is_base: bool = false
@export var body_radius: float = 22.0

var max_hp: float = 500.0
var hp: float = 500.0
var max_mana: float = 200.0
var mana: float = 200.0
var shield: float = 0.0
var atk: float = 40.0
var armor: float = 10.0
var move_speed: float = 200.0
var atk_range: float = 100.0
var atk_rate: float = 1.0 # attacks per second

var atk_cooldown: float = 0.0
var is_alive: bool = true

var stun_timer: float = 0.0
var slow_timer: float = 0.0
var slow_amount: float = 0.0
var buff_timer: float = 0.0
var buff_speed_mult: float = 1.0
var buff_atk_mult: float = 1.0

var hit_flash: float = 0.0
var last_attacker: Node2D = null
var last_attack_time: float = -10.0
var facing: Vector2 = Vector2.RIGHT

var world_bounds := Rect2(Vector2(60, 60), Vector2(3080, 1480))


func _ready() -> void:
	add_to_group("combat_units")
	if team == 0:
		add_to_group("team_blue")
	elif team == 1:
		add_to_group("team_red")
	else:
		add_to_group("team_neutral")


func _physics_process(delta: float) -> void:
	if atk_cooldown > 0.0:
		atk_cooldown -= delta
	if stun_timer > 0.0:
		stun_timer -= delta
	if slow_timer > 0.0:
		slow_timer -= delta
		if slow_timer <= 0.0:
			slow_amount = 0.0
	if buff_timer > 0.0:
		buff_timer -= delta
		if buff_timer <= 0.0:
			buff_speed_mult = 1.0
			buff_atk_mult = 1.0
	if hit_flash > 0.0:
		hit_flash -= delta * 5.0


func get_effective_atk() -> float:
	return atk * buff_atk_mult


func get_effective_speed() -> float:
	return move_speed * buff_speed_mult * (1.0 - slow_amount)


func apply_stun(duration: float) -> void:
	if not is_alive or is_structure:
		return
	stun_timer = maxf(stun_timer, duration)
	if get_parent():
		VfxEffect.spawn_text(get_parent(), global_position, "မူး!", Color("#fde047"), 16)


func apply_slow(amount: float, duration: float) -> void:
	if not is_alive or is_structure:
		return
	slow_amount = maxf(slow_amount, clampf(amount, 0.0, 0.75))
	slow_timer = maxf(slow_timer, duration)


func apply_shield(amount: float) -> void:
	if not is_alive:
		return
	shield += amount
	if get_parent():
		VfxEffect.spawn_text(get_parent(), global_position, "+%d🛡" % int(amount), Color("#7dd3fc"), 15)


func heal(amount: float) -> void:
	if not is_alive:
		return
	var before := hp
	hp = minf(hp + amount, max_hp)
	var gained := hp - before
	if gained > 5.0 and get_parent():
		VfxEffect.spawn_text(get_parent(), global_position, "+%d" % int(gained), Color("#4ade80"), 16)


func take_damage(raw_amount: float, attacker: Node2D = null, is_crit: bool = false) -> void:
	if not is_alive:
		return
	var mitigation := 100.0 / (100.0 + maxf(armor, 0.0))
	var dmg := maxf(raw_amount * mitigation, 5.0)
	hit_flash = 1.0

	if attacker != null and is_instance_valid(attacker):
		last_attacker = attacker
		last_attack_time = Time.get_ticks_msec() / 1000.0

	if shield > 0.0:
		var absorbed := minf(shield, dmg)
		shield -= absorbed
		dmg -= absorbed

	hp -= dmg
	if get_parent() and dmg >= 8.0:
		var col := Color("#fde047") if is_crit else (Color("#f87171") if team == 0 else Color("#ffffff"))
		var prefix := "CRIT " if is_crit else ""
		VfxEffect.spawn_text(get_parent(), global_position, "%s-%d" % [prefix, int(dmg)], col, 20 if is_crit else 15)

	if hp <= 0.0:
		hp = 0.0
		_die(attacker)


func _die(killer: Node2D) -> void:
	if not is_alive:
		return
	is_alive = false
	died.emit(self, killer)


func find_nearest_enemy(search_range: float, prefer_heroes: bool = false) -> BaseUnit:
	var best: BaseUnit = null
	var best_score := 999999.0
	for u in get_tree().get_nodes_in_group("combat_units"):
		if u == self or not is_instance_valid(u):
			continue
		var bu := u as BaseUnit
		if bu == null or not bu.is_alive:
			continue
		if bu.team == team:
			continue
		var dist := global_position.distance_to(bu.global_position)
		if dist > search_range + bu.body_radius:
			continue
		var score := dist
		if prefer_heroes and bu.is_hero:
			score -= 120.0
		elif bu.is_structure and not prefer_heroes:
			score += 40.0
		if score < best_score:
			best_score = score
			best = bu
	return best


func clamp_to_world() -> void:
	global_position.x = clampf(global_position.x, world_bounds.position.x, world_bounds.end.x)
	global_position.y = clampf(global_position.y, world_bounds.position.y, world_bounds.end.y)


func draw_health_bar(y_offset: float, bar_w: float, bar_h: float, show_mana: bool = false) -> void:
	var x0 := -bar_w * 0.5
	# Background
	draw_rect(Rect2(x0 - 1, y_offset - 1, bar_w + 2, bar_h + 2), Color(0, 0, 0, 0.75))
	var ratio := clampf(hp / maxf(max_hp, 1.0), 0.0, 1.0)
	var hp_col := Color("#22c55e") if team == 0 else (Color("#ef4444") if team == 1 else Color("#f59e0b"))
	draw_rect(Rect2(x0, y_offset, bar_w * ratio, bar_h), hp_col)

	if shield > 0.0:
		var s_ratio := clampf(shield / maxf(max_hp, 1.0), 0.0, 1.0)
		draw_rect(Rect2(x0, y_offset, bar_w * s_ratio, bar_h), Color(0.85, 0.96, 1.0, 0.72))

	if show_mana and max_mana > 0.0:
		var m_y := y_offset + bar_h + 2.0
		draw_rect(Rect2(x0 - 1, m_y, bar_w + 2, 5.0), Color(0, 0, 0, 0.7))
		var m_ratio := clampf(mana / maxf(max_mana, 1.0), 0.0, 1.0)
		draw_rect(Rect2(x0, m_y + 1, bar_w * m_ratio, 3.0), Color("#38bdf8"))
