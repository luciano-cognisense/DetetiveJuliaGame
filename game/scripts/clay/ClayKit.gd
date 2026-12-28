extends Node
# Fábrica das peças de massinha: malhas (geradas por tools/clay/models.py) e materiais.


const CLAY_SHADER = preload("res://shaders/clay.shader")
const TERRAIN_SHADER = preload("res://shaders/clay_terrain.shader")
const REFLECTION_SHADER = preload("res://shaders/clay_reflection.shader")
const HOLE_SHADER = preload("res://shaders/clay_hole.shader")
const OUTLINE_SHADER = preload("res://shaders/clay_outline.shader")
const HALO_SHADER = preload("res://shaders/clay_halo.shader")
const DETAIL = preload("res://textures/clay/ClayDetail.png")

# Paleta de cada mundo
const STAGES = {
	1: { # O Bandido Ladrão de Sono: o chão é de tábuas e os platôs são tapete com estrelas
		"top": Color("5b3f9a"), "top_2": Color("6a4bab"), "side": Color("8a68c4"), "side_2": Color("b99bea"), "floor": Color("d39a5e"), "hole": Color("5a3566"),
		"floor_gloss": 0.55, "bricks": false, "planks": true, "stars": true, "reflection": 0.16,
		"rock": "toy_blocks", "pebble": "", "patch": "patch_grass", "cube": "cube_chest"},
	2: { # O Mistério da Bota: começa no deque de frente para o mar, com o chão molhado das ondas
		"top": Color("6d9e3c"), "top_2": Color("86b84a"), "side": Color("b98a5a"), "side_2": Color("e2bd86"), "floor": Color("c98d55"), "hole": Color("6d654a"),
		"floor_gloss": 0.55, "bricks": false, "planks": true, "reflection": 0.14, "crumb": Color("b5713a"),
		"rock": "barrel", "pebble": "", "patch": "patch_mat", "cube": "cube_cooler"},
	3: { # O Nariz que Sumiu: o picadeiro virou pista de gelo, cercado de carpete vermelho com estrelas
		"top": Color("9c2430"), "top_2": Color("b5303a"), "side": Color("d8453d"), "side_2": Color("fff0d2"), "floor": Color("9fd3ee"), "hole": Color("241a3c"),
		"floor_gloss": 0.80, "bricks": false, "ice": true, "stars": true, "reflection": 0.26, "crumb": Color("ffc935"),
		"rock": "tub", "pebble": "", "patch": "patch_sawdust", "cube": "cube_magic"},
	4: { # As Estátuas que Andam: o chão de mármore do museu, encerado demais, e os platôs de carpete azul
		"top": Color("2f4c9c"), "top_2": Color("3c5fb4"), "side": Color("cfc4b4"), "side_2": Color("fbf3e2"), "floor": Color("e9e0d2"), "hole": Color("1c1a3a"),
		"floor_gloss": 0.80, "bricks": false, "checker": true, "reflection": 0.24, "crumb": Color("3f74c8"),
		"rock": "amphora", "pebble": "", "patch": "patch_velvet", "cube": "cube_statue"},
}

