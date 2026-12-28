extends Spatial
# Representação 3D em massinha de uma fase. A fase 2D original continua existindo (invisível)
# e mandando nas regras; aqui só espelhamos as posições dela.


const Terrain = preload("res://scripts/clay/Terrain.gd")
const Julia3D = preload("res://scripts/clay/Julia3D.gd")
const Dog3D = preload("res://scripts/clay/Dog3D.gd")
const Rabbit3D = preload("res://scripts/clay/Rabbit3D.gd")
const Robot3D = preload("res://scripts/clay/Robot3D.gd")
const Scenery = preload("res://scripts/clay/Scenery.gd")
const Ambience = preload("res://scripts/clay/Ambience.gd")
const TRAIL_SHADER = preload("res://shaders/clay_trail.shader")
const TRAIL_PIECES = 110
const TRAIL_LIFE = 2.6
# Sulco e beirada do rastro, conforme o chão de cada mundo
const TRAIL_COLORS = {
	1: [Color(0.80, 0.76, 1.0, 0.42), Color(1.0, 0.97, 0.80, 0.70)], 2: [Color(0.80, 0.95, 1.0, 0.34), Color(1.0, 1.0, 1.0, 0.62)],
	3: [Color(0.62, 0.80, 0.98, 0.40), Color(1.0, 1.0, 1.0, 0.85)], 4: [Color(0.62, 0.72, 0.98, 0.34), Color(1.0, 0.98, 0.86, 0.72)]}
# Cor dos farelos de cada pedra. Nos outros mundos ela muda com o lugar (ClayKit.look)
const CRUMBS = {1: Color("ffd23c")}
# A fase em que quem foge fica encurralado
const LAST_CHASE = 24
const PITCH = 57.0
const FOV = 18.0
const MARGIN = 9
# Tela de celular bem larga: os enfeites são sorteados para ela, e as mais estreitas veem menos bordas
const WIDE = 2.22

var julia
var camera = Camera.new()
var shake = Vector2()

var _level
var _player
var _stage
var _tile_size
var _size
var _bounds
var _camera_rest = Vector3()
var _movables = []
var _arrows = []
var _wheels = []
var _was_moving = false
var _cells = {}
var _occupied = []
var _end_cell
var _treat
# Na perseguição, quem espera na chegada é o bandido (no Mundo 2, o cachorro com a bota; no 3, o coelho com a cenoura; no 4, o robô do museu).
# Ele pula para o platô quando a Júlia chega perto
var _bandit
# O cachorro, o coelho ou o robô: as poses têm os mesmos nomes
var _dog
var _refuge
var _dodge = 0.0
var _escape = 0.0
var _treasure
var _treasure_age = 0.0
var _treasure_taken = false
var _scenery
var _ambience
var _playing = true
var _trail
var _trail_ages = []
var _trail_next = 0
var _trail_from
var _crumbs
var _assemble = 100.0
var _dry_cells = {}
var _time = 0.0


func build(level, stage, tile_size, treasure = null):
	_level = level
	_stage = stage
	_tile_size = float(tile_size)
	_player = level.get_node("Player")
	ClayKit.low_detail = true
	# O clima avança a cada 6 fases: manhã, tarde, pôr do sol e noite
	var mood = ClayKit.set_mood(stage, int((GlobalService.current_level_index - 1) / 6))
	add_child(ClayKit.lights(100.0))
	_scenery = Scenery.new(stage, mood)
	add_child(_scenery)
	_build_terrain()
	_build_decoration()
	_build_objects()
	_build_goal()
	if treasure:
		_build_treasure(treasure)
	_camera_rest = _camera_position(WIDE)
	_scenery.prepare(_cells, _size, _occupied)
	_scenery.decorate(stage * 100 + GlobalService.current_level_index, funcref(self, "_is_visible"))
	_scenery.flush()
	_build_ambience(stage, mood)

	_build_trail()
	_build_crumbs()

	julia = Julia3D.new()
	julia.lean = -0.30
	julia.glass_view = deg2rad(PITCH)
	julia.scale = Vector3.ONE * 1.42
	add_child(julia)
	if ClayKit.look(stage)["reflection"] > 0.0:
		julia.add_reflection(ClayKit.reflection_material(stage))
	camera.fov = FOV
	camera.near = 5.0
	camera.far = 120.0
	camera.rotation_degrees.x = -PITCH
	add_child(camera)
	camera.current = true
	_frame_camera()
	get_viewport().connect("size_changed", self, "_frame_camera")
	# A maquete se monta ao abrir, mas não ao repetir a mesma fase
	var name = [stage, GlobalService.current_level_index]
	if ClayKit.last_level != name:
		_assemble = 0.0
		ClayKit.set_assemble(0.0)
	ClayKit.last_level = name
	sync_scene(0.0)


