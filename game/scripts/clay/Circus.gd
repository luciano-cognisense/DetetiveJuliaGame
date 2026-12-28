extends "res://scripts/clay/Room.gd"
# Os lugares do Mundo 3 como palco, na mesma ordem das fases: o picadeiro de gelo, os bastidores, o pátio entre os
# carroções e o lago congelado. Lá dentro o fundo é a lona listrada; lá fora, a noite de neve.


# canvas: as duas cores da lona do fundo, ou null ao ar livre; ground: o que muda no chão em relação às fases;
# props: modelo, posição, escala, giro; lamps: posição, alcance e força; menu: só aparecem atrás dos menus
const CIRCUS_PLACES = [
	{"canvas": [Color("a83238"), Color("e8cfa6")], "ground": {}, "props": [
		["curtain", Vector3(-1.0, 0, -2.7), 1.0, 0.0], ["curtain", Vector3(1.0, 0, -2.7), 1.0, 0.0],
		["bleachers", Vector3(-3.9, 0, -2.6), 1.45, 0.14], ["bleachers", Vector3(4.0, 0, -2.6), 1.45, -0.14], ["bleachers", Vector3(7.9, 0, -2.3), 1.45, -0.30], ["bleachers", Vector3(-7.8, 0, -2.3), 1.45, 0.30],
		["spotlight", Vector3(-2.35, 0, -1.75), 1.15, 0.5], ["spotlight", Vector3(2.35, 0, -1.75), 1.15, -0.5], ["balloons", Vector3(-5.7, 0, -1.2), 1.2, 0.3], ["balloons", Vector3(5.8, 0, -1.2), 1.2, 1.0]],
		"lamps": [[Vector3(-1.6, 2.6, 0.6), 5.0, 0.7], [Vector3(2.2, 2.6, 0.6), 5.0, 0.7]],
		"menu": [["tub", Vector3(1.9, 0, -0.5), 1.1, 0.3], ["pins", Vector3(3.2, 0, 0.0), 1.1, 0.4], ["unicycle", Vector3(-3.0, 0, -0.6), 1.2, 0.4]]},
	{"canvas": [Color("1f6a70"), Color("3b8f8a")], "ground": {}, "props": [
		["mirror", Vector3(-3.1, 0, -1.75), 1.3, 0.12], ["rack", Vector3(3.0, 0, -1.7), 1.3, -0.08], ["poster", Vector3(-1.45, 0, -1.9), 1.2, 0.10], ["hatboxes", Vector3(1.55, 0, -1.8), 0.95, 0.2], ["hatboxes_2", Vector3(-4.7, 0, -1.7), 1.0, 0.6],
		["patch_rug", Vector3(0.35, 0.005, 0.15), 2.1, 0.0], ["curtain", Vector3(5.6, 0, -2.2), 1.0, 0.0], ["curtain", Vector3(-6.4, 0, -2.2), 1.0, 0.0], ["unicycle", Vector3(4.45, 0, -1.3), 1.2, 0.5], ["pins", Vector3(-4.0, 0, -0.7), 1.1, 0.3],
		["armchair", Vector3(7.4, 0, -1.4), 1.05, -0.3], ["spotlight", Vector3(-5.6, 0, -1.2), 1.15, 0.4]],
		"lamps": [[Vector3(-3.1, 1.7, -0.6), 4.0, 0.9], [Vector3(2.6, 2.4, 0.4), 5.0, 0.7]],
		"menu": []},
	{"canvas": null, "ground": {"floor": Color("dcebfa"), "ice": false, "floor_gloss": 0.25}, "props": [
		["wagon", Vector3(-3.3, 0, -2.0), 1.55, 0.14], ["wagon", Vector3(3.9, 0, -2.2), 1.55, -0.16], ["tent", Vector3(0.7, 0, -6.2), 2.3, 0.0], ["wagon", Vector3(-7.4, 0, -2.8), 1.55, 0.3], ["wagon", Vector3(8.2, 0, -2.8), 1.55, -0.3],
		["streetlamp", Vector3(-1.25, 0, -1.9), 1.0, 0.0], ["streetlamp", Vector3(6.0, 0, -1.7), 1.0, 0.5], ["tree_snow", Vector3(-5.3, 0, -3.6), 1.7, 0.3], ["tree_snow", Vector3(6.2, 0, -3.9), 1.8, 1.3], ["tree_snow", Vector3(-1.5, 0, -4.8), 1.5, 2.0], ["tree_snow", Vector3(3.0, 0, -5.0), 1.5, 0.8],
		["snow_bush", Vector3(1.7, 0, -1.7), 1.1, 0.3], ["snow_bush", Vector3(-5.2, 0, -1.4), 1.1, 1.0], ["sled", Vector3(-1.9, 0, -0.75), 1.1, 0.5]],
		"lamps": [[Vector3(-1.25, 2.0, -1.1), 5.0, 1.1], [Vector3(3.6, 1.5, -0.6), 4.0, 0.8]],
		"menu": []},
	{"canvas": null, "shore": -1.7, "ground": {}, "props": [
		["tree_snow", Vector3(-4.4, 0.1, -3.0), 1.8, 0.3], ["tree_snow", Vector3(-2.4, 0.1, -3.8), 1.6, 1.3], ["tree_snow", Vector3(3.2, 0.1, -3.4), 1.8, 2.0], ["tree_snow", Vector3(5.4, 0.1, -3.0), 1.7, 0.8], ["tree_snow", Vector3(8.0, 0.1, -3.2), 1.9, 0.0], ["tree_snow", Vector3(-7.2, 0.1, -3.2), 1.9, 2.6],
		["tent", Vector3(-5.9, 0.0, -6.6), 1.7, 0.2], ["reeds", Vector3(-3.3, 0, -1.55), 1.3, 0.0], ["reeds", Vector3(4.3, 0, -1.5), 1.3, 1.0], ["reeds", Vector3(-6.0, 0, -1.4), 1.3, 2.0], ["snow_bush", Vector3(2.4, 0.1, -2.1), 1.1, 0.3], ["snow_bush", Vector3(-4.9, 0.1, -2.1), 1.1, 1.3],
		["snow_rock", Vector3(6.2, 0, -1.3), 1.2, 0.4]],
		"lamps": [[Vector3(0.6, 2.4, 0.6), 5.5, 0.6]],
		"menu": []}]
