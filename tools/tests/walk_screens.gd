extends SceneTree
# Joga o começo como um jogador novo: abre o jogo, vê a abertura, vence as fases 1 a 6 pelo caminho do ouro,
# pega a pista e a lanterna e passa pelo armário e pelo caderno. Começa sempre com um save vazio, na memória.
#   cd game && godot_headless --path . -s ../tools/tests/walk_screens.gd

class NoFile:
	func open(_path, _mode):
		pass
	func store_line(_line):
		pass
	func close():
		pass

class Swipe:
	var direction
	func get_direction():
		return direction

var _wait = 0
var _failures = 0
var _step = 0
var _level = 1
var _solver


func _check(what, ok):
	print("ok    " if ok else "FALHA ", what)
	if not ok:
		_failures += 1


func _shown():
	return current_scene.filename.get_file().get_basename() if current_scene else ""


func _idle(delta):
	_wait += 1
	if _wait < 6:
		return
	match _step:
		0:
			root.get_node("Sound").muted = true
			root.get_node("DataService").save_game = NoFile.new()
			root.get_node("DataService")._create_game_data()
			change_scene("res://scenes/screens/SplashScreen.tscn")
			_next()
		1:
			current_scene._on_Play_pressed()
			_next()
		2:
			_check("Jogar leva aos mundos", _shown() == "StageSelectionScreen")
			current_scene._on_StageButton_pressed(2)
			_next()
		3:
			_check("mundo 2 trancado", _shown() == "StageSelectionScreen")
			current_scene._on_StageButton_pressed(1)
			_next()
		4:
			_check("a primeira vez passa a abertura", _shown() == "StoryScreen")
			_next()
		5:
			# A cena corre sozinha até o fim
			if _shown() == "StoryScreen" and _wait < 5000:
				current_scene._process(0.05)
				return
			_check("a abertura termina e abre as fases", _shown() == "LevelSelectionScreen")
			_next()
		6:
			current_scene._on_LevelButton_pressed(7)
			_check("fase 7 trancada", not current_scene.is_queued_for_deletion() and root.get_node("GlobalService").current_level_index == 1)
			current_scene._on_LevelButton_pressed(1)
			_next()
		7:
			_check("fase %d aberta" % _level, _shown() == "LevelScreen" and root.get_node("GlobalService").current_level_index == _level)
			var path = _find_path()
			_check("fase %d: caminho com o que ela esconde" % _level, path != null)
			_play_path(path)
			_next()
		8:
			_check("fase %d vencida" % _level, current_scene.level_is_finished and current_scene.get_node("LevelComplete").visible)
			var last = _level == 6
			_check("botão de próxima " + ("some na última" if last else "aparece"), current_scene.get_node("LevelComplete/Next").visible != last)
			if last:
				change_scene("res://scenes/screens/CasebookScreen.tscn")
				_next()
			else:
				_level += 1
				current_scene._on_Next_pressed()
				_step = 7
				_wait = 0
		9:
			_check("pista 1 no caderno, aberta sozinha", root.get_node("Casebook").clues() == ["clue_1"] and current_scene.get_node("Viewer").visible)
			current_scene._close_clue()
			change_scene("res://scenes/screens/CollectionScreen.tscn")
			_next()
		10:
			var wardrobe = root.get_node("Wardrobe")
			_check("lanterna no armário", wardrobe.found() == ["hand_lantern"])
			for item in wardrobe.ITEMS:
				if wardrobe.is_unlocked(item) and not wardrobe.is_worn(item):
					current_scene._on_Item_pressed(item)
			_check("lanterna na mão", "hand_lantern" in wardrobe.outfit())
			current_scene._on_Back_pressed()
			_next()
		11:
			_check("voltar leva ao início", _shown() == "SplashScreen")
			print("Falhas: ", _failures)
			OS.exit_code = 1 if _failures else 0
			quit()


func _next():
	_step += 1
	_wait = 0


# Usa a busca de solve_levels.gd na fase aberta
func _find_path():
	_solver = load(ProjectSettings.globalize_path("res://") + "../tools/tests/solve_levels.gd").new()
	_solver._screen = current_scene
	current_scene.can_play_sound = false
	_solver._start = _solver._state()
	var path = _solver._solve(current_scene.treasure != null)
	_solver._restore(_solver._start)
	current_scene.get_node("LevelComplete").visible = false
	return path


func _play_path(path):
	for letter in path:
		_solver._play({"L": "left", "R": "right", "U": "up", "D": "down"}[letter])