func _to_world(position):
	return Vector3(position.x / _tile_size + 0.5, 0, position.y / _tile_size + 0.5)


func _region(tilemap, id):
	var region = tilemap.tile_set.tile_get_region(id)
	return Vector2(round(region.position.x / _tile_size), round(region.position.y / _tile_size))


func _build_terrain():
	var base = _level.get_node("TileMapBase")
	var gameplay = _level.get_node("TileMapGameplay")
	_size = gameplay.get_used_rect().end
	var cells = _cells
	var first = true
	for y in range(_size.y):
		for x in range(_size.x):
			var cell = Vector2(x, y)
			# No tileset, as linhas 2 a 4 e as colunas 6 e 7 desenham o platô
			var region = _region(base, base.get_cell(x, y))
			cells[cell] = region.y >= 2 or region.x >= 6
			if cells[cell]:
				continue
			var id = gameplay.get_cell(x, y)
			# Em algumas fases o chão comum ficou sem tile no mapa de regras
			var tile = "Floor" if id == TileMap.INVALID_CELL else gameplay.tile_set.tile_get_name(id)
			if tile == "Wall":
				continue
			if first:
				_bounds = Rect2(cell, Vector2.ONE)
				first = false
			else:
				_bounds = _bounds.merge(Rect2(cell, Vector2.ONE))
			var center = Vector3(x + 0.5, 0, y + 0.5)
			match tile:
				"Start":
					_scenery.put("pad_start", center)
				"End":
					_scenery.put("pad_end", center)
					_end_cell = cell
				"Hole":
					add_child(ClayKit.hole(_stage, center, _pair_color(cell)))
				"DryFloor":
					_dry_cells[cell] = true
					_scenery.put(ClayKit.look(_stage)["patch"], center, (int(x * 7 + y * 3) % 4) * PI / 2)
	var terrain = Terrain.new()
	terrain.build(cells, _size, MARGIN, ClayKit.terrain_material(_stage))
	add_child(terrain)


func _ground(cell):
	var base = _level.get_node("TileMapBase")
	var region = _region(base, base.get_cellv(cell))
	return Terrain.HEIGHT if region.y >= 2 or region.x >= 6 else 0.0


# Pegadas no chão, na última casa antes da chegada: o bandido, ou o cachorro, passou por ali.
# No Mundo 2 elas só existem onde alguém já viu a bota sumir, e na água não ficam marcas. No 3, só do lado de fora:
# as sapatilhas no pátio e o coelho no lago. No 4, o rastro brilhante do robô nas duas últimas salas
func _build_footprints():
	if not ClayKit.has_places(_stage) or (_stage != 1 and ClayKit.place < 2):
		return
	var model = {1: "footprint", 2: "pawprint", 3: "bunnyprint" if is_chase() else "slipperprint", 4: "wheelprint"}[_stage]
	for step in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		if _cells.get(_end_cell - step, true) or _tile_name(_end_cell - step) == "Wall":
			continue
		var side = Vector2(-step.y, step.x)
		for i in range(4):
			var at = _end_cell + Vector2(0.5, 0.5) - step * (1.45 - 0.48 * i) + side * ((0.17 if i % 2 else -0.17) if _stage != 4 else 0.0)
			if i < 3:
				_scenery.put(model, Vector3(at.x, 0.005 if _stage == 1 else 0.02, at.y), atan2(step.x, step.y), 0.62 if _stage == 1 else 0.85, "Mesh", ClayKit.model_material(model))


