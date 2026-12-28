extends Spatial
# O cachorro da bota, de massinha. Só cuida da aparência; a fase e as cenas dizem o que ele faz.
# Olha para +Z. A cabeça gira no pescoço e as patas no ombro e no quadril.


enum Pose {STAND, SIT, RUN, TROT}

const NECK = Vector3(0, 0.67, 0.31)
const TAIL = Vector3(0, 0.56, -0.35)
const FRONT = Vector3(0.088, 0.44, 0.17)
const HIND = Vector3(0.092, 0.44, -0.24)
# O que leva na boca, a partir da nuca
const MOUTH = Vector3(0, 0.0, 0.30)

var pose = Pose.STAND
var facing = 0.0
var playing = true
var happy = false
# Vira só a cabeça: (para o lado, para baixo)
var look = Vector2()

var _time = 0.0
var _spin = 0.0
var _pose_age = 1.0
var _pivot = Spatial.new()
var _body = Spatial.new()
var _head = Spatial.new()
var _tail = Spatial.new()
var _legs = []
var _face = {}
var _held
var _held_model = ""


func _init():
	var inked = ClayKit.inked_material()
	add_child(_pivot)
	_pivot.add_child(_body)
	_body.add_child(ClayKit.piece("dog", Vector3(), 0.0, 1.0, "Body", inked))
	_head.translation = NECK
	_body.add_child(_head)
	_head.add_child(ClayKit.piece("dog", Vector3(), 0.0, 1.0, "Head", inked))
	for part in ["Eyes", "EyesShut", "Smile", "Open"]:
		_face[part] = ClayKit.piece("dog", Vector3(), 0.0, 1.0, part, ClayKit.character_material())
		_head.add_child(_face[part])
	_tail.translation = TAIL
	_body.add_child(_tail)
	_tail.add_child(ClayKit.piece("dog", Vector3(), 0.0, 1.0, "Tail", inked))
	for at in [FRONT * Vector3(-1, 1, 1), FRONT, HIND * Vector3(-1, 1, 1), HIND]:
		var leg = Spatial.new()
		leg.translation = at
		leg.add_child(ClayKit.piece("dog", Vector3(), 0.0, 1.0, "Leg" if at.z > 0 else "HindLeg", inked))
		_body.add_child(leg)
		_legs.append(leg)
	_apply()


# model: "boot", "chicken" ou "" para soltar
func hold(model):
	if model == _held_model:
		return
	_held_model = model
	if _held:
		_held.queue_free()
		_held = null
	if model:
		_held = Spatial.new()
		_held.translation = MOUTH
		var piece = ClayKit.piece(model, Vector3(), 0.0, 1.0, "Mesh", ClayKit.inked_material())
		if model == "boot":
			# Mordida pelo cano, com o pé pendurado para o lado
			piece.rotation_degrees = Vector3(0, 90, -14)
			piece.translation = Vector3(-0.02, -0.40, 0.02)
			piece.scale = Vector3.ONE * 0.95
		else:
			piece.rotation_degrees = Vector3(0, 90, 78)
			piece.translation = Vector3(-0.10, 0.0, 0.02)
			piece.scale = Vector3.ONE * 0.8
		_held.add_child(piece)
		_head.add_child(_held)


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


# Pose parada, para fotos: t escolhe o momento do passo
func freeze(t = 0.0):
	playing = false
	_time = t
	_spin = facing
	_apply()


func _apply():
	var blink = fmod(_time, 3.1) < 0.12 and playing
	_face["Eyes"].visible = not (blink or happy)
	_face["EyesShut"].visible = blink or happy
	_face["Smile"].visible = _held_model == "" and not (happy or pose in [Pose.RUN, Pose.TROT])
	_face["Open"].visible = not _face["Smile"].visible
	_pivot.rotation.y = _spin
	_body.rotation = Vector3()
	_body.translation = Vector3()
	_body.scale = Vector3.ONE
	_head.rotation = Vector3(look.y, look.x, 0)
	var wag = 0.55 * sin(_time * 15.0) if happy or pose == Pose.TROT else 0.12 * sin(_time * 3.0)
	_tail.rotation = Vector3(0, 0, wag)
	var swing = [0.0, 0.0, 0.0, 0.0]
	match pose:
		Pose.STAND:
			_body.scale.y = 1.0 + 0.008 * sin(_time * 2.6)
		Pose.SIT:
			# A garupa no chão e as patas da frente em pé
			_body.rotation.x = -0.60
			_body.translation = Vector3(0, -0.075, 0.05)
			_head.rotation.x += 0.56
			swing = [0.60, 0.60, 1.35, 1.35]
			_tail.rotation.x = -1.0
		Pose.RUN:
			# Galope: as da frente e as de trás em par, com o corpo subindo e descendo
			var t = _time * 17.0
			_body.translation.y = 0.05 + 0.07 * abs(sin(t * 0.5 + 0.4))
			_body.rotation.x = 0.13 * sin(t)
			_head.rotation.x -= 0.10 * sin(t)
			swing = [0.95 * sin(t), 0.95 * sin(t - 0.5), -0.95 * sin(t), -0.95 * sin(t + 0.5)]
			_tail.rotation.x = 0.7
		Pose.TROT:
			var t = _time * 12.0
			_body.translation.y = 0.03 * abs(sin(t))
			swing = [0.5 * sin(t), -0.5 * sin(t), -0.5 * sin(t), 0.5 * sin(t)]
	for i in range(4):
		_legs[i].rotation.x = -swing[i]
