extends SceneTree
# Fotografa o que gui.py usa: o cartão do mundo, o rosto do ícone, as peças do armário, a foto da pista,
# o quadro da abertura e o letreiro. Rode de dentro de "game":
#   godot --path . -s ../tools/clay/shoot_cards.gd [--only=icon,clue_1]
# As fotos saem em tools/clay/cards (letreiro: cards/logo/photo.png).

# nome: tamanho e função que monta a cena
const SHOTS = {
	"card1": [Vector2(640, 1600), "_card"], "card2": [Vector2(640, 1600), "_card_2"], "icon": [Vector2(900, 900), "_icon"], "opening": [Vector2(910, 480), "_scene"], "scene_2": [Vector2(910, 480), "_scene"], "scene_3": [Vector2(910, 480), "_scene"], "scene_4": [Vector2(910, 480), "_scene"], "ending": [Vector2(910, 480), "_scene"],
	"boot_opening": [Vector2(910, 480), "_scene"], "boot_rocks": [Vector2(910, 480), "_scene"], "boot_lady": [Vector2(910, 480), "_scene"], "boot_dog": [Vector2(910, 480), "_scene"], "boot_ending": [Vector2(910, 480), "_scene"],
	"clue_4": [Vector2(1260, 840), "_clue_4"], "clue_5": [Vector2(1260, 840), "_clue_5"], "clue_6": [Vector2(1260, 840), "_clue_6"], "suspect_seagull": [Vector2(600, 600), "_suspect"], "suspect_dog": [Vector2(600, 600), "_suspect"], "suspect_crab": [Vector2(600, 600), "_suspect"],
	"hat_straw": [Vector2(500, 500), "_item"], "clue_bite": [Vector2(500, 500), "_item"], "clue_paw": [Vector2(500, 500), "_item"], "clue_fur": [Vector2(500, 500), "_item"],
	"clue_2": [Vector2(1260, 840), "_clue_2"], "clue_3": [Vector2(1260, 840), "_clue_3"], "suspect_bandit": [Vector2(600, 600), "_suspect"], "suspect_cat": [Vector2(600, 600), "_suspect"], "suspect_owl": [Vector2(600, 600), "_suspect"],
	"card3": [Vector2(640, 1600), "_card_3"], "circus_opening": [Vector2(910, 480), "_scene"], "circus_backstage": [Vector2(910, 480), "_scene"], "circus_yard": [Vector2(910, 480), "_scene"], "circus_lake": [Vector2(910, 480), "_scene"], "circus_ending": [Vector2(910, 480), "_scene"],
	"clue_7": [Vector2(1260, 840), "_clue_7"], "clue_8": [Vector2(1260, 840), "_clue_8"], "clue_9": [Vector2(1260, 840), "_clue_9"], "suspect_mage": [Vector2(600, 600), "_suspect"], "suspect_rabbit": [Vector2(600, 600), "_suspect"], "suspect_acrobat": [Vector2(600, 600), "_suspect"],
	"hat_top": [Vector2(500, 500), "_item"], "clue_carrot": [Vector2(500, 500), "_item"], "clue_slipper": [Vector2(500, 500), "_item"], "clue_scarf": [Vector2(500, 500), "_item"],
	"card4": [Vector2(640, 1600), "_card_4"], "museum_opening": [Vector2(910, 480), "_scene"], "museum_egypt": [Vector2(910, 480), "_scene"], "museum_dinos": [Vector2(910, 480), "_scene"], "museum_space": [Vector2(910, 480), "_scene"], "museum_ending": [Vector2(910, 480), "_scene"],
	"clue_10": [Vector2(1260, 840), "_clue_10"], "clue_11": [Vector2(1260, 840), "_clue_11"], "clue_12": [Vector2(1260, 840), "_clue_12"], "suspect_guard": [Vector2(600, 600), "_suspect"], "suspect_restorer": [Vector2(600, 600), "_suspect"], "suspect_robot": [Vector2(600, 600), "_suspect"],
	"hat_guard": [Vector2(500, 500), "_item"], "clue_trail": [Vector2(500, 500), "_item"], "clue_brush": [Vector2(500, 500), "_item"], "clue_socket": [Vector2(500, 500), "_item"],
	"clue_1": [Vector2(1260, 840), "_clue_1"],
	"outfit_detective": [Vector2(500, 500), "_outfit"], "outfit_pajama": [Vector2(500, 500), "_outfit"], "outfit_coral": [Vector2(500, 500), "_outfit"], "outfit_stripes": [Vector2(500, 500), "_outfit"],
	"hat": [Vector2(500, 500), "_item"], "hand_magnifier": [Vector2(500, 500), "_item"], "lens": [Vector2(1000, 1000), "_lens"], "hand_lantern": [Vector2(500, 500), "_item"], "clue": [Vector2(500, 500), "_item"], "clue_sleep": [Vector2(500, 500), "_item"], "clue_scrap": [Vector2(500, 500), "_item"], "logo/photo": [Vector2(1500, 1100), "_logo"]}