func _place(model, cell, scale = 1.0, spin = true, clay = null):
	var h = abs(sin(cell.x * 12.9898 + cell.y * 78.233) * 43758.5453)
	h -= floor(h)
	var angle = h * TAU if spin else (h - 0.5) * 0.5
	_occupied.append(cell)
	_scenery.put(model, Vector3(cell.x + 0.5, _ground(cell), cell.y + 0.5), angle, scale * (0.94 + 0.12 * h), "Mesh", clay)


func _build_decoration():
	var stage = ClayKit.look(_stage)
	# Uma das fases não tem o mapa de decoração
	var tilemap = _level.get_node_or_null("TileMapDecoration")
	for cell in tilemap.get_used_cells() if tilemap else []:
		var region = _region(tilemap, tilemap.get_cellv(cell))
		if ClayKit.has_places(_stage) and region.y in [4.0, 6.0]:
			# As árvores do desenho original: no chão são obstáculos, em cima do platô só enfeite
			if _ground(cell + Vector2.DOWN) == 0.0:
				_place(stage["rock"], cell + Vector2.DOWN)
			continue
		match region:
			Vector2(0, 7):
				# Nos mundos com história esta peça é sempre obstáculo: em cima do platô ela confundiria
				if ClayKit.has_places(_stage) and _ground(cell) > 0.0:
					continue
				_place(stage["rock"] + ("_2" if int(cell.x * 5 + cell.y * 3) % 7 < 3 else ""), cell)
			Vector2(1, 7):
				if stage["pebble"] != "":
					_place(stage["pebble"], cell, 1.0, true, null)
			Vector2(6, 6):
				_place("tree", cell + Vector2.DOWN)
			Vector2(5, 4), Vector2(7, 4):
				_place("tree_snow", cell + Vector2.DOWN, 0.85)
			Vector2(6, 4):
				_place("tree_snow", cell + Vector2.DOWN, 1.1)
			Vector2(7, 6):
				_place("moai", cell + Vector2.DOWN, 1.0, false)
	# Nos mundos com história quem enfeita é só o sorteio de Scenery
	if ClayKit.has_places(_stage) or not _level.has_node("Decoration"):
		return
	for decoration in _level.get_node("Decoration").get_children():
		var cell = (decoration.position / _tile_size).round()
		var model = {
			"FrozenGrass": "grass_frozen", "WinterFlower": "flower_winter", "Flower": "flower",
			"Grass": "grass", "Crystal": "crystal_blue"}[decoration.filename.get_file().get_basename()]
		_place(model, cell, 1.0, model == "crystal_blue")


# Buracos ligados entre si têm a mesma cor de borda
func _pair_color(cell):
	var holes = _level.get_node("Holes")
	var group = {}
	var next_group = 0
	for hole in holes.get_children():
		var pair = holes.get_node(hole.pair_hole_name)
		if not group.has(hole) and not group.has(pair):
			group[hole] = next_group
			next_group += 1
		var number = group[hole] if group.has(hole) else group[pair]
		group[hole] = number
		group[pair] = number
	for hole in group:
		if (hole.position / _tile_size).round() == cell:
			var colors = ClayKit.PAIR_COLORS[_stage]
			return colors[group[hole] % colors.size()]
	return ClayKit.look(_stage)["side_2"]


