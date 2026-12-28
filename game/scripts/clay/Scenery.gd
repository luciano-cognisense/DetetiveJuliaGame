extends Spatial
# Enfeites das fases. Escolhe sozinho onde cada um cabe, sempre em cima dos platôs e nunca
# tapando o chão onde a Júlia desliza. O sorteio é fixo por fase: ela abre sempre igual.
# As peças paradas viram MultiMeshes, para custar poucas chamadas de desenho no celular.


const Terrain = preload("res://scripts/clay/Terrain.gd")
# Inclinação da câmera da fase (57 graus): quanto do chão atrás uma peça tapa, por unidade de altura
const COVER = 0.65

# modelo: [meia largura, meia profundidade, altura]
const SIZES = {
	"bed": [0.7, 1.05, 1.0], "nightstand": [0.42, 0.34, 1.15], "shelf": [0.85, 0.26, 1.2], "rug": [1.0, 0.9, 0.08], "teddy": [0.42, 0.4, 0.85], "ball_star": [0.32, 0.32, 0.55],
	"duck": [0.32, 0.4, 0.6], "toy_car": [0.48, 0.32, 0.45], "books": [0.4, 0.35, 0.35], "lights": [1.6, 0.25, 1.4], "tree_snow": [0.6, 0.6, 2.0],
	"column": [0.45, 0.45, 1.4], "column_broken": [0.65, 0.65, 0.8], "arch": [1.4, 0.4, 2.2], "torch": [0.3, 0.3, 1.4], "fern": [0.5, 0.5, 0.3], "puddle": [1.0, 1.0, 0.05],
	"tree": [0.6, 0.6, 2.0], "mushroom": [0.5, 0.4, 0.75], "mushroom_pink": [0.5, 0.4, 0.75], "cart": [1.0, 0.5, 1.0], "crystal_blue": [0.55, 0.55, 1.0], "crystal_pink": [0.55, 0.55, 1.3],
	"barrel_cactus": [0.5, 0.4, 0.6], "cactus": [0.55, 0.4, 1.4], "tent": [1.1, 1.2, 1.6], "bones": [0.75, 0.45, 0.4], "pots": [0.5, 0.4, 0.65], "camel": [0.95, 0.4, 1.4], "palm": [0.8, 0.8, 1.7],
	"oasis": [1.0, 1.0, 0.05], "flag": [0.3, 0.2, 1.3], "flower": [0.42, 0.42, 0.55], "flower_winter": [0.3, 0.3, 0.3], "grass": [0.35, 0.25, 0.3], "grass_frozen": [0.35, 0.25, 0.3],
	"armchair": [0.68, 0.52, 1.1], "plant": [0.48, 0.48, 1.15], "bed_didi": [0.7, 1.05, 1.0], "rug_didi": [1.0, 0.9, 0.08], "phone": [0.38, 0.34, 0.45],
	"bed_gaia": [0.7, 1.05, 1.0], "rug_gaia": [1.0, 0.9, 0.08], "bunny": [0.38, 0.4, 1.0], "rocket": [0.4, 0.4, 1.1],
	"house": [1.1, 0.82, 1.9], "house_2": [1.0, 0.82, 2.2], "streetlamp": [0.34, 0.34, 2.4], "bush": [0.58, 0.42, 0.6], "bench": [0.72, 0.38, 0.85], "fence": [1.04, 0.14, 0.75], "mailbox": [0.28, 0.3, 0.95], "hoop": [0.54, 0.5, 2.05],
	"bike": [0.64, 0.34, 0.85], "ring_stand": [0.36, 0.24, 1.2], "seagull": [0.24, 0.38, 0.7], "crab": [0.5, 0.3, 0.65], "starfish": [0.34, 0.34, 0.1], "shells": [0.32, 0.3, 0.16], "tide_pool": [0.9, 0.76, 0.14], "seaweed": [0.36, 0.3, 0.55],
	"coco_cart": [0.82, 0.62, 1.75], "parasol": [0.76, 0.76, 1.55], "beach_ball": [0.3, 0.3, 0.55], "surfboard": [0.36, 0.24, 1.3], "bucket": [0.42, 0.34, 0.42], "stall": [1.45, 0.86, 2.5], "flag_sea": [0.3, 0.2, 1.3],
	"popcorn": [0.6, 0.38, 1.4], "balloons": [0.44, 0.3, 1.66], "pins": [0.34, 0.26, 0.65], "unicycle": [0.42, 0.22, 0.95], "cannon": [0.66, 0.4, 1.0], "spotlight": [0.34, 0.34, 1.2], "bleachers": [1.3, 0.6, 1.2],
	"mirror": [0.58, 0.28, 1.4], "rack": [0.68, 0.28, 1.28], "poster": [0.42, 0.36, 1.2], "wagon": [1.1, 0.75, 1.38], "sled": [0.7, 0.4, 0.36], "snow_bush": [0.56, 0.36, 0.55], "reeds": [0.4, 0.26, 0.75], "flag_circus": [0.3, 0.2, 1.3],
	"cordon": [0.68, 0.16, 0.82], "easel": [0.46, 0.38, 1.3], "info_sign": [0.3, 0.22, 1.05], "mural": [0.66, 0.24, 1.5], "sarcophagus": [0.92, 0.42, 0.66], "dino": [1.5, 0.42, 2.1], "big_fern": [0.55, 0.5, 0.72], "dig_kit": [0.42, 0.28, 0.7],
	"big_rocket": [0.5, 0.5, 1.9], "saturn": [0.56, 0.5, 1.15], "telescope": [0.5, 0.45, 1.3], "satellite": [0.74, 0.26, 1.4], "flag_museum": [0.3, 0.2, 1.3],
	"pebble": [0.35, 0.3, 0.2], "pebble_snow": [0.35, 0.3, 0.2]}