# O instante de cada cena que vira o quadrinho do caderno
const MOMENTS = {"opening": 7.0, "scene_2": 7.6, "scene_3": 7.0, "scene_4": 9.6, "ending": 10.4, "boot_opening": 2.4, "boot_rocks": 3.4, "boot_lady": 7.4, "boot_dog": 5.2, "boot_ending": 10.8, "circus_opening": 7.4, "circus_backstage": 4.9, "circus_yard": 6.0, "circus_lake": 5.0, "circus_ending": 24.8, "museum_opening": 5.2, "museum_egypt": 9.8, "museum_dinos": 5.9, "museum_space": 7.9, "museum_ending": 28.6}
# letra, x, y, z, escala, inclinação, giro
const LETTERS = [
	["D_small", -1.62, 1.28, 0.1, 0.58, 0.14, 0.1], ["E_small", -1.14, 1.38, 0.1, 0.58, 0.08, 0.0], ["T_small", -0.68, 1.45, 0.1, 0.58, 0.05, 0.0], ["E_small", -0.22, 1.47, 0.1, 0.58, 0.0, 0.0],
	["T_small", 0.24, 1.47, 0.1, 0.58, -0.03, 0.0], ["I_small", 0.58, 1.44, 0.1, 0.58, -0.06, 0.0], ["V_small", 0.95, 1.38, 0.1, 0.58, -0.09, 0.0], ["E_small", 1.42, 1.28, 0.1, 0.58, -0.14, -0.1],
	["J", -1.86, -0.22, 0.0, 1.45, 0.07, 0.12], ["U", -0.74, 0.0, 0.0, 1.45, 0.03, 0.05], ["L", 0.36, -0.20, 0.0, 1.45, -0.02, 0.0], ["I", 1.16, -0.20, 0.0, 1.45, -0.03, 0.0], ["A", 2.06, -0.24, 0.0, 1.45, -0.07, -0.1]]

var _queue = []
var _frame = 0
var _view
var _kit


func _init():
	_queue = SHOTS.keys()
	for argument in OS.get_cmdline_args():
		if argument.begins_with("--only="):
			_queue = Array(argument.substr(7).split(","))


func _idle(_delta):
	_frame += 1
	if _frame < 4:
		return
	if _frame % 7 == 4:
		_kit = root.get_node("ClayKit")
		_kit.stop_motion = false
		_kit.low_detail = false
		_view = Viewport.new()
		_view.size = SHOTS[_queue[0]][0]
		_view.own_world = true
		_view.msaa = Viewport.MSAA_4X
		_view.shadow_atlas_size = 4096
		_view.render_target_update_mode = Viewport.UPDATE_ALWAYS
		root.add_child(_view)
		call(SHOTS[_queue[0]][1], _queue[0])
	elif _frame % 7 == 3:
		var image = _view.get_texture().get_data()
		image.flip_y()
		image.convert(Image.FORMAT_RGBA8)
		image.save_png(ProjectSettings.globalize_path("res://") + "../tools/clay/cards/" + _queue.pop_front() + ".png")
		_view.free()
		if _queue.empty():
			quit()


func _room(view, place = 0):
	var room = load("res://scripts/clay/Room.gd").new()
	_view.add_child(room)
	room.build(view, place)
	room.set_process(false)
	return room


func _card(_name):
	var room = _room("card")
	room.add_footprints(Vector3(-2.2, 0, 1.6), Vector3(-0.7, 0, -0.9), 6, 0.62)
	room.camera.keep_aspect = Camera.KEEP_HEIGHT


