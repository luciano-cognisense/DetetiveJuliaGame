extends "res://scripts/clay/Room.gd"
# Os lugares do Mundo 2 como palco, na mesma ordem das fases: o deque, as pedras, o calçadão e a praia.
# Não há paredes: atrás do chão fica o mar, com os morros e as nuvens no horizonte.


# back: onde o chão termina e o mar começa; sea: altura da água; ground: o que muda no chão em relação às fases;
# props: modelo, posição, escala, giro; menu: só aparecem atrás dos menus
const BEACH_PLACES = [
	{"back": -1.75, "sea": -1.5, "ground": {}, "props": [
		["palm", Vector3(-5.6, -1.5, -3.4), 2.3, 0.4], ["palm", Vector3(6.4, -1.5, -3.8), 2.5, 2.0], ["ring_stand", Vector3(-3.0, 0, -1.25), 1.05, 0.1], ["bench", Vector3(-4.7, 0, -0.9), 0.95, 0.25],
		["planter", Vector3(3.5, 0, -1.15), 0.85, 0.0], ["planter", Vector3(-6.3, 0, -1.1), 0.85, 1.0], ["bush", Vector3(5.6, 0, -1.0), 1.0, 0.0],
		["boulder", Vector3(-1.4, -1.6, -4.6), 2.0, 0.5], ["boulder_2", Vector3(2.6, -1.6, -4.4), 1.9, 1.5], ["boulder", Vector3(4.6, -1.6, -5.4), 2.4, 2.6], ["boulder_2", Vector3(-4.0, -1.6, -5.6), 2.6, 0.2]],
		"menu": [["bike", Vector3(1.7, 0, -0.5), 1.0, 0.25], ["seagull", Vector3(3.0, 0, -0.2), 0.9, -0.6]]},
	{"back": -3.6, "sea": -0.12, "ground": {"water": false, "ripples": true, "floor": Color("dba968"), "floor_gloss": 0.5}, "props": [
		["boulder", Vector3(-3.4, 0, -1.9), 2.1, 0.4], ["boulder_2", Vector3(-1.9, 0, -2.6), 1.7, 2.0], ["boulder_2", Vector3(2.5, 0, -1.15), 1.9, 0.6], ["boulder", Vector3(3.9, 0, -1.7), 2.3, 1.2], ["boulder", Vector3(6.4, 0, -2.4), 2.6, 3.0], ["boulder_2", Vector3(-6.0, 0, -2.4), 2.6, 1.0],
		["boulder", Vector3(0.8, -0.2, -5.0), 1.6, 0.0], ["tide_pool", Vector3(-3.0, 0, 0.55), 0.9, 0.3], ["starfish", Vector3(-1.2, 0, -1.3), 0.9, 0.3], ["shells", Vector3(1.4, 0, 1.0), 0.9, 0.4], ["shells", Vector3(-4.4, 0, -0.4), 1.0, 2.0],
		["seaweed", Vector3(-2.6, 0, -1.6), 1.0, 0.0], ["seaweed", Vector3(4.7, 0, -0.9), 1.0, 1.0], ["crab", Vector3(4.6, 0, 0.3), 0.7, -0.4], ["seagull", Vector3(-3.3, 1.72, -1.9), 0.85, 0.5]],
		"menu": []},
	{"back": -5.2, "sea": -0.4, "lawn": -2.0, "ground": {}, "props": [
		["bench", Vector3(1.0, 0, -0.95), 0.85, 0.0], ["palm", Vector3(-3.6, 0.08, -3.0), 1.9, 0.4], ["palm", Vector3(4.4, 0.08, -2.9), 2.1, 2.2], ["palm", Vector3(8.4, 0.08, -3.4), 2.0, 1.0], ["palm", Vector3(-7.6, 0.08, -3.4), 2.1, 3.0],
		["streetlamp", Vector3(-1.7, 0, -1.55), 1.0, 0.0], ["streetlamp", Vector3(6.2, 0, -1.55), 1.0, 0.5], ["bush", Vector3(-0.4, 0.08, -2.5), 1.0, 0.4], ["bush", Vector3(2.6, 0.08, -2.6), 1.1, 1.2], ["bush", Vector3(-5.6, 0.08, -2.5), 1.1, 0.0],
		["coco_cart", Vector3(-4.0, 0, -1.2), 1.05, 0.2], ["planter", Vector3(3.3, 0, -1.3), 0.9, 0.5]],
		"menu": []},
	{"back": -3.4, "sea": -0.10, "ground": {"floor": Color("f0cf8c"), "floor_gloss": 0.25}, "props": [
		["stall", Vector3(-2.3, 0, -1.15), 1.0, 0.10], ["palm", Vector3(-5.2, 0, -2.0), 2.1, 0.4], ["palm", Vector3(6.8, 0, -2.4), 2.2, 2.0], ["parasol", Vector3(4.2, 0, -1.5), 1.35, 0.3], ["patch_towel", Vector3(4.3, 0, -0.75), 1.25, 0.2],
		["surfboard", Vector3(2.4, 0, -2.2), 1.15, 0.1], ["surfboard", Vector3(2.95, 0, -2.3), 1.05, -0.2], ["bucket", Vector3(3.1, 0, 0.2), 0.9, 0.4], ["shells", Vector3(1.4, 0, 1.1), 0.8, 0.0], ["starfish", Vector3(-4.2, 0, 0.6), 0.8, 0.3], ["seagull", Vector3(5.6, 0, -0.5), 0.85, -0.7]],
		"menu": []}]


