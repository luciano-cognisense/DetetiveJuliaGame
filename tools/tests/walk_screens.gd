extends SceneTree
# Joga um mundo inteiro como um jogador novo: abre o jogo, vê a abertura, vence as 24 fases pelo caminho mais curto que
# passa pelo que elas escondem, vê as cenas no meio, dá o palpite, chega ao final e passa pelo caderno e pelo armário. Começa sempre com um save vazio, na memória.
# Nos Mundos 2, 3 e 4, começa com os casos anteriores resolvidos e as medalhas todas de prata.
#   cd game && godot_headless --path . -s ../tools/tests/walk_screens.gd [--stage=2]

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

# O que cada mundo tem: peça escondida, suspeitos e a pergunta do palpite guardada no save
const WORLDS = {
	1: {"item": "hand_lantern", "suspects": ["cat", "owl"], "guess": "guess"},
	2: {"item": "hat_straw", "suspects": ["seagull", "crab"], "guess": "guess_2"},
	3: {"item": "hat_top", "suspects": ["rabbit", "acrobat"], "guess": "guess_3"},
	4: {"item": "hat_guard", "suspects": ["robot", "guard"], "guess": "guess_4"}}

var _wait = 0
var _failures = 0
var _step = 0
var _level = 1
var _stage = 1
var _solver


func _init():
	for argument in OS.get_cmdline_args():
		if argument.begins_with("--stage="):
			_stage = int(argument.substr(8))


func _scene_before(level):
	return root.get_node("Casebook").scene_before(_stage, level)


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
			for before in range(1, _stage):
				var levels = root.get_node("DataService").game_data["levels_status"]["stage_%d" % before]
				for level in levels.values():
					level["enabled"] = true
					level["max_medal_obtained"] = "Silver"
			change_scene("res://scenes/screens/SplashScreen.tscn")
			_next()
		1:
			current_scene._on_Play_pressed()
			_next()
		2:
			_check("Jogar leva aos mundos", _shown() == "StageSelectionScreen")
			if _stage < 4:
				current_scene._on_StageButton_pressed(_stage + 1)
			_next()
		3:
			_check("mundo %d trancado" % (_stage + 1) if _stage < 4 else "o último mundo está na tela", _shown() == "StageSelectionScreen")
			current_scene._on_StageButton_pressed(_stage)
			_next()
		4:
			_check("a primeira vez passa a abertura", _shown() == "StoryScreen" and root.get_node("GlobalService").story == root.get_node("Casebook").SCENES[_stage][0])
			_next()
		5:
			if _still_playing():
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
			_check("fase %d vencida" % _level, current_scene.level_is_finished and not current_scene.level_is_lost and current_scene.get_node("LevelComplete").visible)
			_check("botão de próxima aparece", current_scene.get_node("LevelComplete/Next").visible)
			if _level == 24:
				# Sair pelo menu também leva ao final, na primeira vez
				current_scene._on_Menu_pressed()
				_next()
				return
			_level += 1
			current_scene._on_Next_pressed()
			_step = 13 if _scene_before(_level) != "" else 7
			_wait = 0
		9:
			_check("depois da última fase vem o final", _shown() == "StoryScreen" and root.get_node("GlobalService").story == root.get_node("Casebook").SCENES[_stage][-1])
			_next()
		10:
			if _still_playing():
				return
			_check("o final termina no caderno", _shown() == "CasebookScreen")
			var casebook = root.get_node("Casebook")
			var ids = []
			for clue in casebook.clues_of(_stage):
				ids.append(clue["id"])
			_check("as três pistas no caderno", ids.size() == 3 and casebook.clues() == ids and current_scene.get_node("Viewer").visible)
			_check("todas as cenas vistas e o caso resolvido", casebook.is_solved(_stage) and casebook.SCENES[_stage] == root.get_node("DataService").game_data["scenes_seen"])
			current_scene.get_node("Viewer").close()
			_check("a foto da pista fecha", not current_scene.get_node("Viewer").visible)
			_check("o caderno abre no caso certo", current_scene._case == _stage)
			var next = _stage + 1
			if _stage < 4:
				_check("o caso resolvido abre o próximo mundo, se já existe", root.get_node("DataService")._get_stage_enabled(next) == root.get_node("LevelService").is_ready(next))
			var page = 2 if _stage == 1 else _stage - 1
			current_scene._on_Page_pressed(page)
			_check("a seta vira a página", current_scene._case == page)
			change_scene("res://scenes/screens/CollectionScreen.tscn")
			_next()
		11:
			var wardrobe = root.get_node("Wardrobe")
			var hidden = WORLDS[_stage]["item"]
			_check("%s no armário" % hidden, wardrobe.found() == [hidden])
			for item in wardrobe.ITEMS:
				if wardrobe.is_unlocked(item) and not wardrobe.is_worn(item):
					current_scene._on_Item_pressed(item)
			_check("%s em uso" % hidden, hidden in wardrobe.outfit())
			current_scene._on_Back_pressed()
			_next()
		12:
			_check("voltar leva ao início", _shown() == "SplashScreen")
			print("Falhas: ", _failures)
			OS.exit_code = 1 if _failures else 0
			quit()
		13:
			# Entre os lugares da história, uma cena. Antes da última, o palpite
			if _level == 19:
				_check("antes do flagrante vem o palpite", _shown() == "GuessScreen")
				var button = current_scene.get_node("Suspects").get_child(0)
				var suspects = WORLDS[_stage]["suspects"]
				current_scene._on_Suspect_pressed(suspects[0], button)
				current_scene._on_Suspect_pressed(suspects[1], button)
				_check("o palpite fica guardado, e só o primeiro vale", root.get_node("DataService").game_data[WORLDS[_stage]["guess"]] == suspects[0])
				current_scene._reveal()
			_next()
		14:
			_check("cena antes da fase %d" % _level, _shown() == "StoryScreen" and root.get_node("GlobalService").story == _scene_before(_level))
			_next()
		15:
			if _still_playing():
				return
			_step = 7
			_wait = 0


# A cena corre sozinha até o fim
func _still_playing():
	if _shown() == "StoryScreen" and _wait < 5000:
		current_scene._process(0.05)
		return true
	return false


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