func _beach(place):
	var beach = load("res://scripts/clay/Beach.gd").new()
	_view.add_child(beach)
	beach.build("story", place)
	beach.set_process(false)
	return beach


# A bota sozinha na beira do mar, do jeito que a Júlia a encontra
func _card_2(_name):
	var beach = _beach(1)
	for piece in beach.get_children():
		# Nuvem branca atrás do título branco atrapalharia
		if piece is MeshInstance and piece.mesh == _kit.mesh("cloud"):
			piece.visible = false
	_prop(beach, "boot", Vector3(0.05, 0, 0.25), 0.55, 1.7)
	beach.add_footprints(Vector3(0.45, 0, 0.85), Vector3(-0.35, 0, 2.2), 5, 0.8)
	beach.camera.fov = 40.0
	beach.camera.look_at_from_position(Vector3(0.0, 1.55, 4.9), Vector3(0.0, 1.05, 0.0), Vector3.UP)


func _circus(place):
	var circus = load("res://scripts/clay/Circus.gd").new()
	_view.add_child(circus)
	circus.build("story", place)
	circus.set_process(false)
	return circus


# O palhaço sem nariz, sozinho no picadeiro
func _card_3(_name):
	var circus = _circus(0)
	_actor(circus, "clown", Vector3(0, 0, 0.2), 0.0, [Vector2(0.65, 0.5), Vector2(0.65, 0.5)], ["Eyes", "BrowsSad", "Ooh"])
	circus.camera.fov = 40.0
	circus.camera.look_at_from_position(Vector3(0.0, 1.6, 5.2), Vector3(0.0, 1.28, 0.0), Vector3.UP)


func _museum(place):
	var museum = load("res://scripts/clay/Museum.gd").new()
	_view.add_child(museum)
	museum.build("story", place)
	museum.set_process(false)
	return museum


# A dama de mármore no meio do salão, saindo do lugar dela
func _card_4(_name):
	var museum = _museum(0)
	_prop(museum, "spot", Vector3(-0.42, 0, -0.45), 0.0, 1.1)
	_prop(museum, "statue_lady", Vector3(0.15, 0, 0.25), -0.12, 1.25)
	museum.add_child(_kit.piece("statue_lady", Vector3(0.15, 0, 0.25), -0.12, 1.25, "Eyes", _kit.character_material()))
	museum.camera.fov = 40.0
	museum.camera.look_at_from_position(Vector3(0.0, 1.7, 5.4), Vector3(0.0, 1.42, 0.0), Vector3.UP)


# Fundo transparente, com a luz de estúdio
func _studio(from, to, fov):
	_view.transparent_bg = true
	_kit.set_mood(_kit.STUDIO, 1)
	var lights = _kit.lights(20)
	lights.get_child(1).free()
	lights.get_child(0).rotation_degrees = Vector3(-40, -32, 0)
	_view.add_child(lights)
	var camera = Camera.new()
	camera.fov = fov
	_view.add_child(camera)
	camera.look_at_from_position(from, to, Vector3.UP)
	camera.current = true


func _icon(_name):
	_studio(Vector3(0, 1.10, 4.2), Vector3(0.06, 1.03, 0), 12.5)
	var julia = load("res://scripts/clay/Julia3D.gd").new()
	julia.idle_facing = -0.18
	julia.mood = ["Eyes", "BrowsUp", "Smile"]
	julia.wear(["outfit_detective", "hat"])
	_view.add_child(julia)
	julia.freeze([Vector2(0.24, 0.05), Vector2(0.15, 1.35)], [Vector2(), Vector2()], 0.0, 0.06)
	# A lupa na mão, ao lado do rosto
	var glass = _kit.piece("magnifier", Vector3(0.225, 0.85, 0.38), 0.0, 0.36, "Mesh", _kit.material(Color.white, 0.6))
	glass.rotation.z = -1.45
	_view.add_child(glass)


func _outfit(name):
	_studio(Vector3(0.5, 0.82, 5.2), Vector3(0, 0.63, 0), 15.0)
	var julia = load("res://scripts/clay/Julia3D.gd").new()
	julia.idle_facing = 0.12
	julia.mood = ["Eyes", "Brows", "Smile"]
	julia.wear([name])
	_view.add_child(julia)
	julia.freeze([Vector2(0.45, 0.05), Vector2(0.45, 0.05)])