# O que muda em cada lugar da história. Mundo 1: quarto da Júlia, casa da Didi, casa da Gaia e as ruas.
# Mundo 2: deque, pedras, calçadão e a praia. Mundo 3: picadeiro, bastidores, pátio de neve e o lago congelado.
# Mundo 4: as salas do museu (estátuas, Egito, dinossauros e espaço)
const PLACES = {
	1: [
		{},
		{"top": Color("1c6a78"), "top_2": Color("257e8a"), "side": Color("d9703c"), "side_2": Color("f6b566"), "floor": Color("dcae74"), "rock": "cushions", "patch": "patch_shag"},
		{"top": Color("8a3d86"), "top_2": Color("9c4c98"), "side": Color("c06ab4"), "side_2": Color("f0b0e0"), "floor": Color("cf9a7e"), "rock": "castle", "patch": "patch_shag"},
		{"top": Color("3f8f52"), "top_2": Color("5ba857"), "side": Color("7d7aa6"), "side_2": Color("b4b0d6"), "floor": Color("a9a4b8"), "floor_gloss": 0.42, "planks": false, "stars": false, "cobbles": true, "reflection": 0.10, "rock": "trash_can"}],
	2: [
		{},
		{"top": Color("c9803f"), "top_2": Color("dd9a55"), "side": Color("9a5a2c"), "side_2": Color("d08e4e"), "floor": Color("43c0cf"), "floor_gloss": 0.75, "planks": false, "water": true, "reflection": 0.20, "crumb": Color("7d8ca2"), "rock": "boulder", "patch": "patch_sand"},
		{"top": Color("5fa33c"), "top_2": Color("7cb94a"), "side": Color("c9bda6"), "side_2": Color("efe5d0"), "floor": Color("e6d3b0"), "floor_gloss": 0.45, "planks": false, "tiles": true, "reflection": 0.12, "crumb": Color("d9cdb8"), "rock": "planter", "patch": "patch_grass"},
		{"top": Color("f4d793"), "top_2": Color("fbe5b0"), "side": Color("d9a55a"), "side_2": Color("f3cd86"), "floor": Color("c4935a"), "floor_gloss": 0.60, "planks": false, "ripples": true, "reflection": 0.16, "crumb": Color("e8b463"), "rock": "sandcastle", "patch": "patch_towel"}],
	3: [
		{},
		{"top": Color("1f6a70"), "top_2": Color("2a7f80"), "side": Color("a8653a"), "side_2": Color("e2ad6c"), "floor": Color("b4cdf2"), "stars": false, "crumb": Color("f0709a"), "rock": "hatboxes", "patch": "patch_rug"},
		{"top": Color("dfeaf8"), "top_2": Color("f4f9ff"), "side": Color("8fb4dc"), "side_2": Color("e2effc"), "floor": Color("7fbce6"), "stars": false, "reflection": 0.22, "crumb": Color("b97f45"), "rock": "logs", "patch": "patch_snow"},
		{"top": Color("d3e2f6"), "top_2": Color("eef5ff"), "side": Color("7f9fd2"), "side_2": Color("d6e6fa"), "floor": Color("5a9fd8"), "stars": false, "reflection": 0.28, "crumb": Color("7f86a6"), "rock": "snow_rock", "patch": "patch_snow"}],
	4: [
		{},
		{"top": Color("e0ac5e"), "top_2": Color("ecc27a"), "side": Color("b97a3e"), "side_2": Color("e8b468"), "floor": Color("3f9f9c"), "checker": false, "tiles": true, "floor_gloss": 0.70, "reflection": 0.18, "crumb": Color("e0b060"), "rock": "pyramid_gold", "patch": "patch_reed"},
		{"top": Color("3f8a4a"), "top_2": Color("57a552"), "side": Color("7d5534"), "side_2": Color("b98650"), "floor": Color("dcb078"), "checker": false, "planks": true, "floor_gloss": 0.70, "reflection": 0.18, "crumb": Color("e8dcb8"), "rock": "dino_egg", "patch": "patch_moss"},
		{"top": Color("6a4fc0"), "top_2": Color("7d63d2"), "side": Color("4a3a9c"), "side_2": Color("a894f4"), "floor": Color("2f3a8c"), "checker": false, "galaxy": true, "floor_gloss": 0.82, "reflection": 0.26, "crumb": Color("c0aeea"), "rock": "meteor", "patch": "patch_moon"}]}

# A luz muda a cada 6 fases. Esta é a neutra, do estúdio das fotos.
# sun/sky_light/ground_light: cores das luzes; turn: direção do sol; glow: força de lâmpadas e cogumelos
const DAY = [
	{"sun": Color("ffd08c"), "energy": 0.70, "turn": Vector3(-28, -62, 0), "sky_light": Color("9cb8ea"), "ground_light": Color("a07c5c"), "ambient": 0.74, "shadow": Color(0.10, 0.09, 0.22), "glow": 0.0},
	{"sun": Color("fff3e0"), "energy": 0.66, "turn": Vector3(-50, -40, 0), "sky_light": Color("9eb3db"), "ground_light": Color("8c6b61"), "ambient": 0.72, "shadow": Color(0.10, 0.07, 0.16), "glow": 0.0},
	{"sun": Color("ffa95e"), "energy": 0.74, "turn": Vector3(-27, 52, 0), "sky_light": Color("b790c4"), "ground_light": Color("a85a55"), "ambient": 0.66, "shadow": Color(0.16, 0.05, 0.20), "glow": 0.5},
	{"sun": Color("7fa6ff"), "energy": 0.50, "turn": Vector3(-46, 38, 0), "sky_light": Color("5272e8"), "ground_light": Color("4a3f96"), "ambient": 0.66, "shadow": Color(0.03, 0.03, 0.14), "glow": 1.0}]