func _build_objects():
	var model = ClayKit.look(_stage)["cube"]
	if _level.has_node("MovableObjects"):
		for object in _level.get_node("MovableObjects").get_children():
			var cube = ClayKit.piece(model, Vector3(), 0.0, 1.0, "Mesh", ClayKit.model_material(model))
			if ClayKit.has_part(model, "Glow"):
				cube.add_child(ClayKit.piece(model, Vector3(), 0.0, 1.0, "Glow", ClayKit.model_material(model, "Glow")))
			add_child(cube)
			_movables.append([object, cube])
	if _level.has_node("Winds"):
		for wind in _level.get_node("Winds").get_children():
			var root = Spatial.new()
			root.translation = _to_world(wind.position)
			root.rotation.y = -wind.direction.angle()
			# Cata-vento (no museu, um ventilador) deitado, com a seta na frente: a Júlia passa por cima
			var wheel = ClayKit.piece("fan" if _stage == 4 else "pinwheel", Vector3(-0.12, 0, 0), 0.0, 1.1)
			root.add_child(wheel)
			var arrow = ClayKit.piece("fan" if _stage == 4 else "pinwheel", Vector3(), 0.0, 1.35 if _stage != 4 else 1.1, "Arrow")
			root.add_child(arrow)
			_wheels.append(wheel)
			_arrows.append(arrow)
			add_child(root)


func is_chase():
	return ClayKit.has_places(_stage) and ClayKit.place == 3


# O bandido fica na chegada até a Júlia encostar, e o esconderijo dele é o platô livre mais perto
func _build_bandit():
	_treat.visible = false
	if _stage != 1:
		_dog = {2: Dog3D, 3: Rabbit3D, 4: Robot3D}[_stage].new()
		_dog.hold({2: "boot", 3: "carrot", 4: "duster"}[_stage])
		_bandit = _dog
	else:
		_bandit = Julia3D.new("bandit")
		_bandit.lean = -0.40
	_bandit.scale = Vector3.ONE * 1.5
	_bandit.translation = _to_world(_end_cell * _tile_size)
	add_child(_bandit)
	# Clarão: destaca quem foge do chão em volta
	var halo = MeshInstance.new()
	halo.mesh = ClayKit.halo_mesh()
	halo.material_override = ClayKit.halo_material(Color("fff0a0"), 1.3)
	halo.scale = Vector3.ONE * 2.4
	halo.translation.y = 0.03
	_bandit.add_child(halo)
	for step in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		if _cells.get(_end_cell + step, true) and not _end_cell + step in _occupied:
			_refuge = Vector3(_end_cell.x + step.x + 0.5, Terrain.HEIGHT, _end_cell.y + step.y + 0.5)
			_occupied.append(_end_cell + step)
			return
	_refuge = _bandit.translation + Vector3(0, 2.0, 0)


func _animate_bandit(delta, now):
	if not _bandit:
		return
	var home = _to_world(_end_cell * _tile_size)
	var away = _refuge - home
	away.y = 0.0
	if _escape > 0.0:
		_flee(delta, away.normalized())
		return
	var near = julia.translation.distance_to(home) < 2.3
	_dodge = move_toward(_dodge, 1.0 if near else 0.0, delta / 0.24)
	var t = _dodge if near else smoothstep(0.0, 1.0, _dodge)
	_bandit.translation = home.linear_interpolate(_refuge, t) + Vector3(0, 0.9 * sin(t * PI), 0)
	var to_julia = julia.translation - home
	if _dog:
		# Sentado com a bota na boca, de olho na Júlia. Quando ela chega perto, levanta de um pulo
		_dog.pose = Dog3D.Pose.STAND if near or _dodge > 0.0 else Dog3D.Pose.SIT
		_dog.facing = clamp(atan2(to_julia.x, max(to_julia.z, 0.5)), -0.8, 0.8)
		_dog.look = Vector2(0.18 * sin(now * 2.0), -0.35)
		return
	if near:
		_bandit.mood = ["Eyes", "BrowsUp", "Ooh"]
		_bandit.idle_facing = 0.0
	else:
		# Espia a Júlia, com um sorriso de quem acha que vai escapar
		_bandit.mood = ["Eyes", "Brows", "Smile"]
		_bandit.idle_facing = clamp(atan2(to_julia.x, max(to_julia.z, 0.5)), -0.4, 0.4) + 0.12 * sin(now * 2.0)