# modelo, quantos, escala, giro máximo, perto do tabuleiro?
const SETS = {
	1: [["bed", 1, 1.05, 0.12, false], ["shelf", 2, 1.0, 0.08, false], ["nightstand", 3, 1.0, 0.25, true], ["rug", 2, 1.0, 0.5, false], ["teddy", 2, 1.0, 0.5, true],
		["ball_star", 3, 1.0, PI, false], ["duck", 2, 1.0, 0.7, false], ["toy_car", 2, 1.0, 0.8, false], ["books", 4, 1.0, 0.9, false]],
}
# Os mundos com história têm um conjunto para cada lugar (ClayKit.PLACES). Nenhum usa os obstáculos do mesmo lugar
const PLACE_SETS = {
	1: [
		SETS[1],
		[["bed_didi", 1, 1.05, 0.12, false], ["armchair", 2, 1.0, 0.35, false], ["shelf", 2, 1.0, 0.08, false], ["nightstand", 3, 1.0, 0.25, true], ["rug_didi", 2, 1.0, 0.5, false], ["plant", 3, 1.0, PI, false],
			["phone", 1, 1.0, 0.4, true], ["ball_star", 2, 1.0, PI, false], ["duck", 1, 1.0, 0.7, false], ["books", 4, 1.0, 0.9, false]],
		[["bed_gaia", 1, 1.05, 0.12, false], ["shelf", 1, 1.0, 0.08, false], ["nightstand", 3, 1.0, 0.25, true], ["rug_gaia", 2, 1.0, 0.5, false], ["bunny", 2, 1.0, 0.5, true], ["rocket", 3, 1.0, 0.8, false],
			["teddy", 2, 1.0, 0.5, false], ["toy_car", 2, 1.0, 0.8, false], ["ball_star", 2, 1.0, PI, false], ["books", 3, 1.0, 0.9, false]],
		[["house", 2, 1.0, 0.10, false], ["house_2", 2, 1.0, 0.10, false], ["streetlamp", 5, 1.0, 0.6, true], ["bench", 2, 1.0, 0.3, false], ["mailbox", 2, 1.0, 0.4, true], ["fence", 5, 1.0, 0.12, false], ["bush", 9, 1.0, 0.8, false]],
	],
	2: [
		[["bike", 1, 1.35, 0.35, true], ["palm", 3, 1.0, PI, false], ["ring_stand", 3, 1.0, 0.3, true], ["bench", 2, 1.0, 0.3, false], ["bush", 8, 1.0, 0.8, false], ["seagull", 3, 0.95, 0.9, true], ["flower", 9, 1.0, 0.6, false], ["grass", 9, 1.0, 0.6, false]],
		[["tide_pool", 2, 1.0, 0.4, false], ["crab", 2, 0.85, 0.5, true], ["seagull", 4, 0.95, 0.9, true], ["starfish", 7, 1.1, PI, false], ["shells", 6, 1.1, PI, false], ["seaweed", 9, 1.0, PI, false]],
		[["coco_cart", 1, 1.05, 0.3, false], ["palm", 4, 1.0, PI, false], ["bench", 3, 1.0, 0.25, false], ["streetlamp", 4, 1.0, 0.6, true], ["bike", 1, 1.35, 0.35, false], ["bush", 8, 1.0, 0.8, false], ["seagull", 2, 0.95, 0.9, true], ["flower", 8, 1.0, 0.6, false], ["grass", 9, 1.0, 0.6, false]],
		[["stall", 1, 1.0, 0.08, false], ["parasol", 3, 1.1, 0.6, false], ["palm", 3, 1.0, PI, false], ["surfboard", 2, 1.05, 0.5, true], ["beach_ball", 3, 1.05, PI, true], ["bucket", 3, 1.15, 0.8, true], ["crab", 1, 0.8, 0.5, false], ["seagull", 2, 0.95, 0.9, false], ["starfish", 4, 1.0, PI, false], ["shells", 6, 1.05, PI, false]]],
	3: [
		[["bleachers", 2, 1.0, 0.06, false], ["cannon", 1, 1.05, 0.5, false], ["popcorn", 2, 1.0, 0.3, true], ["balloons", 3, 1.0, 0.8, true], ["spotlight", 4, 1.0, 0.4, true], ["unicycle", 3, 1.0, 0.7, false], ["pins", 7, 1.0, 0.8, false]],
		[["rack", 3, 1.05, 0.25, false], ["mirror", 2, 1.05, 0.2, false], ["poster", 3, 1.05, 0.25, true], ["armchair", 1, 1.0, 0.3, false], ["spotlight", 3, 1.0, 0.4, true], ["unicycle", 2, 1.0, 0.7, false], ["balloons", 2, 1.0, 0.8, false], ["pins", 5, 1.0, 0.8, false]],
		[["tent", 1, 1.35, 0.15, false], ["wagon", 3, 1.0, 0.12, false], ["streetlamp", 4, 1.0, 0.6, true], ["popcorn", 1, 1.0, 0.3, false], ["tree_snow", 4, 0.95, PI, false], ["sled", 2, 1.15, 0.6, true], ["snow_bush", 7, 1.0, 0.7, false], ["grass_frozen", 7, 1.0, 0.6, false], ["flower_winter", 5, 1.0, 0.6, false]],
		[["tree_snow", 9, 1.0, PI, false], ["sled", 1, 1.15, 0.6, true], ["bench", 1, 1.0, 0.3, false], ["streetlamp", 2, 1.0, 0.6, true], ["snow_bush", 6, 1.0, 0.7, false], ["reeds", 8, 1.1, 0.8, true], ["grass_frozen", 7, 1.0, 0.6, false], ["flower_winter", 4, 1.0, 0.6, false]]],
	# No museu nenhuma estátua, coluna ou pedestal enfeita: são o bloco e os obstáculos
	4: [
		[["easel", 4, 1.0, 0.4, true], ["bench", 3, 1.0, 0.2, false], ["cordon", 6, 1.0, 0.15, false], ["info_sign", 3, 1.0, 0.3, true], ["spotlight", 4, 1.0, 0.4, true]],
		[["mural", 2, 1.0, 0.12, false], ["sarcophagus", 2, 1.0, 0.25, false], ["torch", 4, 1.0, 0.4, true], ["palm", 4, 0.95, PI, false], ["camel", 1, 0.95, 0.4, true], ["info_sign", 2, 1.0, 0.3, true], ["cordon", 2, 1.0, 0.15, false]],
		[["dino", 1, 1.05, 0.12, false], ["palm", 3, 0.95, PI, false], ["big_fern", 9, 1.0, PI, false], ["dig_kit", 3, 1.05, 0.6, true], ["info_sign", 2, 1.0, 0.3, true], ["bush", 6, 1.0, 0.8, false], ["cordon", 2, 1.0, 0.15, false]],
		[["big_rocket", 2, 1.0, 0.5, false], ["saturn", 3, 1.0, 0.5, false], ["telescope", 3, 1.05, 0.7, true], ["satellite", 3, 1.0, 0.3, true], ["info_sign", 2, 1.0, 0.3, true], ["ball_star", 2, 1.0, PI, false], ["cordon", 2, 1.0, 0.15, false]]]}
