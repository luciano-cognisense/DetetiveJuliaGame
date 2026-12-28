extends Spatial
# O robô de limpeza do museu, de massinha. Só cuida da aparência; a fase e as cenas dizem o que ele faz.
# Olha para +Z. As poses e as variáveis têm os mesmos nomes das de Dog3D.gd, para a fase tratar todos do mesmo jeito.


enum Pose {STAND, SIT, RUN, TROT}

const NECK = Vector3(0, 0.43, 0.0)
const SHOULDER = Vector3(0.205, 0.325, 0.03)
const BRUSH = Vector3(0.20, 0.045, 0.20)
# Onde fica a garra, a partir do ombro
const CLAW = Vector3(0, -0.19, 0.018)
const FACES = ["Eyes", "EyesShut", "EyesBig", "EyesSad", "Smile", "Ooh", "Sad"]

var pose = Pose.STAND
var facing = 0.0
var playing = true
var happy = false
# As escovas giram e ele treme um pouquinho
var sweeping = false
# Os dois braços para a frente, empurrando alguma coisa
var pushing = false
# [olhos, boca], ou null para a cara da pose
var mood = null
# Vira só a cabeça: (para o lado, para baixo)
var look = Vector2()

var _time = 0.0
var _spin = 0.0
var _pose_age = 1.0
var _pivot = Spatial.new()
var _body = Spatial.new()
var _head = Spatial.new()
var _arms = []
var _brushes = []
var _face = {}
var _held
var _held_model = ""


func _init():
	var inked = ClayKit.inked_material()
	add_child(_pivot)
	_pivot.add_child(_body)
	_body.add_child(ClayKit.piece("robot", Vector3(), 0.0, 1.0, "Body", inked))
	_head.translation = NECK
	_body.add_child(_head)
	_head.add_child(ClayKit.piece("robot", Vector3(), 0.0, 1.0, "Head", inked))
	# A tela do rosto tem luz própria
	var glow = ClayKit.material(Color.white, 0.4, 0.0, 0.75)
	for part in FACES:
		_face[part] = ClayKit.piece("robot", Vector3(), 0.0, 1.0, part, glow)
		_face[part].cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
		_head.add_child(_face[part])
	for side in [-1, 1]:
		var arm = Spatial.new()
		arm.translation = SHOULDER * Vector3(side, 1, 1)
		var piece = ClayKit.piece("robot", Vector3(), 0.0, 1.0, "Arm", inked)
		piece.scale.x = side
		arm.add_child(piece)
		_body.add_child(arm)
		_arms.append(arm)
		var brush = ClayKit.piece("robot", BRUSH * Vector3(side, 1, 1), 0.0, 1.0, "Brush", ClayKit.character_material())
		_body.add_child(brush)
		_brushes.append(brush)
	_apply()


# model: "duster", "sticker" ou "" para soltar. Fica na garra direita dele
func hold(model):
	if model == _held_model:
		return
	_held_model = model
	if _held:
		_held.queue_free()
		_held = null
	if model:
		_held = ClayKit.piece(model, CLAW, 0.0, 0.85 if model == "duster" else 0.42, "Mesh", ClayKit.inked_material())
		_held.rotation.x = PI / 2 if model == "duster" else 0.0
		_arms[0].add_child(_held)


func held():
	return _held_model


func _process(delta):
	if not playing:
		return
	_time += min(delta, 0.05)
	_spin = lerp_angle(_spin, facing, 1.0 - exp(-12.0 * delta))
	_pose_age += delta
	if ClayKit.stop_motion and _pose_age < 1.0 / 12.0:
		return
	_pose_age = 0.0
	_apply()


# Pose parada, para fotos: t escolhe o momento
func freeze(t = 0.0):
	playing = false
	_time = t
	_spin = facing
	_apply()


func _apply():
	var moving = pose in [Pose.RUN, Pose.TROT]
	var blink = fmod(_time, 3.3) < 0.12 and playing
	var face = mood
	if face == null:
		face = ["EyesShut", "Smile"] if happy else (["EyesBig", "Ooh"] if pose == Pose.RUN else (["EyesShut" if blink else "Eyes", "Smile"]))
	for part in FACES:
		_face[part].visible = part in face
	_pivot.rotation.y = _spin
	_body.rotation = Vector3()
	_body.translation = Vector3()
	_head.rotation = Vector3(look.y, look.x, 0.05 * sin(_time * 1.7))
	_head.translation = NECK
	# x: para o lado; y: para a frente
	var arms = [Vector2(0.32, 0.10 + 0.05 * sin(_time * 2.0)), Vector2(0.32, 0.10 - 0.05 * sin(_time * 2.0))]
	if _held_model != "":
		arms[0] = Vector2(0.35, 1.15 + 0.12 * sin(_time * 2.4))
	match pose:
		Pose.STAND:
			_head.translation.y += 0.008 * sin(_time * 3.0)
		Pose.SIT:
			# Descansando: a cabeça abaixa um pouco
			_head.translation.y -= 0.03 - 0.006 * sin(_time * 2.4)
		Pose.TROT:
			_body.rotation = Vector3(0.05, 0, 0.035 * sin(_time * 9.0))
			_body.translation.y = 0.010 * abs(sin(_time * 18.0))
		Pose.RUN:
			# Foge todo inclinado, de braços para cima
			_body.rotation = Vector3(0.20, 0, 0.09 * sin(_time * 15.0))
			_body.translation.y = 0.05 * abs(sin(_time * 15.0))
			arms = [Vector2(2.4 + 0.35 * sin(_time * 21.0), 0.0), Vector2(2.4 - 0.35 * sin(_time * 21.0), 0.0)]
	if happy:
		arms = [Vector2(2.3 + 0.3 * sin(_time * 9.0), 0.0), Vector2(2.3 + 0.3 * sin(_time * 9.0), 0.0)]
		_body.rotation.z = 0.06 * sin(_time * 9.0)
	if pushing:
		arms = [Vector2(0.05, 1.5), Vector2(0.05, 1.5)]
	for i in range(2):
		var side = [-1, 1][i]
		_arms[i].rotation = Vector3(-arms[i].y, 0, side * arms[i].x)
		if moving or sweeping:
			_brushes[i].rotation.y = side * _time * 13.0
	if sweeping and not moving:
		_body.translation.x = 0.006 * sin(_time * 40.0)
