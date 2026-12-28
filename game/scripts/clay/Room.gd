extends Spatial
# Os lugares do Mundo 1, montados como um palco: o quarto da Júlia (fundo dos menus), a casa da Didi, a casa da Gaia
# e a rua. Servem para as cenas da história e para as fotos das pistas.
# Uma unidade é quase a altura da Júlia. A parede do fundo fica em z = WALL.


const Julia3D = preload("res://scripts/clay/Julia3D.gd")
const Scenery = preload("res://scripts/clay/Scenery.gd")
const Ambience = preload("res://scripts/clay/Ambience.gd")
const WALL = -2.1
const BED = Vector3(-2.35, 0, -0.95)
const LAMP = Vector3(-1.2, 0, -1.72)
const DOOR = Vector3(-4.6, 0, WALL)
# Meia largura da folha da porta (a mesma de tools/clay/places.py)
const HINGE = 0.525
# Um para cada lugar de ClayKit.PLACES. furniture: modelo, x, z, escala, giro; wallpaper: modelo, x, y, escala, inclinação
# O quarto da Bea só aparece no final: nenhuma fase acontece nele
const BEA = -1
const BEA_ROOM = {"bed": "bed_bea", "wall": Color("2f8f86"), "skirting": Color("fff0d0"), "windows": [0.35, 7.4], "furniture": [
	["nightstand", -1.2, -1.72, 1.0, 0.0], ["rug", 0.55, 0.15, 1.15, 0.0], ["bunny", -3.4, -1.5, 1.0, 0.25], ["plant", 1.5, -1.5, 1.0, 0.4], ["shelf", 2.75, -1.85, 1.05, 0.0], ["toy_car", -4.3, -1.3, 1.0, 0.4]],
	"wallpaper": [["star", -3.4, 2.15, 0.12, -0.2], ["cloud", -2.4, 2.45, 0.26, 0.0], ["star", -1.5, 1.95, 0.10, 0.3], ["star", -1.0, 2.7, 0.11, 0.0], ["star", -3.0, 1.55, 0.09, 0.2], ["star", 1.7, 2.4, 0.12, -0.2]]}
