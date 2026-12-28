extends Spatial
# O quarto da Júlia, montado como um palco: fundo dos menus, cena de abertura e foto da pista.
# Uma unidade é quase a altura da Júlia. A parede do fundo fica em z = WALL.


const Julia3D = preload("res://scripts/clay/Julia3D.gd")
const Scenery = preload("res://scripts/clay/Scenery.gd")
const Ambience = preload("res://scripts/clay/Ambience.gd")
const WALL = -2.1
const BED = Vector3(-2.35, 0, -0.95)
const LAMP = Vector3(-1.2, 0, -1.72)
# modelo, x, z, escala, giro
const FURNITURE = [
	["nightstand", -1.2, -1.72, 1.0, 0.0], ["shelf", 2.45, -1.85, 1.05, 0.0], ["shelf", -4.75, -1.85, 1.05, 0.0], ["rug", 0.55, 0.15, 1.15, 0.0],
	["teddy", 3.75, -1.45, 1.05, -0.35], ["ball_star", 1.22, -1.45, 1.0, 0.6], ["toy_car", 4.3, -0.35, 1.0, -0.5], ["duck", -3.55, -0.2, 0.9, 0.5], ["books", 3.2, -0.75, 1.0, 0.4],
	["books", -3.65, -1.6, 1.0, -0.3], ["nightstand", 5.1, -1.72, 1.0, 0.0], ["teddy", -5.7, -0.9, 1.0, 0.5], ["ball_star", 6.0, -1.2, 1.0, 2.0]]
# Estrelas, luas e nuvens douradas da parede: modelo, x, y, escala, inclinação
const WALLPAPER = [
	["star", -4.9, 2.65, 0.13, 0.2], ["star", -3.7, 1.75, 0.10, -0.2], ["cloud", -2.9, 2.55, 0.30, 0.0], ["star", -1.75, 1.9, 0.12, 0.3], ["star", -1.15, 2.75, 0.09, 0.0],
	["star", 1.55, 2.5, 0.12, -0.2], ["cloud", 2.6, 2.75, 0.32, 0.0], ["star", 3.55, 2.1, 0.13, 0.25], ["moon", 4.6, 2.6, 0.20, 0.2], ["star", 5.5, 1.95, 0.10, 0.0],
	["star", 0.95, 0.95, 0.08, 0.3], ["star", -5.9, 1.9, 0.12, 0.1], ["cloud", 6.6, 2.5, 0.3, 0.0], ["star", 4.2, 1.55, 0.09, -0.3], ["star", -4.3, 3.1, 0.08, 0.0], ["star", 0.4, 3.15, 0.1, 0.2]]
# Câmera de cada tela: posição, inclinação e abertura; e onde a Júlia fica (posição e giro), se aparecer
const VIEWS = {
	"splash": [Vector3(0.75, 1.5, 5.9), -5.5, 30.0, Vector3(-0.75, 0.0, 0.75), 0.30],
	"closet": [Vector3(1.25, 1.12, 5.4), -5.0, 24.0, Vector3(-0.15, 0.06, 0.45), 0.18],
	"menu": [Vector3(0.6, 2.0, 6.4), -11.0, 34.0],
	"card": [Vector3(-1.75, 1.75, 4.6), -8.0, 34.0]}

var camera = Camera.new()
var julia
var sleeper_quilt
var made_quilt
var _ambience
var _scenery
var _camera_x = 0.0
var _time = 0.0
var _breathing = true


func build(view = "menu"):
	ClayKit.low_detail = false
	var mood = ClayKit.set_mood(1, 0)
	var lights = ClayKit.lights(22.0)
	lights.get_child(0).rotation_degrees = Vector3(-38, -34, 0)
	add_child(lights)
	_build_walls()
	_scenery = Scenery.new(1, mood)
	add_child(_scenery)
	for item in FURNITURE:
		_scenery.put_prop(item[0], Vector3(item[1], 0, item[2]), item[4], item[3])
	_scenery.put("bed", BED)
	_scenery.flush()
	made_quilt = ClayKit.piece("bed", BED, 0.0, 1.0, "Quilt")
	sleeper_quilt = ClayKit.piece("bed", BED, 0.0, 1.0, "Covered")
	sleeper_quilt.visible = false
	add_child(made_quilt)
	add_child(sleeper_quilt)
	var lamp = OmniLight.new()
	lamp.translation = LAMP + Vector3(0.1, 1.25, 0.55)
	lamp.light_color = Color("ffb45c")
	lamp.light_energy = 0.9
	lamp.omni_range = 4.0
	add_child(lamp)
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
		add_child(julia)


func _build_walls():
	var ground = MeshInstance.new()
	ground.mesh = PlaneMesh.new()
	ground.mesh.size = Vector2(60, 40)
	ground.material_override = ClayKit.terrain_material(1)
	add_child(ground)
	_box(Vector3(60, 12, 0.4), Vector3(0, 6, WALL - 0.2), Color("5a3f9c"))
	_box(Vector3(60, 0.24, 0.12), Vector3(0, 0.12, WALL + 0.04), Color("e9d9ff"))
	var gold = ClayKit.material(Color("ffd98a"), 0.4, 0.0, 0.18)
	for item in WALLPAPER:
		var piece = ClayKit.piece(item[0], Vector3(item[1], item[2], WALL), 0.0, item[3], "Mesh", gold)
		piece.rotation.z = item[4]
		piece.scale.z = item[3] * 0.5
		piece.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
		add_child(piece)
	for x in [0.35, -6.6, 7.4]:
		for part in ["Mesh", "Glow"]:
			add_child(ClayKit.piece("window", Vector3(x, 1.95, WALL + 0.08), 0.0, 0.85, part, ClayKit.material(Color.white, 0.4, 0.0, 0.35) if part == "Glow" else null))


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
