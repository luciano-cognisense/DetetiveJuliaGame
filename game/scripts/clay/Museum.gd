extends "res://scripts/clay/Room.gd"
# As salas do Mundo 4 como palco, na mesma ordem das fases: o salão das estátuas, o Egito, os dinossauros e o espaço.
# O salão também aparece de manhã, com o sol nas janelas, no fim da história.


const BACK = -2.75
# wall e skirting: parede e rodapé, ou null na sala do espaço, que tem o céu no fundo; props: modelo, posição, escala, giro;
# hung: o que fica pregado na parede; lamps: posição, alcance e força; menu: só aparecem atrás dos menus
const MUSEUM_PLACES = [
	{"wall": Color("4a6a9c"), "skirting": Color("f3e6cc"), "props": [
		["wall_column", Vector3(-3.05, 0, -2.45), 1.0, 0.0], ["wall_column", Vector3(3.05, 0, -2.45), 1.0, 0.0], ["wall_column", Vector3(-8.6, 0, -2.45), 1.0, 0.0], ["wall_column", Vector3(8.6, 0, -2.45), 1.0, 0.0],
		["bench", Vector3(-4.6, 0, -1.9), 1.1, 0.0], ["bench", Vector3(5.0, 0, -1.9), 1.1, 0.0]],
		"hung": [["arch_window", -1.45, 0.95, 1.0], ["arch_window", 1.45, 0.95, 1.0], ["painting", 0.0, 2.05, 0.75], ["painting", -5.0, 1.95, 1.15], ["painting_2", 4.35, 1.95, 1.0], ["painting_2", -6.9, 1.95, 1.0], ["painting", 6.2, 1.95, 1.1]],
		"lamps": [[Vector3(-1.5, 2.7, 0.4), 5.2, 0.7], [Vector3(2.6, 2.7, 0.4), 5.2, 0.7]],
		"menu": [["cordon", Vector3(2.3, 0, -0.9), 1.1, 0.0], ["easel", Vector3(-2.9, 0, -1.0), 1.15, 0.2]]},
	{"wall": Color("b9854a"), "skirting": Color("2fa395"), "props": [
		["mural", Vector3(-3.0, 0, -2.25), 1.5, 0.06], ["mural", Vector3(3.5, 0, -2.25), 1.5, -0.06], ["mural", Vector3(-6.9, 0, -2.2), 1.5, 0.1], ["mural", Vector3(7.3, 0, -2.2), 1.5, -0.1],
		["sarcophagus", Vector3(0.45, 0, -2.0), 1.25, 0.0], ["palm", Vector3(-4.9, 0, -2.0), 1.35, 0.5], ["palm", Vector3(5.5, 0, -2.0), 1.35, 2.0], ["torch", Vector3(-1.5, 0, -2.1), 1.15, 0.0], ["torch", Vector3(2.0, 0, -2.1), 1.15, 0.0]],
		"hung": [],
		"lamps": [[Vector3(-1.5, 1.6, -1.2), 4.2, 0.9], [Vector3(2.0, 1.6, -1.2), 4.2, 0.9], [Vector3(0.6, 2.6, 0.8), 4.5, 0.5]],
		"menu": []},
	{"wall": Color("4d8a78"), "skirting": Color("8a5a34"), "props": [
		["dino", Vector3(-2.6, 0, -2.2), 1.35, 0.0], ["palm", Vector3(4.6, 0, -2.0), 1.5, 0.7], ["palm", Vector3(-5.6, 0, -1.9), 1.4, 2.4], ["palm", Vector3(7.4, 0, -2.0), 1.4, 1.4],
		["info_sign", Vector3(-0.35, 0, -1.7), 1.05, 0.2], ["dig_kit", Vector3(-4.2, 0, -1.2), 1.15, 0.5]],
		"hung": [["painting", 2.7, 2.15, 1.1]],
		"lamps": [[Vector3(-1.8, 2.7, 0.2), 5.0, 0.7], [Vector3(2.8, 2.6, 0.4), 5.0, 0.7]],
		"menu": [["big_fern", Vector3(2.4, 0, -1.4), 1.2, 0.5], ["big_fern", Vector3(3.6, 0, -1.6), 1.2, 1.5]]},
	{"wall": null, "props": [
		["big_rocket", Vector3(-3.3, 0, -2.2), 1.5, 0.3], ["saturn", Vector3(3.6, 0, -2.0), 1.5, 0.2], ["satellite", Vector3(-1.3, 0, -2.3), 1.25, 0.2], ["telescope", Vector3(-5.0, 0, -1.4), 1.25, 0.4], ["saturn", Vector3(-7.4, 0, -2.4), 1.7, 0.6],
		["big_rocket", Vector3(6.8, 0, -2.2), 1.5, 0.9], ["satellite", Vector3(8.6, 0, -1.9), 1.25, -0.3], ["telescope", Vector3(5.3, 0, -1.5), 1.25, 2.6]],
		"hung": [],
		"lamps": [[Vector3(0.4, 2.6, 0.8), 5.5, 0.6], [Vector3(3.6, 1.6, -0.8), 3.2, 0.7]],
		"menu": []}]