const SNOW = Color("dfeaf8")


func build(view = "menu", place = 0):
	ClayKit.low_detail = false
	_place = CIRCUS_PLACES[place]
	var mood = ClayKit.set_mood(3, place)
	var lights = ClayKit.lights(24.0)
	lights.get_child(0).rotation_degrees = Vector3(-42, -34, 0)
	add_child(lights)
	_plane(Vector2(60, 24), Vector3(0, 0, 2.0), ClayKit.terrain_material(3, 0.0, _place["ground"]))
	_scenery = Scenery.new(3, mood)
	add_child(_scenery)
	for item in _place["props"] + (_place["menu"] if view != "story" else []):
		_scenery.put_prop(item[0], item[1], item[3], item[2])
	if place == 0:
		# A mureta do picadeiro
		for i in range(-9, 10):
			_scenery.put("curb", Vector3(i, 0, -1.35))
	_scenery.flush()
	if _place["canvas"]:
		_build_canvas(_place["canvas"])
	else:
		_build_stars(Vector3(2.4, 4.6, -8.6))
		_build_snow()
	for lamp in _place["lamps"]:
		_add_lamp(lamp[0], lamp[1], lamp[2])
	_ambience = Ambience.new()
	add_child(_ambience)
	_ambience.build(3, mood, AABB(Vector3(-5, 0.2, -2.4), Vector3(10, 3.4, 2.6)), 0.7)
	var setup = VIEWS["menu" if view == "story" else view]
	camera.near = 0.2
	camera.far = 60.0
	camera.translation = setup[0]
	camera.rotation_degrees.x = setup[1]
	camera.fov = setup[2]
	_camera_x = setup[0].x
	add_child(camera)
	camera.current = true


# A lona por dentro, em listras largas
func _build_canvas(colors):
	for i in range(-14, 15):
		_box(Vector3(1.32, 11, 0.4), Vector3(i * 1.3, 5.5, -4.4 + 0.06 * posmod(i, 2)), colors[posmod(i, 2)])


# Montes de neve no fundo e, no lago, a margem
func _build_snow():
	var snow = ClayKit.material(SNOW)
	if _place.has("shore"):
		_box(Vector3(60, 0.24, 8.0), Vector3(0, 0.0, _place["shore"] - 4.0), SNOW)
	for i in range(13):
		var mound = MeshInstance.new()
		mound.mesh = SphereMesh.new()
		var wide = 2.2 + 0.7 * sin(i * 2.3)
		mound.scale = Vector3(wide, 0.75 + 0.35 * sin(i * 1.7), 1.0)
		mound.translation = Vector3(-15.0 + i * 2.5, 0.0, -7.2 + 0.5 * sin(i * 3.1))
		mound.material_override = snow
		add_child(mound)
	if _place.has("shore"):
		for i in range(26):
			var bank = MeshInstance.new()
			bank.mesh = SphereMesh.new()
			bank.scale = Vector3(1.0 + 0.3 * sin(i * 1.9), 0.30 + 0.08 * sin(i * 2.7), 0.55)
			bank.translation = Vector3(-15.0 + i * 1.2, 0.0, _place["shore"] - 0.05 + 0.12 * sin(i * 3.3))
			bank.material_override = snow
			add_child(bank)


# Pegadas na neve, de uma ponta a outra, na ordem em que foram pisadas. model: "slipperprint" ou "bunnyprint"
func add_footprints(from, to, count, size = 0.6, model = "slipperprint"):
	var trail = []
	var step = (to - from) / (count - 1)
	var side = Vector3(-step.z, 0, step.x).normalized() * (0.09 if model == "slipperprint" else 0.0)
	for i in range(count):
		var piece = ClayKit.piece(model, from + step * i + side * (1 if i % 2 else -1) + Vector3(0, 0.012, 0), atan2(step.x, step.z), size)
		piece.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
		add_child(piece)
		trail.append(piece)
	return trail
