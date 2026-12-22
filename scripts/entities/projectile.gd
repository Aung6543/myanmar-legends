class_name Projectile
extends Node2D

## Projectile
## Handles both homing basic-attack/turret shots and directional skillshots.

var source_unit: Node2D = null
var target_unit: Node2D = null
var team: int = 0
var direction: Vector2 = Vector2.RIGHT
var speed: float = 560.0
var damage: float = 50.0
var hit_radius: float = 20.0
var max_distance: float = 400.0
var traveled: float = 0.0
var color: Color = Color("#fde047")
var slow_amount: float = 0.0
var slow_duration: float = 0.0
var stun_duration: float = 0.0
var is_crit: bool = false
var homing: bool = false
var alive: bool = true


func _ready() -> void:
	z_index = 18


func _process(delta: float) -> void:
	if not alive:
		return

	if homing:
		if not is_instance_valid(target_unit) or not target_unit.get("is_alive"):
			queue_free()
			return
		var to_target: Vector2 = target_unit.global_position - global_position
		var dist := to_target.length()
		var step := speed * delta
		if dist <= step + hit_radius:
			_apply_hit(target_unit)
			return
		direction = to_target / dist
		global_position += direction * step
		traveled += step
	else:
		var step := speed * delta
		global_position += direction * step
		traveled += step
		var hit := _find_enemy_hit()
		if hit != null:
			_apply_hit(hit)
			return

	if traveled >= max_distance:
		VfxEffect.spawn_ring(get_parent(), global_position, hit_radius * 1.4, color, 0.2)
		queue_free()
		return

	queue_redraw()


func _find_enemy_hit() -> Node2D:
	var units := get_tree().get_nodes_in_group("combat_units")
	for u in units:
		if not is_instance_valid(u) or not u.get("is_alive"):
			continue
		if u.get("team") == team:
			continue
		var u_radius: float = float(u.get("body_radius"))
		if global_position.distance_to(u.global_position) <= hit_radius + u_radius:
			return u
	return null


func _apply_hit(victim: Node2D) -> void:
	alive = false
	if is_instance_valid(victim) and victim.has_method("take_damage"):
		victim.take_damage(damage, source_unit, is_crit)
		if slow_amount > 0.0 and victim.has_method("apply_slow"):
			victim.apply_slow(slow_amount, slow_duration)
		if stun_duration > 0.0 and victim.has_method("apply_stun"):
			victim.apply_stun(stun_duration)
	VfxEffect.spawn_ring(get_parent(), global_position, hit_radius * 1.8, color, 0.22)
	queue_free()


func _draw() -> void:
	var trail := -direction * 18.0
	draw_line(trail, Vector2.ZERO, Color(color.r, color.g, color.b, 0.55), hit_radius * 0.55)
	draw_circle(Vector2.ZERO, hit_radius * 0.55, color)
	draw_circle(Vector2.ZERO, hit_radius * 0.28, Color.WHITE)
