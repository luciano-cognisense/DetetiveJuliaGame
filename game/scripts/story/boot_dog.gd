extends "res://scripts/story/BeachScene.gd"
# Depois da fase 18 e do palpite: as marcas em volta do banco levam a um cachorro com a bota na boca. Ele foge para a praia.


const SEARCH = Vector3(-0.1, 0, 0.35)
const DOG_AT = Vector3(4.35, 0, 0.15)
const NEAR = Vector3(2.75, 0, 0.35)
const FOLLOW = 1.6
const REVEAL = 4.2
const APPROACH = 6.2
const RUN = 8.8

var _lady
var _dog
var _ball
var _prints


func start():
	length = 12.0
	Sound.set_tracks(["ambience_sea", "stage_2"], 0.5)
	set_place(BOARDWALK)
	_lady = add_lady(["Eyes", "BrowsUp", "Ooh"])
	julia = add_actor(null, SEARCH, 0.6)
	julia.wear(INVESTIGATOR)
	julia.mood = ["Eyes", "BrowsBrave", "Smile"]
	_prints = room.add_footprints(Vector3(0.55, 0, 0.25), Vector3(3.9, 0, 0.30), 12, 0.75)
	hide_all(_prints)
	_dog = add_dog(DOG_AT, -0.75)
	_dog.pose = Dog3D.Pose.SIT
	_dog.look = Vector2(0, -0.15)
	_ball = add_prop("beach_ball", Vector3(5.7, 0, 0.35), 0.4, 0.9)


func play(time):
	if time < REVEAL:
		# A câmera corre junto com as marcas, até quem as deixou
		var pan = smoothstep(FOLLOW, REVEAL - 0.4, time)
		aim(Vector3(lerp(0.3, 1.5, pan), 1.75, 4.5), Vector3(lerp(0.4, 1.7, pan), 0.62, -0.2), 34.0)
		julia.idle_facing = 0.75 + 0.25 * sin(time * 3.2)
	for i in range(_prints.size()):
		if once("print_%d" % i, time, FOLLOW + 0.19 * i):
			_prints[i].visible = true
			Sound.play("step_grass", 0.4)
	if once("reveal", time, REVEAL):
		_lady.idle_facing = 0.7
		Sound.play("treasure")
	if time >= REVEAL and time < APPROACH:
		aim(Vector3(4.1, 1.15, 3.1).linear_interpolate(Vector3(4.15, 1.05, 2.7), (time - REVEAL) / 2.0), DOG_AT + Vector3(0, 0.52, 0), 34.0)
		_dog.look = Vector2(0.30 * sin((time - REVEAL) * 3.0), -0.12)
	# Bem devagar, passo a passo
	walk(julia, [SEARCH, Vector3(1.2, 0, 0.4)], APPROACH, APPROACH + 0.7, time)
	walk(julia, [Vector3(1.2, 0, 0.4), NEAR], APPROACH + 1.2, APPROACH + 1.9, time)
	if time >= APPROACH and time < RUN:
		aim(Vector3(2.6, 1.7, 4.9), Vector3(2.7, 0.62, -0.1), 35.0)
		julia.idle_facing = 1.2
	if once("careful", time, APPROACH):
		julia.mood = ["Eyes", "BrowsUp", "Smile"]
		_dog.look = Vector2(-0.35, -0.1)
	if once("alert", time, APPROACH + 1.9):
		_dog.pose = Dog3D.Pose.STAND
		_dog.look = Vector2(-0.35, 0.05)
		Sound.play("growl", 0.8)
	if once("run", time, RUN):
		Sound.play("bark")
		Sound.set_tracks(["ambience_sea", "chase_2"], 0.7)
		_dog.look = Vector2()
		julia.mood = ["Eyes", "BrowsUp", "Ooh"]
		julia.bump()
		_lady.mood = ["Eyes", "BrowsUp", "Open"]
	if time >= RUN:
		aim(Vector3(3.4, 1.85, 5.4), Vector3(3.6, 0.65, -0.2), 37.0)
	run(_dog, [DOG_AT, Vector3(6.0, 0, 0.45), Vector3(10.4, 0, 1.0)], RUN, RUN + 2.0, time)
	if time >= RUN + 0.3:
		# A bola que estava no caminho sai quicando
		var fly = time - RUN - 0.3
		_ball.translation = Vector3(5.7 - fly * 0.9, 0.9 * abs(sin(fly * 4.2)) * exp(-fly * 0.7), 0.35 + fly * 0.35)
		_ball.rotation = Vector3(fly * 3.0, 0, fly * 4.0)
	if once("bounce", time, RUN + 0.3):
		Sound.play("bump_2", 0.8)
	if time >= RUN + 1.0:
		var direction = Vector3(6.4, 0, 0.6)
		if once("chase", time, RUN + 1.0):
			julia.mood = null
			julia.pose = Julia3D.Pose.SLIDE
			julia.facing = atan2(direction.x, direction.z)
			Sound.play("slide_away")
		var along = clamp((time - RUN - 1.0) / 1.6, 0.0, 1.0)
		julia.translation = NEAR + direction * along * along
