extends Node


const Level3D = preload("res://scripts/clay/Level3D.gd")
const LevelSound = preload("res://scripts/clay/LevelSound.gd")
const LevelHud = preload("res://scripts/LevelHud.gd")
const ClueViewer = preload("res://scripts/ClueViewer.gd")
# Depois da vitória, quanto espera para mostrar a foto da pista
const CLUE_DELAY = 0.9

enum PausingStatus {UNPAUSED, PAUSED, PAUSING, UNPAUSING}
enum Direction {LEFT, RIGHT, UP, DOWN}


var level
var level_3d
var level_sound
var hud
var player
var gameplay_tilemap
var tile_size
var last_movable_object_being_pushed_in_line


var can_play_sound = DataService._get_fx_enabled_status()
var level_is_finished = false
var level_is_lost = false
var pausing_status = PausingStatus.UNPAUSED
var steps_made = 0
var step_limit = LevelService.step_limit(GlobalService.current_stage_index, GlobalService.current_level_index)
# O que está escondido nesta fase e o jogador ainda não tem: uma pista (Casebook.CLUES) ou uma peça
# do armário (Wardrobe.ITEMS). Nunca as duas na mesma fase
var clue = Casebook.clue_in(GlobalService.current_stage_index, GlobalService.current_level_index)
var treasure = clue if clue else Wardrobe.hidden_in(GlobalService.current_stage_index, GlobalService.current_level_index)
var treasure_taken = false
var steps_queue = []
var steps_queue_icons = []
var movable_objects_in_level = []
var movable_objects_being_pushed = []
var holes_in_level = []
var winds_in_level = []
# Fila de comandos: tamanho de cada seta, distância entre elas e até o alto da tela
const QUEUE_ICON = 40.0
const QUEUE_STEP = 44.0
const QUEUE_MARGIN = 13.0

var gold_medals_before = Wardrobe.gold_medals()
var checked_new_items = false
# A foto da pista, enquanto está aberta
var viewer


# Called when the node enters the scene tree for the first time.
func _ready():
	$PauseLayer/StageName.texture = load("res://textures/gui/labels/LabelStage" + String(GlobalService.current_stage_index) + ".png")
	tile_size = LevelService.TILE_SIZES[GlobalService.current_stage_index - 1][GlobalService.current_level_index - 1]
	level = load("res://scenes/levels/stage_" + String(GlobalService.current_stage_index) + "/Level" + String(GlobalService.current_level_index) + ".tscn").instance()
	player = level.get_node("Player")
	gameplay_tilemap = level.get_node("TileMapGameplay")
	$LevelContainer.add_child(level)
	if level.has_node("MovableObjects"):
		for object in level.get_node("MovableObjects").get_children():
			movable_objects_in_level.append(object)
	if level.has_node("Holes"):
		for hole in level.get_node("Holes").get_children():
			holes_in_level.append(hole)
	if level.has_node("Winds"):
		for wind in level.get_node("Winds").get_children():
			winds_in_level.append(wind)
	if tile_size == 56:
		level.set_position(Vector2(-48, -40))
		player.speed = 4
	elif tile_size == 38:
		level.set_position(Vector2(-37, -26))
		player.speed = 4.75
	# Define valores do enum de direções
	Direction.LEFT = Vector2(player.speed * -1, 0)
	Direction.RIGHT = Vector2(player.speed, 0)
	Direction.UP = Vector2(0, player.speed * -1)
	Direction.DOWN = Vector2(0, player.speed)
	# A fase 2D continua ditando as regras, mas quem aparece é a versão 3D em massinha
	level.visible = false
	level_3d = Level3D.new()
	add_child(level_3d)
	level_3d.build(level, GlobalService.current_stage_index, tile_size, treasure)
	level_sound = LevelSound.new()
	add_child(level_sound)
	level_sound.build(self, GlobalService.current_stage_index)
	if level_3d.is_assembling():
		Sound.play("assemble")
	ScreenFrame.corner($Pause, ScreenFrame.RIGHT)
	hud = LevelHud.new()
	add_child_below_node($DirectionIconsLayer, hud)
	hud.build(step_limit, _picture())


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	_update_game()
	hud.show_steps(steps_made)
	level_3d.shake = $LevelContainer.position
	level_3d.set_playing(pausing_status == PausingStatus.UNPAUSED)
	level_3d.sync_scene(delta if pausing_status == PausingStatus.UNPAUSED else 0.0)
	level_sound.observe(delta, pausing_status == PausingStatus.UNPAUSED)
	if level_is_lost:
		level_3d.mourn()
		$Pause.visible = false
	elif level_is_finished:
		level_3d.cheer()
		$Pause.visible = false
		if not checked_new_items:
			checked_new_items = true
			_show_new_item()