const HALOS = {"saturn": [Color("ffb86a"), 2.6, 0.26], "satellite": [Color("66b4ff"), 2.4, 0.24], "streetlamp": [Color("ffc766"), 5.2, 0.62], "house": [Color("ffb04c"), 3.4, 0.24], "house_2": [Color("ffb04c"), 3.4, 0.24], "lights": [Color("ffc766"), 3.6, 0.30], "torch": [Color("ff8a2e"), 3.6, 0.55], "mushroom": [Color("28c7e9"), 2.4, 0.42], "mushroom_pink": [Color("f05cd0"), 2.4, 0.38],
	"nightstand": [Color("ffc05c"), 4.2, 0.42], "tent": [Color("ffa04a"), 3.4, 0.32], "wagon": [Color("ffb04c"), 3.0, 0.24], "mirror": [Color("ffe0a0"), 3.0, 0.34], "spotlight": [Color("fff0b4"), 3.0, 0.34], "cart": [Color("9d8cff"), 3.2, 0.34], "crystal_blue": [Color("5a62ff"), 2.4, 0.3], "crystal_pink": [Color("d05cf0"), 2.4, 0.3]}

var _flames = []
var _stage
var _mood
var _cells
var _size
var _taken = {}
var _batches = {}
var _random = RandomNumberGenerator.new()
var _time = 0.0