# Sai correndo pelo platô, de costas para a Júlia, até sumir. Na última fase não há mais para onde correr
func _flee(delta, direction):
	if _dog:
		_escape += delta
		if GlobalService.current_level_index == LAST_CHASE:
			_dog.pose = Dog3D.Pose.SIT
			_dog.facing = 0.0
			_dog.look = Vector2(0.45 * sin(_time * 7.0) * max(0.0, 1.0 - _escape * 0.4), -0.35)
			return
		_dog.pose = Dog3D.Pose.RUN
		_dog.facing = atan2(direction.x, direction.z)
		_dog.look = Vector2()
		_dog.translation = _refuge + direction * _escape * 5.0
		_dog.scale = Vector3.ONE * 1.5 * clamp(2.2 - _escape, 0.001, 1.0)
		_dog.visible = _escape < 2.1
		return
	if GlobalService.current_level_index == LAST_CHASE:
		_bandit.pose = Julia3D.Pose.SAD
		_bandit.mood = ["Eyes", "BrowsSad", "Ooh"]
		_bandit.idle_facing = 0.35 * sin(_time * 9.0) * max(0.0, 1.0 - _escape * 0.4)
		_escape += delta
		return
	_escape += delta
	_bandit.pose = Julia3D.Pose.HOP
	_bandit.facing = atan2(direction.x, direction.z)
	_bandit.translation = _refuge + direction * _escape * 4.2 + Vector3(0, abs(sin(_escape * 9.0)) * 0.22, 0)
	_bandit.scale = Vector3.ONE * 1.5 * clamp(2.2 - _escape, 0.001, 1.0)
	_bandit.visible = _escape < 2.1


# Na chegada, um soninho (ou a lupa, do Mundo 2 em diante) espera a Júlia e uma bandeirinha marca o lugar de longe
func _build_goal():
	_treat = Spatial.new()
	_treat.translation = Vector3(_end_cell.x + 0.5, 0, _end_cell.y + 0.5)
	if _stage != 1:
		var glass = ClayKit.piece("magnifier", Vector3(-0.12, 0.10, 0), 0.0, 0.78, "Mesh", ClayKit.material(Color.white, 0.6))
		_treat.add_child(glass)
	else:
		_treat.add_child(ClayKit.piece("sleep", Vector3(), 0.0, 1.15, "Mesh", ClayKit.model_material("sleep")))
	add_child(_treat)
	_build_footprints()
	if is_chase():
		_build_bandit()
	# De preferência onde a bandeira não esconda o tabuleiro
	_scenery.prepare(_cells, _size, _occupied)
	var spots = [Vector2.UP, Vector2.LEFT, Vector2.RIGHT, Vector2(-1, 1), Vector2(1, 1), Vector2(-1, 2), Vector2(1, 2), Vector2(-1, 0), Vector2(1, 0), Vector2.DOWN]
	var flag = {2: "flag_sea", 3: "flag_circus", 4: "flag_museum"}.get(_stage, "flag")
	for i in range(spots.size()):
		var foot = _end_cell + spots[i] + Vector2(0.5, 0.5) - spots[i] * 0.08
		if _scenery.fits(flag, foot, 1.0, i < 7):
			_occupied.append(_end_cell + spots[i])
			_scenery.put(flag, Vector3(foot.x, Terrain.HEIGHT, foot.y))
			_scenery.put(flag, Vector3(foot.x + 0.03, Terrain.HEIGHT + 1.02, foot.y), 0.0, 1.0, "Cloth")
			return