# Mundo 1: tudo acontece à noite. Quarto da Júlia, casa da Didi, casa da Gaia e as ruas
const NIGHT = [
	{"sun": Color("ffd9a0"), "energy": 0.62, "turn": Vector3(-46, -38, 0), "sky_light": Color("8f8ae0"), "ground_light": Color("a8684a"), "ambient": 0.66, "shadow": Color(0.10, 0.04, 0.18), "glow": 0.75},
	{"sun": Color("ffc9a8"), "energy": 0.60, "turn": Vector3(-46, -38, 0), "sky_light": Color("a08ad8"), "ground_light": Color("a8604a"), "ambient": 0.66, "shadow": Color(0.12, 0.04, 0.16), "glow": 0.75},
	{"sun": Color("ffe0a0"), "energy": 0.54, "turn": Vector3(-42, 40, 0), "sky_light": Color("6f8ae0"), "ground_light": Color("7a5a6a"), "ambient": 0.66, "shadow": Color(0.05, 0.04, 0.18), "glow": 0.9},
	{"sun": Color("c3cdff"), "energy": 0.58, "turn": Vector3(-46, 38, 0), "sky_light": Color("7f90ee"), "ground_light": Color("5f529c"), "ambient": 0.70, "shadow": Color(0.03, 0.03, 0.14), "glow": 1.0}]
# Mundo 2: a manhã inteira na beira do mar, do começo do passeio até a hora do almoço
const SEASIDE = [
	{"sun": Color("ffe2b0"), "energy": 0.72, "turn": Vector3(-34, -52, 0), "sky_light": Color("9fc4ee"), "ground_light": Color("a8855f"), "ambient": 0.76, "shadow": Color(0.10, 0.09, 0.22), "glow": 0.0},
	{"sun": Color("fff0d2"), "energy": 0.68, "turn": Vector3(-42, -44, 0), "sky_light": Color("a2cdf0"), "ground_light": Color("8f9a8c"), "ambient": 0.76, "shadow": Color(0.06, 0.12, 0.24), "glow": 0.0},
	{"sun": Color("fff3e0"), "energy": 0.68, "turn": Vector3(-50, -36, 0), "sky_light": Color("a5c2ea"), "ground_light": Color("9a8468"), "ambient": 0.74, "shadow": Color(0.10, 0.09, 0.20), "glow": 0.0},
	{"sun": Color("ffe9b8"), "energy": 0.72, "turn": Vector3(-46, 40, 0), "sky_light": Color("a8c6ee"), "ground_light": Color("b08a58"), "ambient": 0.74, "shadow": Color(0.14, 0.08, 0.18), "glow": 0.0}]
# Mundo 3: a noite do show. Lá dentro, as luzes do circo; lá fora, a neve e o luar
const SHOWTIME = [
	{"sun": Color("ffe3b4"), "energy": 0.68, "turn": Vector3(-46, -40, 0), "sky_light": Color("a9a6e6"), "ground_light": Color("b0705a"), "ambient": 0.70, "shadow": Color(0.12, 0.05, 0.18), "glow": 0.8},
	{"sun": Color("ffd6a0"), "energy": 0.64, "turn": Vector3(-46, -40, 0), "sky_light": Color("a4a0de"), "ground_light": Color("a8705c"), "ambient": 0.70, "shadow": Color(0.10, 0.05, 0.18), "glow": 0.85},
	{"sun": Color("ffd9b8"), "energy": 0.58, "turn": Vector3(-36, 44, 0), "sky_light": Color("93a4ea"), "ground_light": Color("7a78b4"), "ambient": 0.70, "shadow": Color(0.06, 0.06, 0.20), "glow": 0.95},
	{"sun": Color("d3dcff"), "energy": 0.60, "turn": Vector3(-46, 38, 0), "sky_light": Color("8b9cf0"), "ground_light": Color("6a66ae"), "ambient": 0.70, "shadow": Color(0.04, 0.05, 0.18), "glow": 1.0}]
