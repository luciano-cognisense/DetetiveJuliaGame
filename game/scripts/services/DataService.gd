extends Node

const FILE_PATH = "user://savegame.save"
const LEVELS_PER_STAGE = 24
const STAGES = 4
const REQUIRED_GOLD_MEDALS_PER_STAGE = [0, 12, 24, 48]

var save_game = File.new()
var game_data


# Called when the node enters the scene tree for the first time.
func _ready():
	if not save_game.file_exists(FILE_PATH):
		_create_game_data()
	else:
		_load_game_data()


func _create_game_data():
	game_data = {
		"fx_enabled" : true,
		"levels_status" : {
			"stage_1" : {},
			"stage_2" : {},
			"stage_3" : {},
			"stage_4" : {}
		}
	}
	for i in range(1, STAGES + 1):
		var stage_status = {}
		for j in range(1, LEVELS_PER_STAGE + 1):
			var level_status = {
				"enabled" : false,
				"record" : 0,
				"max_medal_obtained" : "None"
			}
			if j == 1:
				level_status["enabled"] = true
			stage_status["level_" + String(j)] = level_status
		game_data["levels_status"]["stage_" + String(i)] = stage_status

	_save_game_data()


func _load_game_data():
	save_game.open(FILE_PATH, File.READ)
	game_data = parse_json(save_game.get_line())
	save_game.close()
	# Arquivo vazio ou cortado (o celular desligou durante a gravação): recomeça em vez de travar
	if typeof(game_data) != TYPE_DICTIONARY:
		_create_game_data()


func _save_game_data():
	save_game.open(FILE_PATH, File.WRITE)
	save_game.store_line(to_json(game_data))
	save_game.close()


func _get_fx_enabled_status():
	return game_data["fx_enabled"]


func _set_fx_enabled_status(var new_value):
	game_data["fx_enabled"] = new_value

	_save_game_data()


func _get_stage_enabled(var index):
	if not LevelService.is_ready(index):
		return false
	# Resolver o caso anterior também abre o próximo mundo, seja qual for a cor das medalhas
	if index > 1 and _get_stage_level_medal(index - 1, LEVELS_PER_STAGE) != "None":
		return true
	var gold_medals_obtained = 0

	for i in range(1, STAGES + 1):
		for j in range(1, LEVELS_PER_STAGE + 1):
			var level_status = {
				"enabled" : false,
				"record" : 0,
				"max_medal_obtained" : "None"
			}
			if game_data["levels_status"]["stage_" + String(i)]["level_" + String(j)]["max_medal_obtained"] == "Gold":
				gold_medals_obtained += 1

	return gold_medals_obtained >= REQUIRED_GOLD_MEDALS_PER_STAGE[index - 1]


func _get_level_enabled(var index):
	return LevelService.is_ready(GlobalService.current_stage_index, index) and game_data["levels_status"]["stage_" + String(GlobalService.current_stage_index)]["level_" + String(index)]["enabled"] == true


func _get_level_medal(var index):
	return game_data["levels_status"]["stage_" + String(GlobalService.current_stage_index)]["level_" + String(index)]["max_medal_obtained"]


func _get_stage_level_medal(var stage_index, var level_index):
	return game_data["levels_status"]["stage_" + String(stage_index)]["level_" + String(level_index)]["max_medal_obtained"]


func _set_level_completed(var steps_made, var medal_obtained):
	match game_data["levels_status"]["stage_" + String(GlobalService.current_stage_index)]["level_" + String(GlobalService.current_level_index)]["max_medal_obtained"]:
		"None":
			game_data["levels_status"]["stage_" + String(GlobalService.current_stage_index)]["level_" + String(GlobalService.current_level_index)]["max_medal_obtained"] = medal_obtained
		"Bronze":
			if medal_obtained != "Bronze":
				game_data["levels_status"]["stage_" + String(GlobalService.current_stage_index)]["level_" + String(GlobalService.current_level_index)]["max_medal_obtained"] = medal_obtained
		"Silver":
			if medal_obtained == "Gold":
				game_data["levels_status"]["stage_" + String(GlobalService.current_stage_index)]["level_" + String(GlobalService.current_level_index)]["max_medal_obtained"] = medal_obtained

	var level_record = game_data["levels_status"]["stage_" + String(GlobalService.current_stage_index)]["level_" + String(GlobalService.current_level_index)]["record"]
	if level_record == 0 or level_record > steps_made:
		game_data["levels_status"]["stage_" + String(GlobalService.current_stage_index)]["level_" + String(GlobalService.current_level_index)]["record"] = steps_made

	if GlobalService.current_level_index < 24:
		game_data["levels_status"]["stage_" + String(GlobalService.current_stage_index)]["level_" + String(GlobalService.current_level_index + 1)]["enabled"] = true

	_save_game_data()