# Peça escondida: flutua e balança de frente para a câmera, sobre um brilho no chão
func _build_treasure(item):
	_treasure = Spatial.new()
	_treasure.translation = Vector3(item["cell"].x + 0.5, 0, item["cell"].y + 0.5)
	var model = item.get("model", item["id"])
	var piece = ClayKit.piece(model, Vector3(), 0.0, 1.0, "Mesh", ClayKit.character_material())
	var box = piece.mesh.get_aabb()
	var size = 1.2 / max(box.size.x, max(box.size.y, box.size.z))
	piece.scale = Vector3.ONE * size
	piece.translation = -(box.position + box.size / 2.0) * size
	var spinner = Spatial.new()
	spinner.add_child(piece)
	if ClayKit.has_part(model, "Glow"):
		piece.add_child(ClayKit.piece(model, Vector3(), 0.0, 1.0, "Glow", ClayKit.model_material(model, "Glow")))
	_treasure.add_child(spinner)
	var halo = MeshInstance.new()
	halo.mesh = ClayKit.halo_mesh()
	halo.material_override = ClayKit.halo_material(Color("fff0a0"), 1.6)
	halo.scale = Vector3.ONE * 2.6
	halo.translation.y = 0.03
	_treasure.add_child(halo)
	add_child(_treasure)


func take_treasure():
	_treasure_taken = true
	_treasure_age = 0.0


func _animate_treasure(delta, now):
	if not _treasure:
		return
	var spinner = _treasure.get_child(0)
	spinner.rotation = Vector3(-0.75, 0.55 * sin(now * 1.7), 0.12 * sin(now * 2.3))
	spinner.translation.y = 0.75 + 0.10 * sin(now * 2.2)
	if _treasure_taken:
		# Salta para cima da Júlia e some
		_treasure_age += delta
		var t = clamp(_treasure_age / 0.45, 0.0, 1.0)
		spinner.translation.y += 1.6 * t
		spinner.scale = Vector3.ONE * max(0.001, 1.0 + 0.4 * sin(t * PI) - t * t)
		_treasure.get_child(1).visible = false
		if t >= 1.0:
			_treasure.queue_free()
			_treasure = null


func _build_trail():
	var multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.color_format = MultiMesh.COLOR_FLOAT
	multimesh.mesh = PlaneMesh.new()
	multimesh.mesh.size = Vector2.ONE
	multimesh.instance_count = TRAIL_PIECES
	for i in range(TRAIL_PIECES):
		multimesh.set_instance_transform(i, Transform(Basis().scaled(Vector3.ZERO), Vector3()))
		multimesh.set_instance_color(i, Color(1, 1, 1, 0))
		_trail_ages.append(TRAIL_LIFE)
	_trail = MultiMeshInstance.new()
	_trail.multimesh = multimesh
	_trail.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	_trail.set_custom_aabb(AABB(Vector3(-2, -1, -2), Vector3(_size.x + 4, 2, _size.y + 4)))
	var material = ShaderMaterial.new()
	material.shader = TRAIL_SHADER
	# Desenhado antes do reflexo e das bordas dos buracos
	material.render_priority = -1
	var dim = 1.0 - 0.45 * float(ClayKit.mood["energy"] < 0.55 and _stage != 3)
	for i in range(2):
		var color = TRAIL_COLORS[_stage][i]
		material.set_shader_param(["color", "edge"][i], Color(color.r * dim, color.g * dim, lerp(color.b, color.b * dim, 0.5), color.a))
	_trail.material_override = material
	add_child(_trail)


# Risca o chão entre a última posição e a atual, e apaga aos poucos o que ficou para trás
func _update_trail(delta, sliding):
	var here = julia.translation
	if not sliding:
		_trail_from = null
	elif _trail_from == null or _trail_from.distance_to(here) > 1.0:
		_trail_from = here
	elif _trail_from.distance_to(here) > 0.18:
		var step = here - _trail_from
		var basis = Basis(Vector3.UP, atan2(-step.z, step.x)) * Basis().scaled(Vector3(step.length() + 0.004, 1, 0.62))
		_trail.multimesh.set_instance_transform(_trail_next, Transform(basis, _trail_from + step / 2.0 + Vector3(0, 0.016, 0)))
		_trail_ages[_trail_next] = 0.0
		_trail_next = (_trail_next + 1) % TRAIL_PIECES
		_trail_from = here
	for i in range(TRAIL_PIECES):
		if _trail_ages[i] < TRAIL_LIFE:
			_trail_ages[i] += delta
			_trail.multimesh.set_instance_color(i, Color(1, 1, 1, clamp(1.0 - _trail_ages[i] / TRAIL_LIFE, 0.0, 1.0)))


