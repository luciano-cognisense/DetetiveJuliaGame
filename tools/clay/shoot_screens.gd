extends SceneTree
# Passeia pelas telas do jogo e fotografa cada uma. Usa um save de mentira, na memória.
#   godot --path . --resolution 1600x720 -s ../tools/clay/shoot_screens.gd [--only=splash,level_1] [--no-ink]
# As fotos saem em tools/clay/cards/screen_<nome>.png

const SCREENS = {"splash": "SplashScreen", "stages": "StageSelectionScreen", "levels": "LevelSelectionScreen", "closet": "CollectionScreen", "casebook": "CasebookScreen",
	"story_1": "StoryScreen", "story_2": "StoryScreen", "story_3": "StoryScreen", "story_4": "StoryScreen", "story_5": "StoryScreen", "story_6": "StoryScreen",
	"level_1": "LevelScreen", "level_2": "LevelScreen", "level_3": "LevelScreen", "level_4": "LevelScreen", "level_5": "LevelScreen", "level_6": "LevelScreen", "win_2": "LevelScreen", "win_6": "LevelScreen", "lose_1": "LevelScreen"}
const STORY_TIMES = {"story_1": 2.2, "story_2": 4.9, "story_3": 6.0, "story_4": 7.2, "story_5": 8.2, "story_6": 9.9}

var _queue = SCREENS.keys()
var _frame = 0
var _screen
var _ink = true


func _init():
	for argument in OS.get_cmdline_args():
		if argument == "--no-ink":
			_ink = false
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


func _open(name):
	var globals = root.get_node("GlobalService")
	var data = root.get_node("DataService")
	root.get_node("Sound").muted = true
	root.get_node("ClayKit").last_level = null
	root.get_node("ClayKit").outlined = _ink
	globals.opened = true
	globals.current_stage_index = 1
	globals.story = "opening"
	data.save_game = NoFile.new()
	data._create_game_data()
	var medals = ["Gold", "Silver", "Gold", "Bronze", "None", "None"]
	for i in range(6):
		var level = data.game_data["levels_status"]["stage_1"]["level_" + str(i + 1)]
		level["enabled"] = i < 5
		level["max_medal_obtained"] = medals[i]
	data.game_data["scenes_seen"] = ["opening"]
	if name == "casebook":
		data.game_data["clues"] = ["clue_1"]
	if name.begins_with("level_") or name.begins_with("win_") or name.begins_with("lose_"):
		globals.current_level_index = int(name.split("_")[1])
		root.get_node("ClayKit").last_level = [1, globals.current_level_index]
	_screen = load("res://scenes/screens/%s.tscn" % SCREENS[name]).instance()
	root.add_child(_screen)


func _act(name):
	if STORY_TIMES.has(name):
		_screen.set_process(false)
		var time = 0.0
		while time < STORY_TIMES[name]:
			time += 0.1
			_screen.set_time(time)
			_screen._julia._process(0.05)
			_screen._julia._process(0.05)
		if _screen._balloon:
			_screen._balloon.scale = Vector3.ONE * (0.60 if name == "story_1" else 0.42)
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