func _item(name):
	_studio(Vector3(0, 0.0 if name.begins_with("clue") else 0.9, 4.2), Vector3(), 13.0)
	var stand = Spatial.new()
	stand.rotation.y = {"hat": -0.3, "hat_straw": -0.3, "hat_top": 0.0, "hat_guard": -0.1, "hand_lantern": 1.05}.get(name, -0.15)
	var piece = _kit.piece(name, Vector3(), 0.0, 1.0, "Mesh", _kit.character_material())
	var box = piece.mesh.get_aabb()
	var size = 0.8 / max(box.size.x, max(box.size.y, box.size.z))
	piece.scale = Vector3.ONE * size
	piece.translation = -(box.position + box.size / 2.0) * size
	if _kit.has_part(name, "Glow"):
		piece.add_child(_kit.piece(name, Vector3(), 0.0, 1.0, "Glow", _kit.material(Color.white, 0.5, 0.0, 0.4)))
	stand.add_child(piece)
	if name == "hand_magnifier":
		# De frente, com o cabo caindo para o lado
		stand.transform.basis = Basis(Vector3.BACK, 0.6) * Basis(Vector3.RIGHT, deg2rad(35))
	_view.add_child(stand)


# A lupa de frente, que gui.py fura no vidro para passar sobre as fotos das pistas
func _lens(_name):
	_studio(Vector3(0, 0, 6.0), Vector3(0, 0, 0), 13.0)
	var piece = _kit.piece("magnifier", Vector3(-0.14, 0.14, 0), 0.0, 1.0, "Mesh", _kit.character_material())
	_view.add_child(piece)


# Pista 1: a pegada da pantufa, enorme ao lado do pé da Júlia, à luz da lanterna
func _clue_1(_name):
	var room = _room("menu")
	var trail = room.add_footprints(Vector3(-0.55, 0, 0.75), Vector3(2.6, 0, -0.95), 5, 1.25)
	for piece in trail:
		piece.translation.y = 0.085
	var julia = load("res://scripts/clay/Julia3D.gd").new()
	julia.translation = Vector3(0.05, 0.06, 0.0)
	julia.idle_facing = 0.35
	julia.mood = ["Eyes", "BrowsUp", "Ooh"]
	julia.wear(["outfit_detective", "hat", "hand_lantern"])
	room.add_child(julia)
	julia.freeze([Vector2(0.9, 0.3), Vector2(0.25, 0.75)], [Vector2(0.05, 0), Vector2(0.05, 0)], 0.0, 0.0, 0.05)
	var beam = MeshInstance.new()
	beam.mesh = _kit.halo_mesh()
	beam.material_override = _kit.halo_material(Color("ffe9a0"), 0.9)
	beam.scale = Vector3.ONE * 2.6
	beam.translation = Vector3(0.6, 0.09, 0.4)
	room.add_child(beam)
	room.camera.fov = 30.0
	room.camera.look_at_from_position(Vector3(0.75, 2.0, 3.6), Vector3(0.42, 0.42, 0.0), Vector3.UP)


# Pista 2: um soninho que caiu do saco, no quarto da Didi
func _clue_2(_name):
	var room = _room("menu", 1)
	var bubble = _prop(room, "sleep", Vector3(0.72, 0.42, 0.85), 0.05, 1.25)
	bubble.rotation.z = -0.35
	_actor(room, null, Vector3(-0.35, 0.05, 0.15), 0.6, [Vector2(0.55, 0.3), Vector2(0.25, 0.9)], ["Eyes", "BrowsUp", "Ooh"])
	_actor(room, "didi", Vector3(1.75, 0.05, 0.0), -0.45, [Vector2(0.95, 0.2), Vector2(0.3, 0.1)], ["Eyes", "BrowsUp", "Open"])
	_beam(room, Vector3(0.75, 0.09, 0.8))
	room.camera.fov = 30.0
	room.camera.look_at_from_position(Vector3(0.85, 1.95, 4.1), Vector3(0.72, 0.52, 0.0), Vector3.UP)