func _build_crumbs():
	_crumbs = CPUParticles.new()
	_crumbs.emitting = false
	_crumbs.one_shot = true
	_crumbs.explosiveness = 1.0
	_crumbs.amount = 12
	_crumbs.lifetime = 0.65
	_crumbs.local_coords = false
	_crumbs.spread = 50.0
	_crumbs.gravity = Vector3(0, -11, 0)
	_crumbs.initial_velocity = 3.4
	_crumbs.initial_velocity_random = 0.6
	_crumbs.scale_amount_random = 0.7
	var ball = SphereMesh.new()
	ball.radius = 0.075
	ball.height = 0.12
	ball.radial_segments = 6
	ball.rings = 3
	_crumbs.mesh = ball
	add_child(_crumbs)


# Farelos da peça em que a Júlia bateu
func _drop_crumbs(direction):
	var ahead = (_player.position / _tile_size).round() + direction
	var color
	if _cells.get(ahead, true):
		color = ClayKit.look(_stage)["side_2"]
	elif _level.get_node("TileMapGameplay").get_cellv(ahead) != TileMap.INVALID_CELL and _tile_name(ahead) == "Wall":
		color = ClayKit.look(_stage).get("crumb", CRUMBS.get(_stage))
	else:
		# Um bloco que não saiu do lugar
		color = {2: Color("dcecf5"), 3: Color("8a5fd0"), 4: Color("c23a4a")}.get(_stage, ClayKit.look(_stage)["side_2"])
	_crumbs.material_override = ClayKit.material(color)
	_crumbs.translation = _to_world(_player.position) + Vector3(direction.x * 0.45, 0.35, direction.y * 0.45)
	_crumbs.direction = Vector3(-direction.x * 0.7, 1.0, -direction.y * 0.7)
	_crumbs.restart()


func _tile_name(cell):
	var gameplay = _level.get_node("TileMapGameplay")
	return gameplay.tile_set.tile_get_name(gameplay.get_cellv(cell))


func _build_ambience(stage, mood):
	_ambience = Ambience.new()
	add_child(_ambience)
	var center = _bounds.position + _bounds.size / 2.0
	var extent = _bounds.size + Vector2(8, 4)
	_ambience.build(stage, mood, AABB(Vector3(center.x - extent.x / 2.0, 0.5, center.y - extent.y / 2.0), Vector3(extent.x, 5.0, extent.y)))
	# Bichinhos voam junto às bordas, longe do caminho da Júlia
	var corners = [Vector2(_bounds.position.x + 1.0, _bounds.position.y - 0.6), Vector2(_bounds.end.x - 1.5, _bounds.position.y - 0.4), Vector2(_bounds.end.x + 1.2, _bounds.end.y - 1.0)]
	if stage == 2:
		for i in range(3):
			_ambience.add_flyer("gull_fly", Vector3(corners[i].x, 2.9, corners[i].y), 2.0, 1.9)


func _is_visible(point):
	var p = Basis(Vector3.RIGHT, deg2rad(-PITCH)).xform_inv(point - _camera_rest)
	var ty = tan(deg2rad(FOV / 2.0))
	return abs(p.x) < -p.z * ty * WIDE * 0.99 and abs(p.y) < -p.z * ty * 0.97


# Enquadra a área jogável, qualquer que seja a proporção da tela
func _frame_camera():
	var view = get_viewport().size
	_camera_rest = _camera_position(view.x / max(view.y, 1.0))
	camera.translation = _camera_rest