# Mundo 4: a noite no museu. Cada sala tem a sua luz, e a do espaço é quase só a das estrelas
const MUSEUM = [
	{"sun": Color("ffe6bc"), "energy": 0.66, "turn": Vector3(-46, -40, 0), "sky_light": Color("a4aeea"), "ground_light": Color("a08072"), "ambient": 0.70, "shadow": Color(0.08, 0.06, 0.20), "glow": 0.8},
	{"sun": Color("ffd79c"), "energy": 0.68, "turn": Vector3(-46, -40, 0), "sky_light": Color("b0a4d4"), "ground_light": Color("b07c50"), "ambient": 0.70, "shadow": Color(0.14, 0.07, 0.14), "glow": 0.85},
	{"sun": Color("ffe8b4"), "energy": 0.62, "turn": Vector3(-42, 42, 0), "sky_light": Color("92bcc4"), "ground_light": Color("8a7850"), "ambient": 0.70, "shadow": Color(0.05, 0.09, 0.14), "glow": 0.85},
	{"sun": Color("dcd6ff"), "energy": 0.62, "turn": Vector3(-46, 38, 0), "sky_light": Color("9a96f4"), "ground_light": Color("6a5cb4"), "ambient": 0.74, "shadow": Color(0.04, 0.03, 0.18), "glow": 1.0}]
const SKIES = {
	1: [Color("2a1f4f"), Color("33203f"), Color("1f2850"), Color("1b2450")],
	2: [Color("9edcf0"), Color("8fd8ee"), Color("9ad8f2"), Color("a6def2")],
	3: [Color("4a1a2a"), Color("1f3a48"), Color("2b3a78"), Color("1f2b62")],
	4: [Color("26305e"), Color("4a3040"), Color("20403c"), Color("1a1a4c")],
}
# Cores que ligam as duas pontas de cada túnel (a terceira precisa contrastar com o chão do mundo).
# No Mundo 3 os túneis são as cartolas da mágica, e a cor fica na fita
const PAIR_COLORS = {
	3: [Color("ff5d5d"), Color("3fc1ff"), Color("ffd13d"), Color("6fe06a"), Color("ffffff"), Color("ff9340"), Color("b45cff")],
	4: [Color("ff4f5e"), Color("4fc4ff"), Color("ffd13d"), Color("3fcf5a"), Color("ffffff"), Color("ff9a3c"), Color("ff86d0")],
}
# Peças que mexem com o vento ou brilham: [brilho, balanço, pano]
const SPECIAL = {
	"grass": [0.0, 0.16, 0.0], "grass_frozen": [0.0, 0.12, 0.0], "fern": [0.0, 0.18, 0.0], "flower": [0.0, 0.10, 0.0], "flower_winter": [0.0, 0.10, 0.0],
	"palm": [0.0, 0.025, 0.0], "tree": [0.0, 0.014, 0.0], "tree_snow": [0.0, 0.014, 0.0], "crystal_blue": [0.55, 0.0, 0.0], "crystal_pink": [0.45, 0.0, 0.0]}

var stop_motion = true
var last_level
var mood
# Nas fases as peças aparecem pequenas: usa as malhas leves, para poupar o celular
var low_detail = false
# Lugar da história (índice de PLACES[mundo]); set_mood é quem troca
var place = 0
# Contorno escuro nos personagens
var outlined = true
var _meshes = {}
var _materials = {}
var _halos = {}
var _scene_materials = []
var _halo_mesh
var _glow_texture


func _init():
	set_mood(1, 1)


func _ready():
	stop_motion = DataService.game_data.get("stop_motion", true)


# Liga ou desliga a animação quadro a quadro, inclusive no que já está na tela
func set_stop_motion(value):
	stop_motion = value
	DataService.game_data["stop_motion"] = value
	DataService._save_game_data()
	for m in _materials.values():
		m.set_shader_param("stop_motion", 1.0 if value else 0.0)


# Tempo das animações: contínuo ou travado em 12 poses por segundo
func pose_time(time):
	return floor(time * 12.0) / 12.0 if stop_motion else time


# Avança a montagem da fase em tudo o que está em cena; sem valor, mostra tudo pronto
func set_assemble(time = 100.0):
	for m in _materials.values() + _halos.values() + _scene_materials:
		m.set_shader_param("assemble", time)


# As cores e as peças do lugar onde a fase acontece
func look(stage):
	var s = STAGES[stage].duplicate()
	if PLACES.has(stage):
		for key in PLACES[stage][place]:
			s[key] = PLACES[stage][place][key]
	return s


# Mundos que já contam uma história, com um lugar a cada 6 fases
func has_places(stage):
	return PLACES.has(stage)


# Luz neutra, para fotografar cartões e figurinhas
const STUDIO = 0


# Troca a luz do mundo inteiro. "time": o lugar da história, de 0 a 3. O mundo STUDIO é a luz branca das fotos
func set_mood(stage, time):
	place = time if PLACES.has(stage) else 0
	mood = {1: NIGHT, 2: SEASIDE, 3: SHOWTIME, 4: MUSEUM}.get(stage, DAY)[time].duplicate()
	mood["sky"] = SKIES[stage][time] if SKIES.has(stage) else Color.white
	_materials.clear()
	_halos.clear()
	_scene_materials.clear()
	return mood