# Pista 3: o retalho do saco, que é uma fronha remendada, no quarto da Gaia
func _clue_3(_name):
	var room = _room("menu", 2)
	var scrap = _prop(room, "scrap", Vector3(0.75, 0.30, 0.85), 0.35, 1.45)
	scrap.rotation.x = 0.35
	_actor(room, null, Vector3(-0.25, 0.05, 0.15), 0.6, [Vector2(0.35, 0.1), Vector2(0.25, 0.9)], ["Eyes", "BrowsBrave", "Smile"])
	_actor(room, "didi", Vector3(1.75, 0.05, 0.1), -0.55, [Vector2(0.3, 0.1), Vector2(0.4, 1.0)], ["Eyes", "BrowsUp", "Ooh"])
	_beam(room, Vector3(0.75, 0.09, 0.9))
	room.camera.fov = 30.0
	room.camera.look_at_from_position(Vector3(0.80, 2.15, 3.9), Vector3(0.75, 0.48, 0.05), Vector3.UP)


# Pista 1 da bota: as marcas de dentes no cano
func _clue_4(_name):
	var beach = _beach(1)
	_prop(beach, "boot_bitten", Vector3(0.72, 0, 0.75), 0.15, 2.1)
	_actor(beach, null, Vector3(-0.45, 0, 0.15), 0.6, [Vector2(0.55, 0.3), Vector2(0.25, 1.0)], ["Eyes", "BrowsUp", "Ooh"], "hand_magnifier")
	beach.camera.fov = 30.0
	beach.camera.look_at_from_position(Vector3(0.45, 1.6, 4.0), Vector3(0.32, 0.60, 0.1), Vector3.UP)


# Pista 2: as marcas de pata
func _clue_5(_name):
	var beach = _beach(3)
	beach.add_footprints(Vector3(0.55, 0, 1.25), Vector3(2.2, 0, -1.0), 6, 1.6)
	_actor(beach, null, Vector3(-0.25, 0, 0.1), 0.65, [Vector2(0.3, 0.1), Vector2(0.25, 1.0)], ["Eyes", "BrowsBrave", "Smile"], "hand_magnifier")
	beach.camera.fov = 30.0
	beach.camera.look_at_from_position(Vector3(0.65, 2.3, 3.9), Vector3(0.55, 0.45, 0.1), Vector3.UP)


# Pista 3: o tufo de pelo no banco
func _clue_6(_name):
	var beach = _beach(2)
	_prop(beach, "fur_tuft", Vector3(0.88, 0.32, -0.80), 0.2, 0.85)
	_actor(beach, null, Vector3(0.12, 0, -0.35), 0.95, [Vector2(0.3, 0.1), Vector2(0.25, 1.0)], ["Eyes", "BrowsUp", "Ooh"], "hand_magnifier")
	beach.camera.fov = 26.0
	beach.camera.look_at_from_position(Vector3(0.70, 1.45, 2.6), Vector3(0.58, 0.58, -0.6), Vector3.UP)


# Pista 1 do nariz: a cenoura roída nos bastidores
func _clue_7(_name):
	var circus = _circus(1)
	var carrot = _prop(circus, "carrot_bitten", Vector3(0.78, 0.13, 0.75), 0.0, 1.5)
	carrot.rotation = Vector3(0, 0.5, 1.45)
	_actor(circus, null, Vector3(-0.35, 0, 0.1), 0.65, [Vector2(0.55, 0.3), Vector2(0.25, 1.0)], ["Eyes", "BrowsUp", "Ooh"], "hand_magnifier")
	circus.camera.fov = 30.0
	circus.camera.look_at_from_position(Vector3(0.5, 1.7, 3.9), Vector3(0.35, 0.58, 0.1), Vector3.UP)


# Pista 2: as pegadas de sapatilha na neve
func _clue_8(_name):
	var circus = _circus(2)
	circus.add_footprints(Vector3(0.45, 0, 1.25), Vector3(1.9, 0, -0.9), 7, 1.5)
	_actor(circus, null, Vector3(-0.35, 0, 0.1), 0.65, [Vector2(0.3, 0.1), Vector2(0.25, 1.0)], ["Eyes", "BrowsBrave", "Smile"], "hand_magnifier")
	circus.camera.fov = 30.0
	circus.camera.look_at_from_position(Vector3(0.55, 2.3, 3.9), Vector3(0.45, 0.48, 0.1), Vector3.UP)


