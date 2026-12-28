extends SceneTree
# Fotografa a Júlia para conferência: "godot --path game --resolution 2400x1100 -s ../tools/clay/shoot_julia.gd [--set=turn|slide|faces|outfits|cast|cast_back|circus|circus_back]"
# Salva em tools/clay/cards/julia_<set>.png

const SETS = {
	"turn": [[0.0, "stand"], [0.75, "stand"], [PI / 2, "stand"], [PI, "stand"]],
	"slide": [[0.0, "slide"], [0.9, "slide"], [PI / 2, "slide"], [-0.9, "cheer"]],
	"outfits": [[0.0, "outfit_detective"], [0.35, "outfit_coral"], [0.35, "outfit_stripes"], [0.0, "outfit_pajama"]],
	"cast": [[0.3, "didi"], [0.2, "gaia"], [-0.2, "bea"], [-0.3, "bandit"]],
	"cast_back": [[2.6, "didi"], [2.6, "gaia"], [-0.4, "bandit"], [2.7, "bandit"]],
	"circus": [[0.3, "clown"], [0.2, "mage"], [-0.2, "acrobat"], [-0.3, "clown"]],
	"circus_back": [[2.6, "clown"], [2.6, "mage"], [2.9, "acrobat"], [0.9, "mage"]],
	"faces": [[0.0, ["Eyes", "Brows", "Smile"]], [0.0, ["EyesShut", "BrowsUp", "Open"]], [0.0, ["Eyes", "BrowsUp", "Ooh"]], [0.0, ["Eyes", "BrowsSad", "Sad"]]],
}
var _frame = 0
var _set = "turn"
var _ink = true


func _init():
	for argument in OS.get_cmdline_args():
		if argument.begins_with("--set="):
			_set = argument.substr(6)
		if argument == "--no-ink":
			_ink = false


func _idle(_delta):
	_frame += 1
	if _frame == 3:
		_build()
	if _frame == 9:
		var image = root.get_texture().get_data()
		image.flip_y()
		image.save_png(ProjectSettings.globalize_path("res://") + "../tools/clay/cards/julia_%s.png" % _set)
		quit()


func _build():
	var kit = root.get_node("ClayKit")
	kit.low_detail = false
	kit.set_mood(kit.STUDIO, 1)
	var stage = kit.lights(20.0)
	stage.get_child(1).environment.background_color = Color("f3e7d3")
	root.add_child(stage)
	var ground = MeshInstance.new()
	ground.mesh = PlaneMesh.new()
	ground.mesh.size = Vector2(60, 60)
	ground.material_override = kit.material(Color("e6d3b3"))
	stage.add_child(ground)
	var Julia3D = load("res://scripts/clay/Julia3D.gd")
	if not _ink:
		kit.inked_material().next_pass = null
	var faces = _set == "faces"
	for i in range(4):
		var shot = SETS[_set][i]
		var julia = Julia3D.new(shot[1]) if _set.begins_with("c") else Julia3D.new()
		julia.translation.x = (i - 1.5) * (0.72 if faces else 0.90)
		julia.idle_facing = shot[0]
		stage.add_child(julia)
		var arms = [Vector2(0.30, 0.05), Vector2(0.30, 0.05)]
		var legs = [Vector2(0.05, 0), Vector2(0.05, 0)]
		var tilt = 0.0
		var sway = 0.0
		if faces:
			julia.mood = shot[1]
		elif _set.begins_with("c"):
			julia.mood = [["Eyes", "BrowsUp", "Ooh"], ["EyesSleep", "Brows", "Smile"], ["Eyes", "Brows", "Open"], ["Eyes", "BrowsSad", "Sad"]][i]
			if shot[1] == "bandit":
				arms = [Vector2(0.5, 0.5), Vector2(0.10, 0.75)]
				legs = [Vector2(0.1, 0.4), Vector2(0.1, -0.4)]
			if _set == "circus" and i == 3:
				julia.wear(["outfit_clown", "hat_nose"])
			if _set == "circus_back" and i == 2:
				julia.wear(["outfit_acrobat", "back_scarf"])
		elif shot[1] == "slide":
			arms = [Vector2(1.75, 0.15), Vector2(1.15, 0.15)]
			legs = [Vector2(0.24, 0.30), Vector2(0.20, -0.30)]
			tilt = -0.18
			sway = 0.12
			julia.mood = ["Eyes", "BrowsUp", "Open"]
		elif shot[1] == "cheer":
			arms = [Vector2(2.0, 0.25), Vector2(2.15, 0.25)]
			julia.mood = ["EyesShut", "BrowsUp", "Open"]
		elif shot[1].begins_with("outfit"):
			julia.wear([shot[1]] + (["hat"] if i == 0 else []))
		julia.freeze(arms, legs, tilt, sway)
	var camera = Camera.new()
	camera.fov = 15.5
	camera.translation = Vector3(0, 1.20, 4.4) if faces else Vector3(0, 1.02, 6.2)
	camera.rotation_degrees.x = -1.5 if faces else -3.4
	stage.add_child(camera)
	camera.current = true