const PLACES = [
	{"bed": "bed", "wall": Color("5a3f9c"), "skirting": Color("e9d9ff"), "windows": [0.35, -6.6, 7.4], "furniture": [
		["nightstand", -1.2, -1.72, 1.0, 0.0], ["shelf", 2.45, -1.85, 1.05, 0.0], ["shelf", -4.75, -1.85, 1.05, 0.0], ["rug", 0.55, 0.15, 1.15, 0.0],
		["teddy", 3.75, -1.45, 1.05, -0.35], ["ball_star", 1.22, -1.45, 1.0, 0.6], ["toy_car", 4.3, -0.35, 1.0, -0.5], ["duck", -3.55, -0.2, 0.9, 0.5], ["books", 3.2, -0.75, 1.0, 0.4],
		["books", -3.65, -1.6, 1.0, -0.3], ["nightstand", 5.1, -1.72, 1.0, 0.0], ["teddy", -5.7, -0.9, 1.0, 0.5], ["ball_star", 6.0, -1.2, 1.0, 2.0]],
	# Estrelas, luas e nuvens douradas
	"wallpaper": [
		["star", -4.9, 2.65, 0.13, 0.2], ["star", -3.7, 1.75, 0.10, -0.2], ["cloud", -2.9, 2.55, 0.30, 0.0], ["star", -1.75, 1.9, 0.12, 0.3], ["star", -1.15, 2.75, 0.09, 0.0],
		["star", 1.55, 2.5, 0.12, -0.2], ["cloud", 2.6, 2.75, 0.32, 0.0], ["star", 3.55, 2.1, 0.13, 0.25], ["moon", 4.6, 2.6, 0.20, 0.2], ["star", 5.5, 1.95, 0.10, 0.0],
		["star", 0.95, 0.95, 0.08, 0.3], ["star", -5.9, 1.9, 0.12, 0.1], ["cloud", 6.6, 2.5, 0.3, 0.0], ["star", 4.2, 1.55, 0.09, -0.3], ["star", -4.3, 3.1, 0.08, 0.0], ["star", 0.4, 3.15, 0.1, 0.2]]},
	{"bed": "bed_didi", "door": "door", "wall": Color("2f6fa8"), "skirting": Color("ffd9a8"), "windows": [0.35, 7.4], "furniture": [
		["nightstand", -1.2, -1.72, 1.0, 0.0], ["armchair", 2.35, -1.45, 1.05, -0.15], ["shelf", 4.35, -1.85, 1.05, 0.0], ["rug_didi", 0.55, 0.15, 1.15, 0.0],
		["plant", 3.4, -1.55, 1.05, 0.4], ["books", 1.35, -1.5, 1.0, 0.4], ["ball_star", 5.5, -1.1, 1.0, 1.0], ["plant", -5.8, -1.5, 1.1, 1.0], ["duck", 4.6, -0.5, 0.9, -0.4], ["shelf", -7.2, -1.85, 1.05, 0.0]],
	"wallpaper": [
		["star", -3.4, 1.75, 0.10, -0.2], ["moon", -2.7, 2.55, 0.18, 0.2], ["star", -1.75, 2.1, 0.12, 0.3], ["star", -1.05, 2.8, 0.09, 0.0], ["star", 1.65, 2.35, 0.13, -0.2], ["star", 2.5, 2.85, 0.10, 0.1],
		["cloud", 3.3, 2.45, 0.30, 0.0], ["star", 4.4, 2.3, 0.12, 0.25], ["star", 5.5, 2.75, 0.10, 0.0], ["star", 2.0, 1.55, 0.08, 0.3], ["star", -6.1, 2.2, 0.12, 0.1], ["star", -4.4, 2.75, 0.10, 0.4], ["star", 0.4, 3.15, 0.1, 0.2]]},
	{"bed": "bed_gaia", "door": "door_gaia", "wall": Color("7a3f8c"), "skirting": Color("f6cdf0"), "windows": [1.05, 7.4], "furniture": [
		["nightstand", -1.2, -1.72, 1.0, 0.0], ["shelf", 2.75, -1.85, 1.05, 0.0], ["rug_gaia", 0.55, 0.15, 1.15, 0.0], ["bunny", -3.4, -1.55, 1.0, 0.25], ["rocket", 3.95, -1.35, 1.1, 0.4], ["teddy", 4.75, -1.4, 1.1, -0.35],
		["castle", 3.35, -0.55, 0.9, -0.3], ["toy_car", 4.5, -0.35, 1.0, -0.5], ["books", 1.75, -1.55, 1.0, 0.3], ["castle_2", -5.75, -1.3, 0.9, 0.3], ["shelf", -7.2, -1.85, 1.05, 0.0], ["shelf", 5.8, -1.85, 1.05, 0.0]],
	"wallpaper": [
		["star", -3.4, 2.15, 0.12, -0.2], ["cloud", -2.6, 2.75, 0.26, 0.0], ["star", -1.75, 1.75, 0.09, 0.3], ["star", 0.1, 2.7, 0.11, 0.0], ["star", 1.95, 2.55, 0.12, -0.2], ["cloud", 3.0, 2.65, 0.30, 0.0], ["star", 4.0, 2.2, 0.13, 0.25],
		["star", 4.9, 2.7, 0.10, 0.0], ["star", 0.1, 1.45, 0.08, 0.3], ["star", -6.1, 2.2, 0.12, 0.1], ["star", 5.6, 2.1, 0.09, -0.3], ["star", -4.4, 2.75, 0.10, 0.4]]},
	# A rua não tem parede: as casas ficam no fundo, com o céu por cima
	{"wall": null, "furniture": [
		["house", -5.6, -3.6, 1.35, 0.10], ["house_2", -2.6, -3.9, 1.35, 0.04], ["house", 0.6, -3.8, 1.35, -0.03], ["house_2", 3.7, -3.7, 1.35, -0.05], ["house", 6.8, -3.6, 1.35, -0.12], ["house_2", 9.8, -3.7, 1.35, -0.1], ["house_2", -8.6, -3.7, 1.35, 0.1],
		["streetlamp", -4.1, -1.75, 1.05, 0.0], ["streetlamp", 1.95, -1.75, 1.05, 0.5], ["streetlamp", 7.6, -1.75, 1.05, 0.0], ["bush", -2.9, -2.0, 1.0, 0.0], ["bush", 5.6, -2.0, 1.1, 0.5], ["bush", 0.7, -2.1, 0.9, 1.0], ["mailbox", 3.1, -1.9, 1.0, 0.1],
		["fence", -5.6, -2.3, 1.0, 0.0], ["fence", -1.3, -2.35, 1.0, 0.0], ["fence", 4.4, -2.35, 1.0, 0.0], ["fence", 6.5, -2.35, 1.0, 0.0], ["bench", -0.6, -1.75, 1.0, 0.0], ["trash_can", -3.3, -1.55, 0.9, 0.2]]},
]
# Câmera de cada tela: posição, inclinação e abertura; e onde a Júlia fica (posição e giro), se aparecer
const VIEWS = {
	"splash": [Vector3(0.75, 1.5, 5.9), -5.5, 30.0, Vector3(-0.75, 0.0, 0.75), 0.30],
	"closet": [Vector3(1.25, 1.12, 5.4), -5.0, 24.0, Vector3(-0.15, 0.06, 0.45), 0.18],
	"menu": [Vector3(0.6, 2.0, 6.4), -11.0, 34.0],
	"card": [Vector3(-1.75, 1.75, 4.6), -8.0, 34.0]}

