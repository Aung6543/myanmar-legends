extends Node2D

## MatchController
## Orchestrates the 3v3 MOBA arena: map, bases, turrets, heroes, minion waves,
## jungle monsters, camera follow, and GameHud.

var arena_map: ArenaMap
var entities_root: Node2D
var camera: Camera2D
var hud: GameHud

var player_hero: HeroUnit
var blue_base: TurretUnit
var red_base: TurretUnit

var wave_timer: float = 2.0
var jungle_respawn_timer: float = 0.0
var top_monster: JungleMonster = null
var bot_monster: JungleMonster = null


func _ready() -> void:
	if GameState.blue_team_ids.is_empty():
		GameState.prepare_match()

	# World map
	arena_map = ArenaMap.new()
	add_child(arena_map)

	entities_root = Node2D.new()
	entities_root.name = "Entities"
	add_child(entities_root)

	# Camera
	camera = Camera2D.new()
	camera.enabled = true
	camera.zoom = Vector2(0.95, 0.95)
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(ArenaMap.MAP_WIDTH)
	camera.limit_bottom = int(ArenaMap.MAP_HEIGHT)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 6.5
	add_child(camera)

	_spawn_structures()
	_spawn_heroes()
	_spawn_jungle_monsters()

	# HUD overlay
	hud = GameHud.new()
	add_child(hud)
	hud.setup(player_hero, camera)

	if player_hero != null:
		camera.global_position = player_hero.global_position


func _process(delta: float) -> void:
	if GameState.match_over:
		return

	GameState.match_time += delta

	if player_hero != null and is_instance_valid(player_hero):
		if player_hero.is_alive:
			camera.global_position = player_hero.global_position

	# Minion waves every 16s
	wave_timer -= delta
	if wave_timer <= 0.0:
		wave_timer = 16.0
		_spawn_minion_wave()

	# Respawn jungle buff monsters every 55s if cleared
	if not is_instance_valid(top_monster) or not is_instance_valid(bot_monster):
		jungle_respawn_timer += delta
		if jungle_respawn_timer >= 55.0:
			jungle_respawn_timer = 0.0
			_spawn_jungle_monsters()


func _spawn_structures() -> void:
	# Blue structures
	blue_base = _make_turret("မြန်မာအခြေစိုက်စခန်း", 0, true, ArenaMap.BLUE_BASE)
	blue_base.died.connect(_on_base_destroyed)
	_make_turret("အတွင်းတာဝါ (ပြာ)", 0, false, Vector2(690, ArenaMap.LANE_Y))
	_make_turret("အပြင်တာဝါ (ပြာ)", 0, false, Vector2(1140, ArenaMap.LANE_Y))

	# Red structures
	red_base = _make_turret("ရန်သူအခြေစိုက်စခန်း", 1, true, ArenaMap.RED_BASE)
	red_base.died.connect(_on_base_destroyed)
	_make_turret("အတွင်းတာဝါ (နီ)", 1, false, Vector2(2510, ArenaMap.LANE_Y))
	_make_turret("အပြင်တာဝါ (နီ)", 1, false, Vector2(2060, ArenaMap.LANE_Y))


func _make_turret(t_name: String, team: int, is_base: bool, pos: Vector2) -> TurretUnit:
	var t := TurretUnit.new()
	t.setup(t_name, team, is_base, pos)
	entities_root.add_child(t)
	return t


func _spawn_heroes() -> void:
	var blue_spawns := [
		Vector2(450, ArenaMap.LANE_Y),
		Vector2(380, ArenaMap.LANE_Y - 120),
		Vector2(380, ArenaMap.LANE_Y + 120),
	]
	var red_spawns := [
		Vector2(2750, ArenaMap.LANE_Y),
		Vector2(2820, ArenaMap.LANE_Y - 120),
		Vector2(2820, ArenaMap.LANE_Y + 120),
	]

	for i in range(GameState.blue_team_ids.size()):
		var h := HeroUnit.new()
		var is_p := (i == 0)
		h.setup(GameState.blue_team_ids[i], 0, is_p, blue_spawns[i], ArenaMap.RED_BASE)
		entities_root.add_child(h)
		if is_p:
			player_hero = h

	for i in range(GameState.red_team_ids.size()):
		var h := HeroUnit.new()
		h.setup(GameState.red_team_ids[i], 1, false, red_spawns[i], ArenaMap.BLUE_BASE)
		entities_root.add_child(h)


func _spawn_minion_wave() -> void:
	# Blue wave: 2 melee + 1 ranged
	for offset in [Vector2(0, -34), Vector2(0, 34)]:
		var m := MinionUnit.new()
		m.setup(0, false, ArenaMap.BLUE_BASE + Vector2(180, 0) + offset, ArenaMap.RED_BASE)
		entities_root.add_child(m)
	var mr := MinionUnit.new()
	mr.setup(0, true, ArenaMap.BLUE_BASE + Vector2(125, 0), ArenaMap.RED_BASE)
	entities_root.add_child(mr)

	# Red wave: 2 melee + 1 ranged
	for offset in [Vector2(0, -34), Vector2(0, 34)]:
		var m2 := MinionUnit.new()
		m2.setup(1, false, ArenaMap.RED_BASE - Vector2(180, 0) + offset, ArenaMap.BLUE_BASE)
		entities_root.add_child(m2)
	var mr2 := MinionUnit.new()
	mr2.setup(1, true, ArenaMap.RED_BASE - Vector2(125, 0), ArenaMap.BLUE_BASE)
	entities_root.add_child(mr2)


func _spawn_jungle_monsters() -> void:
	if not is_instance_valid(top_monster):
		top_monster = JungleMonster.new()
		top_monster.setup("ရွှေနဂါး", Vector2(1600, 320), "atk")
		entities_root.add_child(top_monster)
	if not is_instance_valid(bot_monster):
		bot_monster = JungleMonster.new()
		bot_monster.setup("ကျောက်စိမ်းဘီလူး", Vector2(1600, 1280), "regen")
		entities_root.add_child(bot_monster)


func _on_base_destroyed(unit: BaseUnit, _killer: Node2D) -> void:
	if GameState.match_over:
		return
	GameState.match_over = true
	GameState.winner_team = 1 if unit.team == 0 else 0
	var player_won := (GameState.winner_team == 0)
	AudioManager.play_sfx("victory" if player_won else "defeat", -4.0)
	if hud != null:
		hud.show_end_screen(player_won)
