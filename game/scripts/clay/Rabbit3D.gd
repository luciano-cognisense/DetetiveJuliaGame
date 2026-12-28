extends Spatial
# O coelho da mágica, de massinha. Só cuida da aparência; a fase e as cenas dizem o que ele faz.
# Olha para +Z. As poses e as variáveis têm os mesmos nomes das de Dog3D.gd, para a fase tratar os dois do mesmo jeito.


enum Pose {STAND, SIT, RUN, TROT}

const NECK = Vector3(0, 0.44, 0.03)
const EAR = Vector3(0.058, 0.235, -0.005)
const SHOULDER = Vector3(0.100, 0.385, 0.075)

var pose = Pose.STAND
var facing = 0.0
var playing = true
var happy = false
# Mastiga o que tem nas patas
var chewing = false
# Vira só a cabeça: (para o lado, para baixo)
var look = Vector2()

var _time = 0.0
var _spin = 0.0
var _pose_age = 1.0
var _pivot = Spatial.new()
var _body = Spatial.new()
var _head = Spatial.new()
var _ears = []
var _arms = []
var _face = {}
var _held
var _held_model = ""


func _init():
	var inked = ClayKit.inked_material()
	add_child(_pivot)
	_pivot.add_child(_body)
	_body.add_child(ClayKit.piece("rabbit", Vector3(), 0.0, 1.0, "Body", inked))
	_head.translation = NECK
	_body.add_child(_head)
	_head.add_child(ClayKit.piece("rabbit", Vector3(), 0.0, 1.0, "Head", inked))
	for part in ["Eyes", "EyesShut", "BrowsUp"]:
		_face[part] = ClayKit.piece("rabbit", Vector3(), 0.0, 1.0, part, ClayKit.character_material())
		_head.add_child(_face[part])
	for side in [-1, 1]:
		var ear = Spatial.new()
		ear.translation = EAR * Vector3(side, 1, 1)
		ear.add_child(_mirrored("Ear", side, inked))
		_head.add_child(ear)
		_ears.append(ear)
		var arm = Spatial.new()
		arm.translation = SHOULDER * Vector3(side, 1, 1)
		arm.add_child(_mirrored("Arm", side, inked))
		_body.add_child(arm)
		_arms.append(arm)
	_apply()


func _mirrored(part, side, clay):
	var piece = ClayKit.piece("rabbit", Vector3(), 0.0, 1.0, part, clay)
	piece.scale.x = side
	return piece


# model: "carrot", "carrot_bitten" ou "" para soltar. Fica entre as patas da frente
func hold(model):
	if model == _held_model:
		return
	_held_model = model
	if _held:
		_held.queue_free()
		_held = null
	if model:
		_held = ClayKit.piece(model, Vector3(0.02, 0.33, 0.215), 0.0, 0.72, "Mesh", ClayKit.inked_material())
		# De atravessado, com a ponta para a boca dele e as folhas para fora
		_held.rotation = Vector3(0.15, 0.3, -1.15)
		_body.add_child(_held)


func held():
	return _held_model


func _process(delta):
	if not playing:
		return
	_time += min(delta, 0.05)
	_spin = lerp_angle(_spin, facing, 1.0 - exp(-14.0 * delta))
	_pose_age += delta
	if ClayKit.stop_motion and _pose_age < 1.0 / 12.0:
		return
	_pose_age = 0.0
	_apply()


# Pose parada, para fotos: t escolhe o momento do pulo
func freeze(t = 0.0):
	playing = false
	_time = t
	_spin = facing
	_apply()


func _apply():
	var blink = fmod(_time, 2.9) < 0.12 and playing
	_face["Eyes"].visible = not (blink or happy)
	_face["EyesShut"].visible = blink or happy
	_pivot.rotation.y = _spin
	_body.rotation = Vector3()
	_body.translation = Vector3()
	_body.scale = Vector3.ONE
	_head.rotation = Vector3(look.y, look.x, 0)
	# As orelhas: uma de cada vez dá uma mexidinha
	var twitch = max(0.0, sin(_time * 2.1)) * 0.10
	var ears = [Vector2(0.0, 0.10 + twitch), Vector2(0.0, 0.10 + 0.10 - twitch)]
	var arms = 1.15 if _held_model != "" else 0.35
	match pose:
		Pose.STAND:
			# De pé nas patas de trás, atento
			_body.scale = Vector3(0.97, 1.06 + 0.01 * sin(_time * 3.0), 0.97)
		Pose.SIT:
			_body.scale.y = 0.98 + 0.012 * sin(_time * 3.0)
			ears = [Vector2(-0.12, 0.18 + twitch), Vector2(-0.12, 0.28 - twitch)]
		Pose.RUN, Pose.TROT:
			# Um pulo atrás do outro: estica no ar e amassa no chão
			var pace = 8.5 if pose == Pose.RUN else 6.0
			var t = fmod(_time * pace, PI)
			var air = sin(t)
			_body.translation.y = (0.42 if pose == Pose.RUN else 0.24) * air
			_body.rotation.x = 0.38 * cos(t) * -1.0 + 0.10
			_body.scale = Vector3(1.0, 0.86 + 0.24 * air, 1.0)
			_head.rotation.x -= _body.rotation.x * 0.7
			ears = [Vector2(-0.95 + 0.7 * cos(t), 0.12), Vector2(-0.95 + 0.7 * cos(t), 0.12)]
	if chewing:
		_head.rotation.x += 0.07 * sin(_time * 21.0)
		_head.scale = Vector3(1.0, 1.0 + 0.018 * sin(_time * 21.0), 1.0)
	else:
		_head.scale = Vector3.ONE
	for i in range(2):
		var side = [-1, 1][i]
		_ears[i].rotation = Vector3(ears[i].x, 0, -side * ears[i].y)
		_arms[i].rotation = Vector3(-arms, 0, 0)
		_arms[i].rotation.y = -side * 0.45 if _held_model != "" else 0.0