var camera = Camera.new()
# A folha da porta, na dobradiça
var door
var _place
var julia
var sleeper_quilt
var made_quilt
var _ambience
var _scenery
var _camera_x = 0.0
var _time = 0.0
var _breathing = true


func build(view = "menu", place = 0):
	ClayKit.low_detail = false
	_place = BEA_ROOM if place == BEA else PLACES[place]
	var mood = ClayKit.set_mood(1, max(0, place))
	var lights = ClayKit.lights(22.0)
	lights.get_child(0).rotation_degrees = Vector3(-38, -34, 0)
	add_child(lights)
	_build_ground()
	_scenery = Scenery.new(1, mood)
	add_child(_scenery)
	for item in _place["furniture"]:
		_scenery.put_prop(item[0], Vector3(item[1], 0, item[2]), item[4], item[3])
	if _place["wall"]:
		_build_walls()
		_scenery.put(_place["bed"], BED)
		made_quilt = ClayKit.piece(_place["bed"], BED, 0.0, 1.0, "Quilt")
		sleeper_quilt = ClayKit.piece(_place["bed"], BED, 0.0, 1.0, "Covered")
		sleeper_quilt.visible = false
		add_child(made_quilt)
		add_child(sleeper_quilt)
		_add_lamp(LAMP + Vector3(0.1, 1.25, 0.55), 4.0, 0.9)
	else:
		_build_sky()
		_add_lamp(Vector3(-4.1, 1.9, -0.9), 5.0, 1.2)
		_add_lamp(Vector3(1.95, 1.9, -0.9), 5.0, 1.2)
	_scenery.flush()
	_ambience = Ambience.new()
	add_child(_ambience)
	_ambience.build(1, mood, AABB(Vector3(-5, 0.2, -1.6), Vector3(10, 2.6, 3.5)), 0.7)
	var setup = VIEWS[view]
	camera.near = 0.2
	camera.far = 60.0
	camera.translation = setup[0]
	camera.rotation_degrees.x = setup[1]
	camera.fov = setup[2]
	_camera_x = setup[0].x
	add_child(camera)
	camera.current = true
	if setup.size() > 3:
		julia = Julia3D.new()
		julia.translation = setup[3]
		julia.idle_facing = setup[4]
		julia.glass_view = 0.1
		add_child(julia)


func _add_lamp(position, reach, energy):
	var lamp = OmniLight.new()
	lamp.translation = position
	lamp.light_color = Color("ffb45c")
	lamp.light_energy = energy
	lamp.omni_range = reach
	add_child(lamp)
	return lamp


func _build_ground():
	var ground = MeshInstance.new()
	ground.mesh = PlaneMesh.new()
	ground.mesh.size = Vector2(60, 40)
	ground.material_override = ClayKit.terrain_material(1)
	add_child(ground)


func _plane(size, position, material):
	var plane = MeshInstance.new()
	plane.mesh = PlaneMesh.new()
	plane.mesh.size = size
	plane.translation = position
	plane.material_override = material
	add_child(plane)


