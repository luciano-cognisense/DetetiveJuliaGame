extends SceneTree
# Resolve todas as fases usando as regras reais da LevelScreen (busca em largura) e confere
# se cada uma abre em 3D sem erros, tem solução e permite a medalha de ouro. Nas fases com peça
# ou pista escondida, confere também que dá para pegá-la e vencer dentro do limite de movimentos, e que
# o caminho do ouro não passa por ela.
#   cd game && godot_headless --path . -s ../tools/tests/solve_levels.gd [--stage=N]


class Swipe:
	var direction
	func get_direction():
		return direction

const MOVES = ["left", "right", "up", "down"]
const MAX_TICKS = 4000

var _queue = []
var _failures = 0
var _screen
var _wait = 0
var _start


func _init():
	var only = 0
	for argument in OS.get_cmdline_args():
		if argument.begins_with("--stage="):
			only = int(argument.substr(8))
	for stage in range(1, 5):
		for level in range(1, 25):
			if only == 0 or only == stage:
				_queue.append([stage, level])


func _idle(_delta):
	_wait += 1
	if _wait < 2:
		return
	if _queue.empty():
		print("Falhas: ", _failures)
		OS.exit_code = 1 if _failures else 0
		quit()
		return
	get_root().get_node("Sound").muted = true
	# As peças contam como ainda não achadas, seja qual for o save desta máquina
	get_root().get_node("DataService").game_data["treasures"] = []
	get_root().get_node("DataService").game_data["clues"] = []
	var item = _queue.pop_front()
	var globals = get_root().get_node("GlobalService")
	var item_stage = item[0]
	var item_level = item[1]
	globals.current_stage_index = item[0]
	globals.current_level_index = item[1]
	_screen = load("res://scenes/screens/LevelScreen.tscn").instance()
	get_root().add_child(_screen)
	_screen.can_play_sound = false
	_start = _state()
	var gold = get_root().get_node("LevelService").NECESSARY_STEPS_FOR_GOLD[item[0] - 1][item[1] - 1]
	var best = _solve()
	var ok = best != null and best.size() <= gold
	if not ok:
		_failures += 1
	print("%s %d-%d minimo=%s ouro=%d %s" % ["ok   " if ok else "FALHA", item[0], item[1], best.size() if best != null else "-", gold, PoolStringArray(best if best != null else []).join(",")])
	for treasure in get_root().get_node("Wardrobe").ITEMS + get_root().get_node("Casebook").CLUES:
		if treasure.has("level") and treasure["stage"] == item_stage and treasure["level"] == item_level:
			var with_treasure = _solve(true)
			var limit = _screen.step_limit
			var fair = with_treasure != null and with_treasure.size() > gold and with_treasure.size() <= limit - 2
			if not fair:
				_failures += 1
			print("%s %d-%d %s minimo=%s limite=%d %s" % ["peça " if fair else "FALHA", item_stage, item_level, treasure["id"], with_treasure.size() if with_treasure != null else "-", limit, PoolStringArray(with_treasure if with_treasure != null else []).join(",")])
	_screen.free()


func _solve(with_treasure = false):
	_restore(_start)
	var start = _state()
	var seen = {str(start): true}
	var frontier = [[start, []]]
	while not frontier.empty():
		var node = frontier.pop_front()
		for move in MOVES:
			_restore(node[0])
			if not _play(move):
				continue
			var path = node[1] + [move[0].to_upper()]
			if _screen.level_is_finished:
				if with_treasure and not _screen.treasure_taken:
					continue
				return path
			var state = _state()
			if not seen.has(str(state)):
				seen[str(state)] = true
				frontier.append([state, path])
	return null


func _play(move):
	var swipe = Swipe.new()
	swipe.direction = move
	_screen._on_SwipeDetector_swiped(swipe)
	var player = _screen.player
	var tunnel = player.get_node("MovingBetweenHoles")
	for _tick in range(MAX_TICKS):
		if tunnel.is_playing():
			# Pula a animação do buraco
			tunnel.stop()
			player.set_position(player.exit_hole_position)
			player.left_hole = true
		elif not player.is_moving or _screen.level_is_finished:
			return true
		_screen._update_game()
	return false


func _state():
	var state = [_screen.player.position, _screen.treasure_taken]
	for object in _screen.movable_objects_in_level:
		state.append(object.position)
	return state


func _restore(state):
	_screen.player.position = state[0]
	_screen.player.is_moving = false
	_screen.player.left_hole = false
	_screen.treasure_taken = state[1]
	_screen.level_is_finished = false
	_screen.steps_made = 0
	_screen.steps_queue.clear()
	_screen.movable_objects_being_pushed.clear()
	for i in range(_screen.movable_objects_in_level.size()):
		_screen.movable_objects_in_level[i].position = state[i + 2]
