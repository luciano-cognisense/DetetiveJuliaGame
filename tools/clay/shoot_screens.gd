extends SceneTree
# Passeia pelas telas do jogo e fotografa cada uma. Usa um save de mentira, na memória.
#   godot --path . --resolution 1600x720 -s ../tools/clay/shoot_screens.gd [--stage=2] [--only=splash,level_1] [--no-ink]
# "--stage=2", "--stage=3" e "--stage=4" fotografam os outros mundos (as cenas deles: boot_opening@6.5, circus_yard@5.0...).
# As fotos saem em tools/clay/cards/screen_<nome>.png

const SCREENS = {"splash": "SplashScreen", "stages": "StageSelectionScreen", "stages_open": "StageSelectionScreen", "levels": "LevelSelectionScreen", "closet": "CollectionScreen", "casebook": "CasebookScreen",
	"opening@2.2": "", "opening@8.2": "", "scene_2@7.8": "", "scene_3@7.0": "", "scene_4@9.4": "", "ending@5.0": "", "guess": "GuessScreen",
	"level_1": "", "level_7": "", "level_13": "", "level_19": "", "win_2": "", "win_24": "", "lose_1": ""}

var _queue = SCREENS.keys()
var _frame = 0
var _stage = 1
var _screen
var _ink = true


func _init():
	for argument in OS.get_cmdline_args():
		if argument == "--no-ink":
			_ink = false
		if argument.begins_with("--stage="):
			_stage = int(argument.substr(8))
		if argument.begins_with("--only="):
			_queue = Array(argument.substr(7).split(","))


func _idle(_delta):
	_frame += 1
	if _frame < 3:
		return
	if _frame % 9 == 3:
		VisualServer.render_loop_enabled = false
		_open(_queue[0])
	elif _frame % 9 == 5:
		_act(_queue[0])
		# O desenho só importa nos últimos quadros
		VisualServer.render_loop_enabled = true
	elif _frame % 9 == 2:
		var image = root.get_texture().get_data()
		image.flip_y()
		image.save_png(ProjectSettings.globalize_path("res://") + "../tools/clay/cards/screen_%s.png" % _queue.pop_front())
		_screen.free()
		if _queue.empty():
			quit()


# As fases, as vitórias e os instantes das cenas valem para qualquer número: level_9, win_18, scene_2@7.5
func _screen_of(name):
	if "@" in name:
		return "StoryScreen"
	return "LevelScreen" if name.split("_")[0] in ["level", "win", "lose"] else SCREENS[name]


func _open(name):
	var globals = root.get_node("GlobalService")
	var data = root.get_node("DataService")
	root.get_node("Sound").muted = true
	root.get_node("ClayKit").last_level = null
	root.get_node("ClayKit").outlined = _ink
	globals.opened = true
	globals.current_stage_index = _stage
	globals.story = name.split("@")[0]
	data.save_game = NoFile.new()
	data._create_game_data()
	var medals = ["Gold", "Silver", "Gold", "Bronze", "None", "None"]
	for i in range(6):
		var level = data.game_data["levels_status"]["stage_%d" % _stage]["level_" + str(i + 1)]
		level["enabled"] = i < 5
		level["max_medal_obtained"] = medals[i]
	var casebook = root.get_node("Casebook")
	var clues = []
	for clue in casebook.clues_of(_stage):
		clues.append(clue["id"])
	data.game_data["scenes_seen"] = [casebook.SCENES[_stage][0]]
	# Para chegar aos Mundos 2, 3 e 4, os casos anteriores já foram resolvidos
	for before in range(1, 4 if name == "stages_open" else _stage):
		data.game_data["levels_status"]["stage_%d" % before]["level_24"]["max_medal_obtained"] = "Silver"
	if name == "casebook":
		data.game_data["clues"] = clues
		data.game_data["scenes_seen"] = casebook.SCENES[_stage]
	if name == "guess":
		data.game_data["clues"] = [clues[0], clues[2]]
	if name.begins_with("level_") or name.begins_with("win_") or name.begins_with("lose_"):
		globals.current_level_index = int(name.split("_")[1])
		root.get_node("ClayKit").last_level = [_stage, globals.current_level_index]
	_screen = load("res://scenes/screens/%s.tscn" % _screen_of(name)).instance()
	root.add_child(_screen)


func _act(name):
	if "@" in name:
		_screen.set_process(false)
		var time = 0.0
		while time < float(name.split("@")[1]):
			time += 0.1
			_screen.set_time(time)
			for child in _screen.scene.room.get_children():
				if child.has_method("freeze") and child.playing:
					child._process(0.05)
					child._process(0.05)
		_screen.scene.settle_balloon()
	elif name.begins_with("win_"):
		_screen.steps_made = 6 if name == "win_2" else 8
		if _screen.treasure:
			_screen.treasure_taken = true
			_screen.hud.collect()
		_screen._finish_level()
	elif name.begins_with("lose_"):
		_screen._lose_level()
		_screen._show_dialog(_screen.get_node("OutOfMoves"))


# Finge ser o arquivo do save, para as fotos nunca mexerem no de verdade
class NoFile:
	func open(_path, _mode):
		pass
	func store_line(_line):
		pass
	func close():
		pass