# Pista 3: o cachecol caído
func _clue_9(_name):
	var circus = _circus(2)
	_prop(circus, "scarf", Vector3(0.80, 0, 0.70), -0.25, 1.25)
	_actor(circus, null, Vector3(-0.35, 0, 0.0), 0.65, [Vector2(0.55, 0.3), Vector2(0.25, 1.0)], ["Eyes", "BrowsUp", "Ooh"], "hand_magnifier")
	circus.camera.fov = 30.0
	circus.camera.look_at_from_position(Vector3(0.5, 2.0, 3.9), Vector3(0.38, 0.50, 0.1), Vector3.UP)


# Pista 1 das estátuas: o rastro que brilha na cera
func _clue_10(_name):
	var museum = _museum(1)
	museum.add_trail(Vector3(0.35, 0, 1.15), Vector3(1.9, 0, -0.9), 6, 1.25)
	_actor(museum, null, Vector3(-0.40, 0, 0.1), 0.65, [Vector2(0.55, 0.3), Vector2(0.25, 1.0)], ["Eyes", "BrowsUp", "Ooh"], "hand_magnifier")
	museum.camera.fov = 30.0
	museum.camera.look_at_from_position(Vector3(0.55, 2.3, 3.9), Vector3(0.45, 0.48, 0.1), Vector3.UP)


# Pista 2: o tufo de escova, preso no canto da base de uma estátua
func _clue_11(_name):
	var museum = _museum(1)
	_prop(museum, "statue_cat", Vector3(1.10, 0, 0.0), -0.2, 1.0)
	var tuft = _prop(museum, "tuft", Vector3(0.80, 0.10, 0.42), 0.0, 1.15)
	tuft.rotation.z = 0.3
	_actor(museum, null, Vector3(-0.20, 0, 0.15), 0.75, [Vector2(0.3, 0.1), Vector2(0.25, 1.0)], ["Eyes", "BrowsBrave", "Smile"], "hand_magnifier")
	museum.camera.fov = 30.0
	museum.camera.look_at_from_position(Vector3(0.5, 1.6, 3.7), Vector3(0.42, 0.60, 0.1), Vector3.UP)


# Pista 3: a tomada, com marcas de rodinhas no chão
func _clue_12(_name):
	var museum = _museum(2)
	var plug = _prop(museum, "socket", Vector3(1.15, 0.38, -2.62), 0.0, 1.5)
	plug.translation.y = 0.36
	museum.add_trail(Vector3(1.15, 0, -2.15), Vector3(0.95, 0, -0.35), 5, 1.15)
	_actor(museum, null, Vector3(0.02, 0, -1.35), 0.95, [Vector2(0.55, 0.3), Vector2(0.25, 1.0)], ["Eyes", "BrowsUp", "Ooh"], "hand_magnifier")
	museum.camera.fov = 30.0
	museum.camera.look_at_from_position(Vector3(0.75, 1.9, 2.2), Vector3(0.68, 0.55, -1.6), Vector3.UP)


func _prop(room, model, position, turn, size):
	var piece = _kit.piece(model, position, turn, size, "Mesh", _kit.model_material(model))
	room.add_child(piece)
	return piece


func _actor(room, who, position, turn, arms, mood, tool_model = "hand_lantern"):
	var actor = load("res://scripts/clay/Julia3D.gd").new(who)
	actor.translation = position
	actor.idle_facing = turn
	actor.mood = mood
	if who == null:
		actor.wear(["outfit_detective", "hat", tool_model])
	room.add_child(actor)
	actor.freeze(arms, [Vector2(0.05, 0), Vector2(0.05, 0)], 0.0, 0.0, 0.08)


func _beam(room, position):
	var beam = MeshInstance.new()
	beam.mesh = _kit.halo_mesh()
	beam.material_override = _kit.halo_material(Color("ffe9a0"), 0.9)
	beam.scale = Vector3.ONE * 2.6
	beam.translation = position
	room.add_child(beam)