func _init(stage, mood):
	_stage = stage
	_mood = mood


# Agrupa peças iguais; "flush" transforma cada grupo em um MultiMesh
func put(model, position, angle = 0.0, scale = 1.0, part = "Mesh", clay = null):
	var key = [model, part, clay]
	if not _batches.has(key):
		_batches[key] = []
	_batches[key].append(Transform(Basis(Vector3.UP, angle).scaled(Vector3.ONE * scale), position))


func flush():
	for key in _batches:
		var multimesh = MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.mesh = ClayKit.halo_mesh() if key[0] == "halo" else ClayKit.mesh(key[0], key[1])
		multimesh.instance_count = _batches[key].size()
		for i in _batches[key].size():
			multimesh.set_instance_transform(i, _batches[key][i])
		var instance = MultiMeshInstance.new()
		instance.multimesh = multimesh
		instance.material_override = key[2] if key[2] else ClayKit.model_material(key[0], key[1])
		if key[0] == "halo" or key[1] == "Glow":
			instance.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
		add_child(instance)
	_batches.clear()


# Uma peça completa, com as partes que brilham, o clarão no chão e a chama
func put_prop(model, position, angle = 0.0, scale = 1.0):
	put(model, position, angle, scale)
	if ClayKit.has_part(model, "Glow"):
		put(model, position, angle, scale, "Glow")
	if model.begins_with("bed"):
		put(model, position, angle, scale, "Quilt")
	if model == "torch":
		var flame = ClayKit.piece("torch", position + Vector3(0, 0.95 * scale, 0), angle, scale, "Flame", ClayKit.model_material("torch", "Flame"))
		flame.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
		add_child(flame)
		_flames.append([flame, scale, position.x * 3.1])
	if HALOS.has(model) and _mood["glow"] > 0.0:
		var halo = HALOS[model]
		put("halo", position + Vector3(0, 0.03, 0.9 * scale if model in ["tent", "house", "house_2", "wagon", "mirror", "spotlight"] else 0.0), 0.0, halo[1] * scale, "Mesh", ClayKit.halo_material(halo[0], halo[2] * _mood["glow"]))