# Imagem do que a fase esconde, sem o final "Locked" ou "Off"
func _picture():
	if clue:
		return "res://textures/gui/casebook/" + clue["model"]
	if treasure:
		return "res://textures/gui/collection/" + treasure["id"]
	return ""


# Avisa quando a vitória levou algo novo para o armário ou para o caderno
func _show_new_item():
	var items = []
	var for_casebook = clue and treasure_taken
	if treasure_taken and not clue:
		items.append(treasure)
	var earned = Wardrobe.unlocked_between(gold_medals_before, Wardrobe.gold_medals())
	if not earned.empty():
		items.append(earned[-1])
	var pictures = []
	if for_casebook:
		pictures.append(_picture() + "Off.png")
	for item in items:
		pictures.append("res://textures/gui/collection/" + item["id"] + "Off.png")
	if pictures.empty():
		return
	if for_casebook:
		get_tree().create_timer(CLUE_DELAY).connect("timeout", self, "_show_clue")
	else:
		get_tree().create_timer(2.0).connect("timeout", level_sound, "new_item")
	var label = "res://textures/gui/" + ("casebook/NewClue" if for_casebook else "collection/NewItem") + ".png"
	# Tocar na imagem ou no aviso leva ao armário ou ao caderno
	var parts = [[pictures[0], Vector2(196, 186), for_casebook], [label, Vector2(286, 212), for_casebook]]
	if pictures.size() > 1:
		parts.append([pictures[1], Vector2(532, 172), false])
	for part in parts:
		var button = TouchScreenButton.new()
		button.normal = load(part[0])
		button.scale = Vector2(0.5, 0.5)
		button.position = part[1]
		button.connect("pressed", self, "_on_NewClue_pressed" if part[2] else "_on_NewItem_pressed")
		$LevelComplete.add_child(button)
		if part[0] != label:
			# Pulinhos, para convidar ao toque
			var hop = create_tween().set_loops()
			hop.tween_property(button, "position:y", part[1].y - 9.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			hop.tween_property(button, "position:y", part[1].y, 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			hop.tween_interval(0.9)


# A foto da pista cai por cima do aviso de vitória, e a lupa mostra o detalhe
func _show_clue():
	viewer = ClueViewer.new()
	add_child(viewer)
	viewer.connect("closed", viewer, "queue_free")
	viewer.open(clue["id"])


func _on_NewItem_pressed():
	GlobalService.collection_exit = "res://scenes/screens/LevelSelectionScreen.tscn"
	get_tree().change_scene("res://scenes/screens/CollectionScreen.tscn")


func _on_NewClue_pressed():
	GlobalService.casebook_exit = "res://scenes/screens/LevelSelectionScreen.tscn"
	get_tree().change_scene("res://scenes/screens/CasebookScreen.tscn")


# Última fase pronta: em vez da próxima, o aviso de que o mistério continua
func _show_end_of_story():
	$LevelComplete/Next.visible = false
	$LevelComplete/Menu.position.x = 280
	$LevelComplete/Repeat.position.x = 440
	var plate = Sprite.new()
	plate.texture = load("res://textures/gui/labels/ToBeContinued.png")
	plate.scale = Vector2(0.5, 0.5)
	plate.position = Vector2(400, 443)
	$LevelComplete.add_child(plate)


func _next_is_ready():
	return GlobalService.current_level_index < 24 and LevelService.is_ready(GlobalService.current_stage_index, GlobalService.current_level_index + 1)


func _finish_level():
	level_is_finished = true
	_clear_queue()
	player._pause_animations()
	if level.has_node("Decoration"):
		for decoration in level.get_node("Decoration").get_children():
			decoration.stop()
	$DirectionIconsLayer.visible = false
	DataService._set_level_completed(steps_made, _get_medal())
	# Só agora, com a fase vencida, a peça vai para o armário e a pista para o caderno
	if treasure_taken:
		if clue:
			Casebook.keep(clue)
		else:
			Wardrobe.keep(treasure)
	if not _next_is_ready() and not _ends_case():
		_show_end_of_story()
	_show_dialog($LevelComplete)
	$LevelComplete/Medal.texture = load("res://textures/gui/others/atlases/MedalLevelComplete" + _get_medal() + ".tres")
	if steps_made < 10:
		get_node("LevelComplete/LabelSteps#1").texture = load("res://textures/gui/labels/atlases/LabelNumberSteps" + String(steps_made) + ".tres")
	else:
		get_node("LevelComplete/LabelSteps#1").texture = load("res://textures/gui/labels/atlases/LabelNumberSteps" + String(steps_made / 10) + ".tres")
		get_node("LevelComplete/LabelSteps#2").texture = load("res://textures/gui/labels/atlases/LabelNumberSteps" + String(steps_made % 10) + ".tres")
	level_sound.finish(_get_medal())


# O último movimento permitido terminou sem chegar à saída
func _lose_level():
	level_is_finished = true
	level_is_lost = true
	level_sound.lose()
	get_tree().create_timer(0.9).connect("timeout", self, "_show_dialog", [$OutOfMoves])


func _show_dialog(dialog):
	$AlphaLayer.color.a = 0.5
	dialog.visible = true


func _clear_queue():
	steps_queue.clear()
	for icon in steps_queue_icons:
		icon.queue_free()
	steps_queue_icons.clear()


func _look_for_treasure():
	if treasure == null or treasure_taken:
		return
	if (player.position / tile_size).distance_to(treasure["cell"]) < 0.5:
		treasure_taken = true
		hud.collect()
		level_3d.take_treasure()
		Sound.play("treasure")


func _update_game():
	if level_is_finished or pausing_status != PausingStatus.UNPAUSED:
		return
	# Jogador acabou de sair de um buraco. Verifica se ele não colidiu com nenhuma parede antes de voltar a se movimentar
	if player.left_hole:
		player.left_hole = false
		player.is_moving = true
		# Colidiu com parede
		if _get_next_tile() == "Wall":
			# Chegou ao fim do nível
			if _get_current_tile() == "End":
				_finish_level()
			_proceed()
		# Colidiu com objeto móvel
		elif _has_movable_object_next_to_player():
			if _is_movable_object_movable_now():
				_add_movable_objects_to_movable_objects_being_pushed_list()
			else:
				_proceed()
	if player.is_moving:
		# Se está empurrando objetos móveis, move estes primeiro
		if _is_pushing_movable_object():
			for movable_object in movable_objects_being_pushed:
				movable_object.set_position(movable_object.get_position() + player.direction)
		player.set_position(player.get_position() + player.direction)
		_look_for_treasure()
		# Quando chega no limite de um tile, verifica as colisões
		# Se está empurrando um ou mais objetos móveis, verifica estes primeiro
		if _is_pushing_movable_object():
			if int(player.get_position().x) % tile_size == 0 and int(player.get_position().y) % tile_size == 0:
				# Colidiu com início ou fim do nível
				if _get_next_tile_to_movable_object(last_movable_object_being_pushed_in_line) == "Start" or _get_next_tile_to_movable_object(last_movable_object_being_pushed_in_line) == "End":
					movable_objects_being_pushed.clear()
					_proceed()
				# Objeto móvel colidiu com parede
				if _get_next_tile_to_movable_object(last_movable_object_being_pushed_in_line) == "Wall":
					# Jogador parou em cima de um buraco
					if _get_current_tile() == "Hole":
						movable_objects_being_pushed.clear()
						for hole in holes_in_level:
							if player.get_position().x == hole.get_position().x and player.get_position().y == hole.get_position().y:
								var pair_hole = level.get_node("Holes").get_node(hole.pair_hole_name)
								player._enter_in_a_hole(pair_hole)
					else:
						movable_objects_being_pushed.clear()
						_proceed()
				# Objeto móvel colidiu com outro objeto móvel
				elif _has_movable_object_next_to_movable_object(last_movable_object_being_pushed_in_line):
					if _is_movable_object_movable_now():
						# Remove objetos já na lista de objetos móveis sendo empurrados para criar outra do zero
						movable_objects_being_pushed.clear()
						_add_movable_objects_to_movable_objects_being_pushed_list()
					else:
						movable_objects_being_pushed.clear()
						_proceed()
				# Jogador colidiu com chão seco
				elif _get_current_tile() == "DryFloor":
					movable_objects_being_pushed.clear()
					_proceed()
				# Objeto móvel colidiu com chão seco
				else:
					# Neste caso, é necessário verificar todos os objetos móveis sendo empurrados, e não apenas o último
					for movable_object in movable_objects_being_pushed:
						if _get_current_tile_of_movable_object(movable_object) == "DryFloor":
							movable_objects_being_pushed.clear()
							_proceed()
		else:
			if int(player.get_position().x) % tile_size == 0 and int(player.get_position().y) % tile_size == 0:
				# Colidiu com vento
				for wind in winds_in_level:
					if player.get_position().x == wind.get_position().x and player.get_position().y == wind.get_position().y:
						player.direction = wind.direction
				# Colidiu com buraco
				if _get_current_tile() == "Hole":
					for hole in holes_in_level:
						if player.get_position().x == hole.get_position().x and player.get_position().y == hole.get_position().y:
							var pair_hole = level.get_node("Holes").get_node(hole.pair_hole_name)
							player._enter_in_a_hole(pair_hole)
				# Colidiu com parede
				elif _get_next_tile() == "Wall":
					# Chegou ao fim do nível
					if _get_current_tile() == "End":
						_finish_level()
					_proceed()
				# Colidiu com chão seco
				elif _get_current_tile() == "DryFloor":
					_proceed()
				# Colidiu com objeto móvel
				elif _has_movable_object_next_to_player():
					if _is_movable_object_movable_now():
						_add_movable_objects_to_movable_objects_being_pushed_list()
					else:
						_proceed()


func _notification(what):
	if what == MainLoop.NOTIFICATION_WM_GO_BACK_REQUEST:
		_on_Back_pressed()
	if what == MainLoop.NOTIFICATION_WM_QUIT_REQUEST: #TODO REMOVER QUANDO COMPILAR PRO ANDROID
		_on_Back_pressed()


func _on_Back_pressed():
	if is_instance_valid(viewer) and viewer.visible:
		viewer.close()
		return
	if level_is_finished:
		_on_Menu_pressed()
		return
	if pausing_status == PausingStatus.UNPAUSED :
		pausing_status = PausingStatus.PAUSING
		# Interrompe animações
		player._pause_animations()
		if level.has_node("Decoration"):
			for decoration in level.get_node("Decoration").get_children():
				decoration.stop()
		$ToPauseLayerTransition.play("PauseLayerShow")
		$Pause.normal = load("res://textures/gui/buttons/ButtonResume.png")
		Sound.play("back")
	if pausing_status == PausingStatus.PAUSED :
		pausing_status = PausingStatus.UNPAUSING
		$ToLevelLayerTransition.play("PauseLayerHide")
		$Pause.normal = load("res://textures/gui/buttons/ButtonPause.png")
		Sound.play("tap")


# Abre o menu da fase ou, com ele aberto, volta ao jogo. O mesmo que o botão voltar do celular
func _on_Pause_pressed():
	# Os sons de abrir e fechar já saem em _on_Back_pressed
	Sound.answer("")
	if pausing_status in [PausingStatus.UNPAUSED, PausingStatus.PAUSED]:
		_on_Back_pressed()


func _on_SwipeDetector_swiped(gesture):
	if level_is_finished or pausing_status != PausingStatus.UNPAUSED:
		return

	match gesture.get_direction():
		"left":
			_add_to_queue(Direction.LEFT, "Left")
		"right":
			_add_to_queue(Direction.RIGHT, "Right")
		"up":
			_add_to_queue(Direction.UP, "Up")
		"down":
			_add_to_queue(Direction.DOWN, "Down")

	var queued = player.is_moving
	if(not player.is_moving):
		_proceed()
	if gesture.get_direction() in ["left", "right", "up", "down"]:
		level_sound.swiped(queued, pausing_status == PausingStatus.UNPAUSED)


func _add_to_queue(direction, icon_name):
	steps_queue.append(direction)
	var icon = Sprite.new()
	icon.texture = load("res://textures/gui/others/atlases/DirectionIcon" + icon_name + ".tres")
	icon.centered = false
	icon.scale = Vector2.ONE * QUEUE_ICON / icon.texture.get_width()
	steps_queue_icons.append(icon)
	$DirectionIconsLayer.add_child(icon)
	_place_queue_icons()


# Setas lado a lado, depois do contador de movimentos. Quando a linha chega perto do botão de menu, continua embaixo
func _place_queue_icons():
	var corner = Vector2(hud.end(), ScreenFrame.top_left().y + QUEUE_MARGIN)
	var per_line = int(($Pause.position.x - corner.x) / QUEUE_STEP)
	for i in steps_queue_icons.size():
		steps_queue_icons[i].position = corner + Vector2(i % per_line, i / per_line) * QUEUE_STEP


func _proceed():
	var out_of_steps = not level_is_finished and steps_made >= step_limit and not player.get_node("MovingBetweenHoles").is_playing()
	if out_of_steps:
		_clear_queue()
	if(steps_queue.empty()):
		if _get_current_tile() != "End" and _get_current_tile() != "DryFloor":
			if player.is_moving:
				if player.direction == Direction.LEFT or player.direction == Direction.RIGHT:
					$ScreenShakingHorizontal.play("Shake")
				if player.direction == Direction.UP or player.direction == Direction.DOWN:
					$ScreenShakingVertical.play("Shake")
				if can_play_sound:
					Input.vibrate_handheld()
		player._stop(_get_current_tile())
		if out_of_steps:
			_lose_level()
	else:
		player.direction = steps_queue[0]
		steps_queue.remove(0)
		steps_queue_icons.pop_front().queue_free()
		_place_queue_icons()
		if _get_next_tile() != "Wall":
			# Antes de começar a se mover, primeiro verifica se não há um objeto móvel ao lado do jogador
			if _has_movable_object_next_to_player():
				if _is_movable_object_movable_now():
					_add_movable_objects_to_movable_objects_being_pushed_list()
					if $ScreenShakingHorizontal.is_playing():
						$ScreenShakingHorizontal.stop()
						$LevelContainer.set_position(Vector2(0, 0))
					if $ScreenShakingVertical.is_playing():
						$ScreenShakingVertical.stop()
						$LevelContainer.set_position(Vector2(0, 0))
					player._move(_get_next_tile())
					steps_made += 1
				else:
					_proceed()
			else:
				if $ScreenShakingHorizontal.is_playing():
					$ScreenShakingHorizontal.stop()
					$LevelContainer.set_position(Vector2(0, 0))
				if $ScreenShakingVertical.is_playing():
					$ScreenShakingVertical.stop()
					$LevelContainer.set_position(Vector2(0, 0))
				player._move(_get_next_tile())
				steps_made += 1
		else:
			_proceed()

func _get_next_tile():
	if player.direction == Direction.LEFT:
		return gameplay_tilemap.get_tileset().tile_get_name(gameplay_tilemap.get_cell((player.get_position().x / tile_size) - 1, player.get_position().y / tile_size))
	elif player.direction == Direction.RIGHT:
		return gameplay_tilemap.get_tileset().tile_get_name(gameplay_tilemap.get_cell((player.get_position().x / tile_size) + 1, player.get_position().y / tile_size))
	elif player.direction == Direction.UP:
		return gameplay_tilemap.get_tileset().tile_get_name(gameplay_tilemap.get_cell(player.get_position().x / tile_size, (player.get_position().y / tile_size) - 1))
	elif player.direction == Direction.DOWN:
		return gameplay_tilemap.get_tileset().tile_get_name(gameplay_tilemap.get_cell(player.get_position().x / tile_size, (player.get_position().y / tile_size) + 1))


func _get_next_tile_to_movable_object(movable_object):
	if player.direction == Direction.LEFT:
		return gameplay_tilemap.get_tileset().tile_get_name(gameplay_tilemap.get_cell((movable_object.get_position().x / tile_size) - 1, movable_object.get_position().y / tile_size))
	elif player.direction == Direction.RIGHT:
		return gameplay_tilemap.get_tileset().tile_get_name(gameplay_tilemap.get_cell((movable_object.get_position().x / tile_size) + 1, movable_object.get_position().y / tile_size))
	elif player.direction == Direction.UP:
		return gameplay_tilemap.get_tileset().tile_get_name(gameplay_tilemap.get_cell(movable_object.get_position().x / tile_size, (movable_object.get_position().y / tile_size) - 1))
	elif player.direction == Direction.DOWN:
		return gameplay_tilemap.get_tileset().tile_get_name(gameplay_tilemap.get_cell(movable_object.get_position().x / tile_size, (movable_object.get_position().y / tile_size) + 1))


func _get_current_tile():
	return gameplay_tilemap.get_tileset().tile_get_name(gameplay_tilemap.get_cell(player.get_position().x / tile_size, player.get_position().y / tile_size))


func _get_current_tile_of_movable_object(movable_object):
	return gameplay_tilemap.get_tileset().tile_get_name(gameplay_tilemap.get_cell(movable_object.get_position().x / tile_size, movable_object.get_position().y / tile_size))


func _has_movable_object_next_to_player():
	for movable_object in movable_objects_in_level:
		if player.direction == Direction.LEFT:# Objeto à esquerda do jogador
			if movable_object.get_position().x == player.get_position().x - tile_size && movable_object.get_position().y == player.get_position().y:
				return true
		elif player.direction == Direction.RIGHT:# Objeto à direita do jogador
			if movable_object.get_position().x == player.get_position().x + tile_size && movable_object.get_position().y == player.get_position().y:
				return true
		elif player.direction == Direction.UP:# Objeto acima do jogador
			if movable_object.get_position().y == player.get_position().y - tile_size && movable_object.get_position().x == player.get_position().x:
				return true
		elif player.direction == Direction.DOWN:# Objeto abaixo do jogador
			if movable_object.get_position().y == player.get_position().y + tile_size && movable_object.get_position().x == player.get_position().x:
				return true
	return false


func _has_movable_object_next_to_movable_object(movable_object):
	for object in movable_objects_in_level:
		if player.direction == Direction.LEFT:# Objeto à esquerda do jogador
			if object.get_position().x == movable_object.get_position().x - tile_size && object.get_position().y == movable_object.get_position().y:
				return true
		elif player.direction == Direction.RIGHT:# Objeto à direita do jogador
			if object.get_position().x == movable_object.get_position().x + tile_size && object.get_position().y == movable_object.get_position().y:
				return true
		elif player.direction == Direction.UP:# Objeto acima do jogador
			if object.get_position().y == movable_object.get_position().y - tile_size && object.get_position().x == movable_object.get_position().x:
				return true
		elif player.direction == Direction.DOWN:# Objeto abaixo do jogador
			if object.get_position().y == movable_object.get_position().y + tile_size && object.get_position().x == movable_object.get_position().x:
				return true
	return false


# Verifica se um objeto móvel ao lado do usuário está livre para ser movido
func _is_movable_object_movable_now():
	var can_move
	var movable_object_to_verify
	
	# No momento, o objeto móvel a se verificar é o que está imediatamente ao lado do jogador
	for movable_object in movable_objects_in_level:
		if player.direction == Direction.LEFT:# Objeto à esquerda do jogador
			if movable_object.get_position().x == player.get_position().x - tile_size && movable_object.get_position().y == player.get_position().y:
				movable_object_to_verify = movable_object
		elif player.direction == Direction.RIGHT:# Objeto à direita do jogador
			if movable_object.get_position().x == player.get_position().x + tile_size && movable_object.get_position().y == player.get_position().y:
				movable_object_to_verify = movable_object
		elif player.direction == Direction.UP:# Objeto acima do jogador
			if movable_object.get_position().y == player.get_position().y - tile_size && movable_object.get_position().x == player.get_position().x:
				movable_object_to_verify = movable_object
		elif player.direction == Direction.DOWN:# Objeto abaixo do jogador
			if movable_object.get_position().y == player.get_position().y + tile_size && movable_object.get_position().x == player.get_position().x:
				movable_object_to_verify = movable_object
	
	var done_checking = false
	while done_checking == false:
		# Objeto está encostado a uma parede
		if _get_next_tile_to_movable_object(movable_object_to_verify) == "Wall" or _get_next_tile_to_movable_object(movable_object_to_verify) == "Start" or _get_next_tile_to_movable_object(movable_object_to_verify) == "End":
			can_move = false
			done_checking = true
		else:
			# Há outro objeto móvel ao lado deste objeto
			if _has_movable_object_next_to_movable_object(movable_object_to_verify):
				# Este objeto agora será o verificado. Repete o processo de checagem
				for movable_object in movable_objects_in_level:
					if player.direction == Direction.LEFT:# Objeto à esquerda do jogador
						if movable_object.get_position().x == movable_object_to_verify.get_position().x - tile_size && movable_object.get_position().y == movable_object_to_verify.get_position().y:
							movable_object_to_verify = movable_object
					elif player.direction == Direction.RIGHT:# Objeto à direita do jogador
						if movable_object.get_position().x == movable_object_to_verify.get_position().x + tile_size && movable_object.get_position().y == movable_object_to_verify.get_position().y:
							movable_object_to_verify = movable_object
					elif player.direction == Direction.UP:# Objeto acima do jogador
						if movable_object.get_position().y == movable_object_to_verify.get_position().y - tile_size && movable_object.get_position().x == movable_object_to_verify.get_position().x:
							movable_object_to_verify = movable_object
					elif player.direction == Direction.DOWN:# Objeto abaixo do jogador
						if movable_object.get_position().y == movable_object_to_verify.get_position().y + tile_size && movable_object.get_position().x == movable_object_to_verify.get_position().x:
							movable_object_to_verify = movable_object
			else:
				can_move = true
				done_checking = true
	
	return can_move


func _add_movable_objects_to_movable_objects_being_pushed_list():
	var object_position
	var object_direction
	
	# Obtém a posição imediatamente ao lado do jogador, para saber onde está o objeto móvel que irá iniciar a lista
	if player.direction == Direction.LEFT:# Objeto à esquerda do jogador
		object_position = Vector2(player.get_position().x - tile_size, player.get_position().y)
		object_direction = Vector2(tile_size * -1, 0)
	elif player.direction == Direction.RIGHT:# Objeto à direita do jogador
		object_position = Vector2(player.get_position().x + tile_size, player.get_position().y)
		object_direction = Vector2(tile_size, 0)
	elif player.direction == Direction.UP:# Objeto acima do jogador
		object_position = Vector2(player.get_position().x, player.get_position().y - tile_size)
		object_direction = Vector2(0, tile_size * -1)
	elif player.direction == Direction.DOWN:# Objeto abaixo do jogador
		object_position = Vector2(player.get_position().x, player.get_position().y + tile_size)
		object_direction = Vector2(0, tile_size)
	
	var found_an_object
	var done_checking = false
	while done_checking == false:
		found_an_object = false
		for movable_object in level.get_node("MovableObjects").get_children():
			# Há um objeto móvel na posição. Adiciona-o a lista
			if movable_object.get_position() == object_position:
				movable_objects_being_pushed.append(movable_object)
				found_an_object = true
		# Encontrou um objeto móvel na posição definida. Repete o passo, desta vez com a posição ao lado
		if found_an_object == true:
			object_position.x += object_direction.x
			object_position.y += object_direction.y
		else:
			last_movable_object_being_pushed_in_line = movable_objects_being_pushed[movable_objects_being_pushed.size() - 1]
			done_checking = true


func _is_pushing_movable_object():
	return not movable_objects_being_pushed.empty()


# A última fase do caso: quem vence vê o final
func _ends_case():
	return Casebook.SCENES.has(GlobalService.current_stage_index) and GlobalService.current_level_index == 24


func _play_ending():
	GlobalService.casebook_exit = "res://scenes/screens/LevelSelectionScreen.tscn"
	GlobalService.play_story(Casebook.SCENES[GlobalService.current_stage_index][-1], "res://scenes/screens/CasebookScreen.tscn")


# Sair da última fase vencida sem ter visto o final também leva a ele
func _owes_ending():
	return _ends_case() and level_is_finished and not level_is_lost and not Casebook.is_solved(GlobalService.current_stage_index)


func _on_Menu_pressed():
	if _owes_ending():
		_play_ending()
		return
	get_tree().change_scene("res://scenes/screens/LevelSelectionScreen.tscn")


func _on_Repeat_pressed():
	get_tree().change_scene("res://scenes/screens/LevelScreen.tscn")


func _on_Next_pressed():
	if _ends_case():
		_play_ending()
	elif _next_is_ready():
		GlobalService.open_level(GlobalService.current_level_index + 1)
	else:
		get_tree().change_scene("res://scenes/screens/LevelSelectionScreen.tscn")


func _on_ToPauseLayerTransition_animation_finished(anim_name):
	pausing_status = PausingStatus.PAUSED


func _on_ToLevelLayerTransition_animation_finished(anim_name):
	pausing_status = PausingStatus.UNPAUSED
	# Retoma animações
	player._play_animations()
	if level.has_node("Decoration"):
		for decoration in level.get_node("Decoration").get_children():
			decoration.play()


func _get_medal():
	if steps_made <= LevelService.NECESSARY_STEPS_FOR_SILVER[GlobalService.current_stage_index - 1][GlobalService.current_level_index - 1]:
		if steps_made <= LevelService.NECESSARY_STEPS_FOR_GOLD[GlobalService.current_stage_index - 1][GlobalService.current_level_index - 1]:
			return "Gold"
		else:
			return "Silver"
	else:
		return "Bronze"