func build(view = "menu", place = 0):
	ClayKit.low_detail = false
	_place = BEACH_PLACES[place]
	var mood = ClayKit.set_mood(2, place)
	var lights = ClayKit.lights(24.0)
	lights.get_child(0).rotation_degrees = Vector3(-42, -34, 0)
	add_child(lights)
	_plane(Vector2(60, 16), Vector3(0, 0, _place["back"] + 8.0), ClayKit.terrain_material(2, 0.0, _place["ground"]))
	_plane(Vector2(90, 34), Vector3(0, _place["sea"], _place["back"] - 16.0), ClayKit.terrain_material(2, 0.0, {"water": true, "planks": false, "tiles": false, "ripples": false, "floor": Color("3fbdd0"), "floor_gloss": 0.6}))
	_scenery = Scenery.new(2, mood)
	add_child(_scenery)
	for item in _place["props"] + (_place["menu"] if view != "story" else []):
		_scenery.put_prop(item[0], item[1], item[3], item[2])
	if place == 0:
		for i in range(-7, 8):
			_scenery.put("railing", Vector3(i * 2.0, 0, -1.55))
		# A beirada do deque, vista de cima
		_box(Vector3(60, 0.5, 0.1), Vector3(0, -0.26, _place["back"] - 0.04), Color("8a5228"))
	if _place.has("lawn"):
		var depth = _place["lawn"] - _place["back"]
		_box(Vector3(60, 0.16, depth), Vector3(0, 0.0, _place["lawn"] - depth / 2.0), Color("6fae44"))
		_box(Vector3(60, 0.22, 0.2), Vector3(0, 0.02, _place["lawn"] + 0.1), Color("e6dcc6"))
	_build_horizon()
	_scenery.flush()
	_ambience = Ambience.new()
	add_child(_ambience)
	# Sem os respingos das fases: aqui a câmera fica perto e eles virariam bolas brancas
	_ambience.add_flyer("gull_fly", Vector3(-2.6, 3.0, -5.0), 1.5, 1.2)
	_ambience.add_flyer("gull_fly", Vector3(3.4, 3.5, -6.5), 1.8, 1.2)
	var setup = VIEWS["menu" if view == "story" else view]
	camera.near = 0.2
	camera.far = 60.0
	camera.translation = setup[0]
	camera.rotation_degrees.x = setup[1]
	camera.fov = setup[2]
	_camera_x = setup[0].x
	add_child(camera)
	camera.current = true


func _plane(size, position, material):
	var plane = MeshInstance.new()
	plane.mesh = PlaneMesh.new()
	plane.mesh.size = size
	plane.translation = position
	plane.material_override = material
	add_child(plane)


func _build_horizon():
	for x in [-19.0, 2.0, 21.0]:
		_scenery.put("hills", Vector3(x, _place["sea"], -31.0), 0.0, 2.2)
	var white = ClayKit.material(Color.white, 0.2, 0.0, 0.45)
	for item in [[-9.0, 6.0, 1.5], [-2.0, 7.6, 1.1], [5.5, 6.4, 1.7], [13.0, 7.8, 1.3], [-17.0, 7.4, 1.6]]:
		var cloud = ClayKit.piece("cloud", Vector3(item[0], item[1], -28.0), 0.0, item[2], "Mesh", white)
		cloud.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
		add_child(cloud)


# Marcas de pata, de uma ponta a outra, na ordem em que foram pisadas
func add_footprints(from, to, count, size = 0.6):
	var trail = []
	var step = (to - from) / (count - 1)
	var side = Vector3(-step.z, 0, step.x).normalized() * 0.10
	for i in range(count):
		var piece = ClayKit.piece("pawprint", from + step * i + side * (1 if i % 2 else -1) + Vector3(0, 0.012, 0), atan2(step.x, step.z), size)
		piece.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
		add_child(piece)
		trail.append(piece)
	return trail
