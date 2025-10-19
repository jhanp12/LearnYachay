# PlayerManager.gd - Singleton para manejar datos del jugador
extends Node

var current_player: String = ""
var player_data: Dictionary = {}

func _ready():
	load_current_player()
	load_player_progress()

func load_current_player():
	if FileAccess.file_exists("user://current_player.save"):
		var file = FileAccess.open("user://current_player.save", FileAccess.READ)
		if file:
			var json_string = file.get_as_text()
			file.close()
			
			var json = JSON.new()
			var parse_result = json.parse(json_string)
			if parse_result == OK:
				var data = json.data
				if data.has("current_player"):
					current_player = data["current_player"]

func load_player_progress():
	if current_player.is_empty():
		return
		
	var file_path = "user://progress_" + current_player + ".save"
	if FileAccess.file_exists(file_path):
		var file = FileAccess.open(file_path, FileAccess.READ)
		if file:
			var json_string = file.get_as_text()
			file.close()
			
			var json = JSON.new()
			var parse_result = json.parse(json_string)
			if parse_result == OK:
				player_data = json.data
	else:
		# Crear progreso inicial
		player_data = {
			"name": current_player,
			"level": 1,
			"score": 0,
			"games_completed": [],
			"achievements": [],
			"play_time": 0.0,
			"created_date": Time.get_datetime_string_from_system()
		}
		save_player_progress()

func save_player_progress():
	if current_player.is_empty():
		return
		
	var file_path = "user://progress_" + current_player + ".save"
	var file = FileAccess.open(file_path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(player_data))
		file.close()

func get_player_name() -> String:
	return current_player

func get_player_level() -> int:
	return player_data.get("level", 1)

func get_player_score() -> int:
	return player_data.get("score", 0)

func add_score(points: int):
	player_data["score"] = get_player_score() + points
	save_player_progress()

func complete_game(game_name: String):
	var completed_games = player_data.get("games_completed", [])
	# Asegurar que sea Array[String]
	var games_array: Array[String] = []
	for game in completed_games:
		if game is String:
			games_array.append(game)
	
	if game_name not in games_array:
		games_array.append(game_name)
		player_data["games_completed"] = games_array
		save_player_progress()

func unlock_achievement(achievement: String):
	var achievements = player_data.get("achievements", [])
	# Asegurar que sea Array[String]
	var achievements_array: Array[String] = []
	for ach in achievements:
		if ach is String:
			achievements_array.append(ach)
	
	if achievement not in achievements_array:
		achievements_array.append(achievement)
		player_data["achievements"] = achievements_array
		save_player_progress()

func level_up():
	player_data["level"] = get_player_level() + 1
	save_player_progress()

func add_play_time(seconds: float):
	player_data["play_time"] = player_data.get("play_time", 0.0) + seconds
	save_player_progress()

func get_player_stats() -> Dictionary:
	return {
		"name": get_player_name(),
		"level": get_player_level(),
		"score": get_player_score(),
		"games_completed": player_data.get("games_completed", []).size(),
		"achievements": player_data.get("achievements", []).size(),
		"play_time": player_data.get("play_time", 0.0)
	}