func _build_walls():
	_box(Vector3(60, 12, 0.4), Vector3(0, 6, WALL - 0.2), _place["wall"])
	_box(Vector3(60, 0.24, 0.12), Vector3(0, 0.12, WALL + 0.04), _place["skirting"])
	var gold = ClayKit.material(Color("ffd98a"), 0.4, 0.0, 0.18)
	for item in _place["wallpaper"]:
		_hang(item[0], Vector3(item[1], item[2], WALL), item[3], item[4], gold)
	for x in _place["windows"]:
		for part in ["Mesh", "Glow"]:
			add_child(ClayKit.piece("window", Vector3(x, 1.95, WALL + 0.08), 0.0, 0.85, part, ClayKit.material(Color.white, 0.4, 0.0, 0.35) if part == "Glow" else null))
	if _place.has("door"):
		add_child(ClayKit.piece(_place["door"], DOOR))
		door = Spatial.new()
		door.translation = DOOR - Vector3(HINGE, 0, 0)
		door.add_child(ClayKit.piece(_place["door"], Vector3(), 0.0, 1.0, "Panel"))
		add_child(door)
	if _place["bed"] == "bed_gaia":
		# A luminária de lua, a luz mais forte do quarto da Gaia
		for part in ["Mesh", "Glow"]:
			add_child(ClayKit.piece("moon_lamp", Vector3(-0.72, 2.25, WALL + 0.02), 0.0, 0.75, part, ClayKit.material(Color.white, 0.5, 0.0, 0.55) if part == "Glow" else null))
		var glow = _add_lamp(Vector3(-0.72, 2.2, WALL + 0.9), 3.4, 0.9)
		glow.light_color = Color("ff9ae8")


# Enfeite pregado na parede ou no céu, meio achatado
func _hang(model, position, scale, tilt, clay):
	var piece = ClayKit.piece(model, position, 0.0, scale, "Mesh", clay)
	piece.rotation.z = tilt
	piece.scale.z = scale * 0.5
	piece.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	add_child(piece)


func _build_sky():
	# O gramado atrás do calçamento
	_box(Vector3(60, 0.16, 8.0), Vector3(0, 0.0, -5.6), Color("3f8f52"))
	_box(Vector3(60, 0.20, 0.22), Vector3(0, 0.02, -1.45), Color("b4b0d6"))
	_build_stars()


# O céu da noite, com a lua e as estrelas
func _build_stars(moon = Vector3(3.6, 5.3, -8.6)):
	_box(Vector3(80, 30, 0.4), Vector3(0, 8, -9.0), Color("27346e"))
	var bright = ClayKit.material(Color("fff0b8"), 0.4, 0.0, 0.8)
	_hang("moon", moon, 0.75, 0.2, bright)
	var random = RandomNumberGenerator.new()
	random.seed = 7
	for i in range(34):
		_hang("star", Vector3(-15.0 + i * 0.92, random.randf_range(3.4, 7.8), -8.7), random.randf_range(0.05, 0.12), random.randf_range(-0.4, 0.4), bright)


# 0 fechada, 1 aberta para dentro do quarto
func open_door(amount):
	door.rotation.y = -1.9 * amount


func _box(size, position, color):
	var box = MeshInstance.new()
	box.mesh = CubeMesh.new()
	box.mesh.size = size
	box.translation = position
	box.material_override = ClayKit.material(color)
	add_child(box)


# Pegadas do bandido, de uma ponta a outra. Devolve as peças, na ordem em que foram pisadas
func add_footprints(from, to, count, size = 0.5):
	var trail = []
	var step = (to - from) / (count - 1)
	var side = Vector3(-step.z, 0, step.x).normalized() * 0.15
	for i in range(count):
		var piece = ClayKit.piece("footprint", from + step * i + side * (1 if i % 2 else -1) + Vector3(0, 0.055, 0), atan2(step.x, step.z), size, "Mesh", ClayKit.model_material("footprint"))
		piece.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
		add_child(piece)
		trail.append(piece)
	return trail


# Quem manda na câmera é a cena, não o respiro dos menus
func hold_camera():
	_breathing = false


func _process(delta):
	_time += delta
	_scenery.animate(delta)
	_ambience.animate(delta)
	if _breathing:
		# Leve respiro de câmera, para o quarto parecer uma maquete de verdade
		camera.translation.x = _camera_x + sin(_time * 0.25) * 0.05