func _apply_mood(m):
	m.set_shader_param("sky_light", _as_light(mood["sky_light"]))
	m.set_shader_param("ground_light", _as_light(mood["ground_light"]))
	m.set_shader_param("ambient", mood["ambient"])


# As luzes do clima já estão em valores lineares; o "hint_color" espera sRGB
func _as_light(color):
	return Color(pow(color.r, 1.0 / 2.2), pow(color.g, 1.0 / 2.2), pow(color.b, 1.0 / 2.2))


func has_part(model, part):
	mesh(model)
	return _meshes.has(model + "/" + part)


# Material certo para cada parte: o que brilha e o que balança
func model_material(model, part = "Mesh"):
	if part == "Flame":
		return material(Color.white, 0.2, 0.0, 1.1)
	if part == "Glow":
		return material(Color.white, 0.6, 0.0, 0.12 + 0.95 * mood["glow"])
	if model in ["footprint", "sleep"]:
		return material(Color.white, 0.5, 0.0, 0.32)
	if part == "Cloth":
		return material(Color.white, 0.3, 0.0, 0.0, 0.0, 0.09)
	if SPECIAL.has(model):
		var s = SPECIAL[model]
		return material(Color.white, 0.35, 0.0, s[0] * mood["glow"], s[1], s[2])
	if model in ["clown_nose", "sticker"]:
		return material(Color.white, 0.8)
	if model == "wheelprint":
		return material(Color.white, 0.9, 0.0, 0.35)
	if model in ["puddle", "oasis", "tide_pool"]:
		return material(Color.white, 0.9)
	return material()


# Personagens: digitais mais suaves, para não disputarem com o rosto
func character_material():
	var m = material(Color.white, 0.5, 0.0, 0.0, 0.0, 0.0, 1.0)
	m.set_shader_param("detail_strength", 0.24)
	return m


# Personagens com o contorno escuro do desenho original
func inked_material():
	if not _materials.has("inked"):
		var ink = ShaderMaterial.new()
		ink.shader = OUTLINE_SHADER
		_materials["inked"] = character_material().duplicate()
		if outlined:
			_materials["inked"].next_pass = ink
	return _materials["inked"]


func halo_mesh():
	if not _halo_mesh:
		_halo_mesh = PlaneMesh.new()
		_halo_mesh.size = Vector2.ONE
	return _halo_mesh


func halo_material(color, strength):
	var key = [color, strength]
	if not _halos.has(key):
		var m = ShaderMaterial.new()
		m.shader = HALO_SHADER
		m.set_shader_param("color", color)
		m.set_shader_param("strength", strength)
		_halos[key] = m
	return _halos[key]


func glow_texture():
	if not _glow_texture:
		var gradient = Gradient.new()
		gradient.set_color(0, Color.white)
		gradient.set_color(1, Color(0, 0, 0, 1))
		gradient.add_point(0.18, Color(0.85, 0.85, 0.85))
		gradient.add_point(0.4, Color(0.18, 0.18, 0.18))
		_glow_texture = GradientTexture2D.new()
		_glow_texture.gradient = gradient
		_glow_texture.fill = GradientTexture2D.FILL_RADIAL
		_glow_texture.fill_from = Vector2(0.5, 0.5)
		_glow_texture.fill_to = Vector2(1.0, 0.5)
	return _glow_texture


func mesh(model, part = "Mesh"):
	var key = model + "/" + part
	if not _meshes.has(key) and not _meshes.has(model + "/loaded"):
		_meshes[model + "/loaded"] = true
		var scene = load("res://models/" + model + ".glb").instance()
		for child in scene.get_children():
			_meshes[model + "/" + child.name] = child.mesh
		scene.free()
	if low_detail and _meshes.has(key + "Low"):
		return _meshes[key + "Low"]
	return _meshes.get(key)


func material(tint = Color.white, gloss = 0.35, raw = 0.0, glow = 0.0, sway = 0.0, flutter = 0.0, boil = 0.0):
	var key = [tint.to_html(), gloss, raw, glow, sway, flutter, boil]
	if not _materials.has(key):
		var m = ShaderMaterial.new()
		m.shader = CLAY_SHADER
		m.set_shader_param("detail", DETAIL)
		m.set_shader_param("tint", tint)
		m.set_shader_param("gloss", gloss)
		m.set_shader_param("raw", raw)
		m.set_shader_param("glow", glow)
		m.set_shader_param("sway", sway)
		m.set_shader_param("flutter", flutter)
		m.set_shader_param("boil", boil)
		m.set_shader_param("stop_motion", 1.0 if stop_motion else 0.0)
		_apply_mood(m)
		_materials[key] = m
	return _materials[key]


