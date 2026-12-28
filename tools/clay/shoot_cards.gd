extends SceneTree
# Fotografa o que gui.py usa: o cartão do mundo, o rosto do ícone, as peças do armário, a foto da pista,
# o quadro da abertura e o letreiro. Rode de dentro de "game":
#   godot --path . -s ../tools/clay/shoot_cards.gd [--only=icon,clue_1]
# As fotos saem em tools/clay/cards (letreiro: cards/logo/photo.png).

# nome: tamanho e função que monta a cena
const SHOTS = {
	"card1": [Vector2(640, 1600), "_card"], "icon": [Vector2(900, 900), "_icon"], "opening": [Vector2(910, 480), "_opening"], "clue_1": [Vector2(1260, 840), "_clue_1"],
	"outfit_detective": [Vector2(500, 500), "_outfit"], "outfit_pajama": [Vector2(500, 500), "_outfit"], "outfit_coral": [Vector2(500, 500), "_outfit"], "outfit_stripes": [Vector2(500, 500), "_outfit"],
	"hat": [Vector2(500, 500), "_item"], "hand_lantern": [Vector2(500, 500), "_item"], "clue": [Vector2(500, 500), "_item"], "logo/photo": [Vector2(1500, 1100), "_logo"]}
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


func _room(view):
	var room = load("res://scripts/clay/Room.gd").new()
	_view.add_child(room)
	room.build(view)
	room.set_process(false)
	return room


func _card(_name):
	var room = _room("card")
	room.add_footprints(Vector3(-2.2, 0, 1.6), Vector3(-0.7, 0, -0.9), 6, 0.62)
	room.camera.keep_aspect = Camera.KEEP_HEIGHT


# Fundo transparente, com a luz de estúdio
func _studio(from, to, fov):
	_view.transparent_bg = true
	_kit.set_mood(2, 1)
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
	_studio(Vector3(0, 0.9 if name != "clue" else 0.0, 4.2), Vector3(), 13.0)
	var stand = Spatial.new()
	stand.rotation.y = {"hat": -0.3, "hand_lantern": 1.05, "clue": -0.15}[name]
	var piece = _kit.piece(name, Vector3(), 0.0, 1.0, "Mesh", _kit.character_material())
	var box = piece.mesh.get_aabb()
	var size = 0.8 / max(box.size.x, max(box.size.y, box.size.z))
	piece.scale = Vector3.ONE * size
	piece.translation = -(box.position + box.size / 2.0) * size
	if _kit.has_part(name, "Glow"):
		piece.add_child(_kit.piece(name, Vector3(), 0.0, 1.0, "Glow", _kit.material(Color.white, 0.5, 0.0, 0.4)))
	stand.add_child(piece)
	_view.add_child(stand)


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


func _opening(_name):
	var globals = root.get_node("GlobalService")
	globals.story = "opening"
	var screen = load("res://scenes/screens/StoryScreen.tscn").instance()
	_view.add_child(screen)
	screen.set_process(false)
	for step in range(0, 71):
		screen.set_time(step * 0.1)
	screen._balloon.scale = Vector3.ONE * 0.42
	screen._julia.freeze([Vector2(0.24, 0.05), Vector2(0.24, 0.05)])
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