# cells: Vector2 -> é platô?; occupied: células que já têm enfeite na fase original
func prepare(cells, size, occupied):
	_cells = cells
	_size = size
	for cell in occupied:
		_taken[cell] = true


# visible: FuncRef que diz se um ponto aparece na tela
func decorate(seed_value, visible):
	_random.seed = hash("julia-%d" % seed_value)
	var spots = []
	for y in range(-5, int(_size.y) + 4):
		for x in range(-7, int(_size.x) + 7):
			if _is_plateau(x, y) and visible.call_func(Vector3(x + 0.5, Terrain.HEIGHT, y + 0.5)):
				spots.append(Vector2(x, y))
	# Fases com pouco platô à vista recebem menos enfeites miúdos
	var share = clamp(spots.size() / 150.0, 0.35, 1.0)
	for entry in PLACE_SETS[_stage][ClayKit.place] if PLACE_SETS.has(_stage) else SETS[_stage]:
		var count = entry[1] if entry[1] <= 2 else int(ceil(entry[1] * share))
		var order = _shuffled(spots, entry[4])
		for spot in order:
			if count == 0:
				break
			var s = entry[2] * _random.randf_range(0.92, 1.08)
			var at = spot + Vector2(0.5, 0.5) + Vector2(_random.randf_range(-0.15, 0.15), _random.randf_range(-0.12, 0.12))
			if not fits(entry[0], at, s):
				continue
			count -= 1
			take(entry[0], at, s)
			var position = Vector3(at.x, Terrain.HEIGHT, at.y)
			var angle = _random.randf_range(-entry[3], entry[3])
			put_prop(entry[0], position, angle, s)


func _is_plateau(x, y):
	return _cells[Vector2(clamp(x, 0, _size.x - 1), clamp(y, 0, _size.y - 1))]


func _shuffled(spots, near):
	var keyed = []
	for spot in spots:
		var key = _random.randf()
		if near:
			key += _floor_distance(spot) * 0.5
		keyed.append([key, spot])
	keyed.sort_custom(self, "_by_key")
	var result = []
	for pair in keyed:
		result.append(pair[1])
	return result


func _by_key(a, b):
	return a[0] < b[0]


func _floor_distance(spot):
	for reach in range(1, 5):
		for y in range(-reach, reach + 1):
			for x in range(-reach, reach + 1):
				if not _is_plateau(spot.x + x, spot.y + y):
					return reach
	return 5


# Só entra se couber inteiro no platô, sem encostar em outro enfeite nem esconder o tabuleiro
func fits(model, at, scale, keep_view = true):
	var size = SIZES[model]
	var half_x = size[0] * scale
	var half_z = size[1] * scale
	for x in range(int(floor(at.x - half_x)), int(floor(at.x + half_x)) + 1):
		for z in range(int(floor(at.y - half_z)), int(floor(at.y + half_z)) + 1):
			if _taken.has(Vector2(x, z)) or not _is_plateau(x, z):
				return false
		var hidden = at.y - half_z * 0.5 - (Terrain.HEIGHT + size[2] * scale) * COVER + 0.42
		for z in range(int(floor(hidden)), int(floor(at.y)) + 1):
			if keep_view and not _is_plateau(x, z):
				return false
	return true


func take(model, at, scale):
	var size = SIZES[model]
	for x in range(int(floor(at.x - size[0] * scale)), int(floor(at.x + size[0] * scale)) + 1):
		for z in range(int(floor(at.y - size[1] * scale)), int(floor(at.y + size[1] * scale)) + 1):
			_taken[Vector2(x, z)] = true


func animate(delta):
	_time += delta
	var now = ClayKit.pose_time(_time)
	for item in _flames:
		var wobble = sin(now * 11.0 + item[2]) * 0.10 + sin(now * 17.0 + item[2] * 2.0) * 0.06
		item[0].scale = Vector3(1.0 - wobble * 0.5, 1.0 + wobble, 1.0 - wobble * 0.5) * item[1]