func piece(model, position = Vector3(), rotation_y = 0.0, scale = 1.0, part = "Mesh", clay = null):
	var instance = MeshInstance.new()
	instance.mesh = mesh(model, part)
	instance.material_override = clay if clay else material()
	instance.translation = position
	instance.rotation.y = rotation_y
	instance.scale = Vector3.ONE * scale
	return instance


# changes: cores e desenhos trocados só neste pedaço de chão, como o mar atrás da praia
func terrain_material(stage, raw = 0.0, changes = {}):
	var s = look(stage)
	for key in changes:
		s[key] = changes[key]
	var m = ShaderMaterial.new()
	m.shader = TERRAIN_SHADER
	m.set_shader_param("detail", DETAIL)
	m.set_shader_param("top_color", s["top"])
	m.set_shader_param("top_color_2", s["top_2"])
	m.set_shader_param("side_color", s["side"])
	m.set_shader_param("side_color_2", s["side_2"])
	m.set_shader_param("floor_color", s["floor"])
	m.set_shader_param("floor_gloss", s["floor_gloss"])
	m.set_shader_param("bricks", 1.0 if s["bricks"] else 0.0)
	m.set_shader_param("planks", 1.0 if s.get("planks", false) else 0.0)
	m.set_shader_param("cobbles", 1.0 if s.get("cobbles", false) else 0.0)
	m.set_shader_param("stars", 1.0 if s.get("stars", false) else 0.0)
	m.set_shader_param("water", 1.0 if s.get("water", false) else 0.0)
	m.set_shader_param("tiles", 1.0 if s.get("tiles", false) else 0.0)
	m.set_shader_param("ripples", 1.0 if s.get("ripples", false) else 0.0)
	m.set_shader_param("checker", 1.0 if s.get("checker", false) else 0.0)
	m.set_shader_param("galaxy", 1.0 if s.get("galaxy", false) else 0.0)
	m.set_shader_param("ice", 1.0 if s.get("ice", false) else 0.0)
	m.set_shader_param("raw", raw)
	m.set_shader_param("thumbs", 0.0 if s.get("stars", false) else 0.6)
	_apply_mood(m)
	_scene_materials.append(m)
	return m


func reflection_material(stage):
	var m = ShaderMaterial.new()
	m.shader = REFLECTION_SHADER
	m.set_shader_param("opacity", look(stage)["reflection"])
	m.set_shader_param("floor_color", look(stage)["floor"])
	return m


# rim: cor da borda, igual nas duas pontas do túnel
func hole(stage, position, rim, raw = 0.0):
	var root = Spatial.new()
	root.translation = position
	var hat = stage == 3
	root.add_child(piece("hole_hat" if hat else "hole", Vector3(), 0.0, 1.0, "Band" if hat else "Mesh", material(rim, 0.45, raw, 0.30 * mood["glow"])))
	if hat:
		root.add_child(piece("hole_hat"))
	var bottom = MeshInstance.new()
	var plane = PlaneMesh.new()
	plane.size = Vector2(0.84, 0.84)
	bottom.mesh = plane
	bottom.translation.y = 0.012
	var m = ShaderMaterial.new()
	m.shader = HOLE_SHADER
	m.set_shader_param("color", STAGES[stage]["hole"].linear_interpolate(rim, 0.35).linear_interpolate(Color(0.05, 0.05, 0.12), 0.25))
	bottom.material_override = m
	_scene_materials.append(m)
	bottom.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	root.add_child(bottom)
	return root


# Iluminação de estúdio usada em todas as cenas 3D
func lights(shadow_distance = 40.0):
	var root = Spatial.new()
	var sun = DirectionalLight.new()
	sun.rotation_degrees = mood["turn"]
	sun.light_color = mood["sun"]
	sun.light_energy = mood["energy"]
	sun.shadow_enabled = true
	sun.shadow_color = mood["shadow"]
	sun.shadow_bias = 0.1
	sun.directional_shadow_normal_bias = 1.2
	sun.directional_shadow_mode = DirectionalLight.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = shadow_distance
	root.add_child(sun)
	var env = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = mood["sky"]
	root.add_child(env)
	return root