func _camera_position(aspect):
	var ty = tan(deg2rad(FOV / 2.0))
	var tx = ty * aspect
	var basis = Basis(Vector3.RIGHT, deg2rad(-PITCH))
	var area = _bounds.grow_individual(0.6, 1.45, 0.6, 0.6)
	var points = []
	for corner in [area.position, area.end, Vector2(area.position.x, area.end.y), Vector2(area.end.x, area.position.y)]:
		points.append(basis.xform_inv(Vector3(corner.x, 0.35, corner.y)))
	# Cada borda da tela impõe um limite linear à posição da câmera (no espaço dela)
	var right = -INF
	var left = INF
	var top = -INF
	var bottom = INF
	for p in points:
		right = max(right, p.x + p.z * tx)
		left = min(left, p.x - p.z * tx)
		top = max(top, p.y + p.z * ty)
		bottom = min(bottom, p.y - p.z * ty)
	var z = max((right - left) / (2.0 * tx), (top - bottom) / (2.0 * ty))
	return basis.xform(Vector3((right + left) / 2.0, (top + bottom) / 2.0, z))


func is_assembling():
	return _assemble < 10.0


func set_playing(value):
	julia.playing = value
	if value != _playing:
		_playing = value
		_ambience.set_playing(value)


func cheer():
	julia.playing = true
	julia.pose = Julia3D.Pose.CHEER
	_treat.visible = false
	if _bandit and _escape == 0.0:
		_dodge = 1.0
		_bandit.translation = _refuge
		_escape = 0.001


func mourn():
	julia.playing = true
	julia.pose = Julia3D.Pose.SAD


func sync_scene(delta):
	_time += delta
	if _assemble < 10.0:
		# Se o jogador já começou a jogar, termina a montagem depressa
		_assemble += delta * (4.0 if _player.is_moving else 1.0)
		ClayKit.set_assemble(ClayKit.pose_time(_assemble) if _assemble < 1.9 else 100.0)
		if _assemble >= 1.9:
			_assemble = 100.0
	var now = ClayKit.pose_time(_time)
	for pair in _movables:
		pair[1].translation = _to_world(pair[0].position)
	# As setas do vento deslizam para a frente, no sentido em que empurram a Júlia
	for arrow in _arrows:
		arrow.translation.x = lerp(0.16, 0.30, fmod(now * 1.1, 1.0))
	for wheel in _wheels:
		wheel.rotation.y = -now * 5.0
	_ambience.animate(delta)
	_scenery.animate(delta)
	# O soninho flutua, de frente para a câmera
	_treat.translation.y = 0.62 + sin(now * 2.0) * 0.10
	_treat.rotation = Vector3(-0.75, sin(now * 1.2) * 0.25, sin(now * 1.6) * 0.12)
	camera.translation = _camera_rest + Vector3(shake.x, 0, shake.y) * 0.018
	_animate_treasure(delta, now)
	_animate_bandit(delta, now)
	if julia.pose in [Julia3D.Pose.CHEER, Julia3D.Pose.SAD]:
		return

	julia.translation = _to_world(_player.position)
	var in_hole = _player.get_node("MovingBetweenHoles").is_playing()
	julia.emerged = _player.get_node("Sliding/Body").scale.x if in_hole else 1.0
	var cell = (_player.position / _tile_size).round()
	julia.show_reflection(not in_hole and not _dry_cells.has(cell))
	if _player.is_moving:
		julia.facing = atan2(_player.direction.x, _player.direction.y)
		julia.pose = Julia3D.Pose.HOP if _dry_cells.has(cell + _player.direction.sign()) or _dry_cells.has(cell) else Julia3D.Pose.SLIDE
	elif in_hole:
		julia.pose = Julia3D.Pose.SLIDE
	else:
		if _was_moving:
			julia.bump()
			if not _dry_cells.has(cell):
				_drop_crumbs(_player.direction.sign())
		julia.pose = Julia3D.Pose.IDLE
	_was_moving = _player.is_moving
	_update_trail(delta, _player.is_moving and julia.pose == Julia3D.Pose.SLIDE and not in_hole)
