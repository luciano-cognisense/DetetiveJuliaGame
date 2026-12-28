extends SceneTree
# Fotografa modelos lado a lado, para conferência. Rode de dentro de "game":
#   godot --path . --resolution 1600x1000 -s ../tools/clay/shoot_props.gd --models=bed,teddy [--top] [--parts=Mesh,Glow] [--name=props]
# Salva em tools/clay/cards/<name>.png. "--top" usa a câmera alta das fases.

var _frame = 0
var _models = []
var _parts = ["Mesh", "Glow", "Quilt", "Cloth"]
var _top = false
var _name = "props"


func _init():
	for argument in OS.get_cmdline_args():
		if argument.begins_with("--models="):
			_models = argument.substr(9).split(",")
		if argument.begins_with("--parts="):
			_parts = argument.substr(8).split(",")
		if argument.begins_with("--name="):
			_name = argument.substr(7)
		if argument == "--top":
			_top = true


func _idle(_delta):
	_frame += 1
	if _frame == 3:
		_build()
	if _frame == 9:
		var image = root.get_texture().get_data()
		image.flip_y()
		image.save_png(ProjectSettings.globalize_path("res://") + "../tools/clay/cards/%s.png" % _name)
		quit()


func _build():
	var kit = root.get_node("ClayKit")
	kit.low_detail = false
	kit.set_mood(1, 0)
	var stage = kit.lights(40.0)
	stage.get_child(1).environment.background_color = Color("b98f66")
	root.add_child(stage)
	var ground = MeshInstance.new()
	ground.mesh = PlaneMesh.new()
	ground.mesh.size = Vector2(60, 60)
	ground.translation.y = -0.02
	ground.material_override = kit.material(Color("c08a5a"))
	stage.add_child(ground)
	var columns = int(ceil(sqrt(_models.size() * 1.4)))
	var rows = int(ceil(_models.size() / float(columns)))
	for i in range(_models.size()):
		var at = Vector3((i % columns - (columns - 1) / 2.0) * 2.3, 0, (i / columns - (rows - 1) / 2.0) * 2.5)
		for part in _parts:
			if kit.has_part(_models[i], part):
				var piece = kit.piece(_models[i], at, 0.35, 1.0, part, kit.model_material(_models[i], part))
				var low = piece.mesh.get_aabb().position.y
				piece.translation.y = max(0.0, -low) if part == "Mesh" else piece.translation.y
				stage.add_child(piece)
	var camera = Camera.new()
	camera.fov = 22.0
	camera.rotation_degrees.x = -57.0 if _top else -32.0
	camera.translation = camera.transform.basis.z * (4.2 + 5.2 * rows + 0.5 * columns) + Vector3(0, 0.3, 0)
	stage.add_child(camera)
	camera.current = true