# Os suspeitos da tela de palpite
func _suspect(name):
	if name in ["suspect_guard", "suspect_restorer"]:
		_studio(Vector3(0.3, 1.2, 5.0), Vector3(0, 0.93, 0), 23.0)
		var who = load("res://scripts/clay/Julia3D.gd").new(name.substr(8))
		who.idle_facing = 0.25
		who.mood = ["Eyes", "Brows", "Smile"]
		_view.add_child(who)
		who.freeze([Vector2(0.4, 0.05), Vector2(0.35, 0.6)])
		return
	if name == "suspect_robot":
		_studio(Vector3(0.3, 1.0, 5.0), Vector3(0, 0.42, 0), 12.5)
		var robot = load("res://scripts/clay/Robot3D.gd").new()
		robot.facing = 0.3
		robot.hold("duster")
		_view.add_child(robot)
		robot.freeze()
		return
	if name in ["suspect_mage", "suspect_acrobat"]:
		var tall = 1.0 if name == "suspect_mage" else 0.62
		_studio(Vector3(0.3, 1.2, 5.0), Vector3(0, tall, 0), 25.0 if name == "suspect_mage" else 16.0)
		_actor(_view, name.substr(8), Vector3(), 0.25, [Vector2(0.4, 0.05), Vector2(0.4, 0.05)], ["Eyes", "Brows", "Smile"])
		return
	_studio(Vector3(0.3, 1.0, 5.0), Vector3(0, 0.60 if name in ["suspect_bandit", "suspect_rabbit"] else 0.48, 0), 15.5 if name in ["suspect_bandit", "suspect_rabbit"] else 13.0)
	if name == "suspect_bandit":
		_actor(_view, "bandit", Vector3(), 0.35, [Vector2(0.4, 0.05), Vector2(0.4, 0.05)], ["Eyes", "Brows", "Smile"])
	elif name == "suspect_rabbit":
		var rabbit = load("res://scripts/clay/Rabbit3D.gd").new()
		rabbit.facing = 0.35
		rabbit.hold("carrot")
		_view.add_child(rabbit)
		rabbit.freeze()
	elif name == "suspect_dog":
		var dog = load("res://scripts/clay/Dog3D.gd").new()
		dog.pose = dog.Pose.SIT
		dog.facing = 0.45
		dog.scale = Vector3.ONE * 0.82
		_view.add_child(dog)
		dog.freeze()
	else:
		_view.add_child(_kit.piece(name.substr(8), Vector3(), 0.2, 1.0, "Mesh", _kit.character_material()))


# Um quadro de cada cena da história
func _scene(name):
	root.get_node("GlobalService").story = name
	var screen = load("res://scenes/screens/StoryScreen.tscn").instance()
	_view.add_child(screen)
	screen.set_process(false)
	for step in range(0, int(MOMENTS[name] * 10.0) + 1):
		screen.set_time(step * 0.1)
		for actor in screen.scene.room.get_children():
			if actor.has_method("freeze") and actor.playing:
				actor._process(0.05)
				actor._process(0.05)
	screen.scene.settle_balloon()
	screen.get_node("Skip").visible = false


func _logo(_name):
	_studio(Vector3(0, 0, 13), Vector3(), 20)
	for letter in LETTERS:
		var scene = PackedSceneGLTF.new().import_gltf_scene(ProjectSettings.globalize_path("res://") + "../tools/clay/cards/logo/" + letter[0] + ".glb")
		for part in scene.get_children():
			if part is MeshInstance:
				_put(part.mesh, Vector3(letter[1], letter[2], letter[3]), letter[4], letter[5], letter[6])
		scene.free()
	# O chapéu cai sobre o A, e a lupa espia embaixo
	var hat = _kit.mesh("hat")
	_put(hat, Vector3(2.30, 0.24, 0.0), 1.35, -0.20, -0.2)
	_put(_kit.mesh("magnifier"), Vector3(-2.45, -0.62, 0.55), 1.0, -1.35, 0.0)


func _put(mesh, position, scale, tilt, turn):
	var piece = MeshInstance.new()
	piece.mesh = mesh
	piece.material_override = _kit.material(Color.white, 0.5)
	piece.translation = position
	piece.rotation = Vector3(0, turn, tilt)
	piece.scale = Vector3.ONE * scale
	_view.add_child(piece)