# Onde fica o sol da manhã atrás das janelas
const MORNING = Color("aee6fb")


func build(view = "menu", place = 0, morning = false):
	ClayKit.low_detail = false
	_place = MUSEUM_PLACES[place]
	var mood = ClayKit.set_mood(4, place)
	if morning:
		mood["sun"] = Color("ffe9bc")
		mood["energy"] = 0.86
		mood["sky_light"] = Color("b4d2f0")
		mood["ground_light"] = Color("b89a7c")
		mood["ambient"] = 0.82
	var lights = ClayKit.lights(24.0)
	lights.get_child(0).rotation_degrees = Vector3(-42, -34, 0)
	add_child(lights)
	_plane(Vector2(60, 24), Vector3(0, 0, 2.0), ClayKit.terrain_material(4))
	_scenery = Scenery.new(4, mood)
	add_child(_scenery)
	for item in _place["props"] + (_place["menu"] if view != "story" else []):
		_scenery.put_prop(item[0], item[1], item[3], item[2])
	_scenery.flush()
	if _place["wall"]:
		_box(Vector3(60, 12, 0.4), Vector3(0, 6, BACK - 0.2), _place["wall"])
		_box(Vector3(60, 0.30, 0.14), Vector3(0, 0.15, BACK + 0.05), _place["skirting"])
		_box(Vector3(60, 0.12, 0.10), Vector3(0, 3.45, BACK + 0.03), _place["skirting"])
	else:
		_build_stars(Vector3(0.9, 3.5, -8.6))
	for item in _place["hung"]:
		var at = Vector3(item[1], item[2], BACK + 0.08)
		add_child(ClayKit.piece(item[0], at, 0.0, item[3]))
		if item[0] == "arch_window":
			if morning:
				# O céu de manhã, com luz própria
				var pane = MeshInstance.new()
				pane.mesh = CubeMesh.new()
				pane.mesh.size = Vector3(1.22, 1.92, 0.03) * item[3]
				pane.translation = at + Vector3(0, 0.95, -0.05) * item[3]
				pane.material_override = ClayKit.material(MORNING, 0.4, 0.0, 0.75)
				add_child(pane)
			else:
				add_child(ClayKit.piece(item[0], at, 0.0, item[3], "Glow", ClayKit.material(Color.white, 0.4, 0.0, 0.35)))
	for lamp in _place["lamps"]:
		var lit = _add_lamp(lamp[0], lamp[1], lamp[2] * (0.5 if morning else 1.0))
		if place == 3:
			lit.light_color = Color("a9b8ff")
	_ambience = Ambience.new()
	add_child(_ambience)
	_ambience.build(4, mood, AABB(Vector3(-5, 0.2, -2.0), Vector3(10, 3.0, 3.2)), 0.6)
	var setup = VIEWS["menu" if view == "story" else view]
	camera.near = 0.2
	camera.far = 60.0
	camera.translation = setup[0]
	camera.rotation_degrees.x = setup[1]
	camera.fov = setup[2]
	_camera_x = setup[0].x
	add_child(camera)
	camera.current = true


# O rastro brilhante do robô, de uma ponta a outra, na ordem em que ele passou
func add_trail(from, to, count, size = 0.7):
	var trail = []
	var step = (to - from) / (count - 1)
	for i in range(count):
		var piece = ClayKit.piece("wheelprint", from + step * i + Vector3(0, 0.012, 0), atan2(step.x, step.z), size, "Mesh", ClayKit.model_material("wheelprint"))
		piece.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
		add_child(piece)
		trail.append(piece)
	return trail
