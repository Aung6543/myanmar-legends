extends Node

## GameState (Autoload)
## Holds match configuration, selected player hero, team rosters, and live scoreboard.

signal score_changed(blue_kills: int, red_kills: int)
signal kill_feed_added(text: String, color: Color)

var selected_hero_id: String = "kyansittha"
var blue_team_ids: Array[String] = []
var red_team_ids: Array[String] = []

var blue_kills: int = 0
var red_kills: int = 0
var match_time: float = 0.0
var match_over: bool = false
var winner_team: int = -1 # 0 = Blue, 1 = Red

var player_kills: int = 0
var player_deaths: int = 0
var player_assists: int = 0

var ai_difficulty: String = "Normal"


func prepare_match() -> void:
	blue_kills = 0
	red_kills = 0
	match_time = 0.0
	match_over = false
	winner_team = -1
	player_kills = 0
	player_deaths = 0
	player_assists = 0

	var exclude: Array[String] = [selected_hero_id]
	var allies: Array[String] = HeroDatabase.get_random_hero_ids(2, exclude)
	blue_team_ids = [selected_hero_id]
	for id in allies:
		blue_team_ids.append(id)
		exclude.append(id)

	red_team_ids = HeroDatabase.get_random_hero_ids(3, exclude)


func register_kill(killer_team: int, killer_name: String, victim_name: String, killer_is_player: bool, victim_is_player: bool) -> void:
	if killer_team == 0:
		blue_kills += 1
	elif killer_team == 1:
		red_kills += 1

	if killer_is_player:
		player_kills += 1
	if victim_is_player:
		player_deaths += 1

	score_changed.emit(blue_kills, red_kills)
	var col := Color("#60a5fa") if killer_team == 0 else Color("#f87171")
	kill_feed_added.emit("%s ⚔ %s" % [killer_name, victim_name], col)
