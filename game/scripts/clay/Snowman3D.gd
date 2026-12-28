extends Spatial
# O boneco de neve do final do Mundo 3. Fica triste sem nariz e sorri com um: a cenoura ou o nariz do palhaço.


# O mesmo ponto de tools/clay/circus.py
const NOSE = Vector3(0, 1.050, 0.205)

var _nose
var _faces = {}


func _init():
	add_child(ClayKit.piece("snowman", Vector3(), 0.0, 1.0, "Mesh", ClayKit.inked_material()))
	for part in ["Smile", "Sad"]:
		_faces[part] = ClayKit.piece("snowman", Vector3(), 0.0, 1.0, part, ClayKit.character_material())
		add_child(_faces[part])
	set_nose("")


# model: "carrot", "clown_nose" ou "" para ficar sem
func set_nose(model):
	if _nose:
		_nose.queue_free()
		_nose = null
	_faces["Smile"].visible = model != ""
	_faces["Sad"].visible = model == ""
	if model == "carrot":
		# Só a ponta aparece: as folhas somem na neve
		_nose = ClayKit.piece(model, NOSE + Vector3(0, 0, 0.09), 0.0, 0.85, "Mesh", ClayKit.inked_material())
		_nose.rotation.x = -PI / 2
	elif model:
		_nose = ClayKit.piece(model, NOSE + Vector3(0, 0, 0.05), 0.0, 0.85, "Mesh", ClayKit.model_material(model))
	if _nose:
		add_child(_nose)
