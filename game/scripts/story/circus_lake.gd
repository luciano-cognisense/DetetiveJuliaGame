extends "res://scripts/story/CircusScene.gd"
# Depois da fase 18 e do palpite: no lago congelado, o coelho passa com outra cenoura. Ele vê a Júlia e dispara pelo gelo.


const JULIA_AT = Vector3(-1.3, 0, 0.45)
const STOP_AT = Vector3(1.75, 0, 0.1)
const ARRIVE = 1.8
const SEE = 4.2
const STARE = 6.4
const RUN = 8.0

var _rabbit
var _prints


func start():
	length = 11.4
	Sound.set_tracks(["ambience_snow", "stage_3"], 0.5)
	set_place(LAKE)
	julia = add_actor(null, Vector3(-4.8, 0, 0.6))
	julia.wear(INVESTIGATOR)
	_rabbit = add_rabbit(Vector3(-5.8, 0, -0.7), PI / 2, "carrot")


func play(time):
	if time < SEE:
		aim(Vector3(0.2, 1.75, 5.2), Vector3(0.2, 0.85, -0.3), 36.0)
	# Escorrega ao pisar no gelo
	walk(julia, [Vector3(-4.8, 0, 0.6), JULIA_AT], 0.1, ARRIVE, time, Julia3D.Pose.SLIDE)
	if once("arrive", time, ARRIVE):
		julia.idle_facing = 0.3
		julia.bump()
		Sound.play("step_crystal")
	hop(_rabbit, [Vector3(-5.8, 0, -0.7), Vector3(-0.4, 0, -0.75), STOP_AT], ARRIVE + 0.2, SEE - 0.2, time, Rabbit3D.Pose.TROT)
	for i in range(4):
		if once("hop_%d" % i, time, ARRIVE + 0.4 + 0.48 * i):
			Sound.play("boing", 0.35 + 0.08 * i)
	if once("see", time, SEE):
		julia.idle_facing = 1.1
		julia.mood = ["Eyes", "BrowsUp", "Ooh"]
		_rabbit.pose = Rabbit3D.Pose.STAND
		_rabbit.facing = 0.15
		_rabbit.chewing = false
		Sound.play("treasure")
	if time >= SEE and time < STARE:
		aim(Vector3(1.7, 1.15, 2.9).linear_interpolate(Vector3(1.72, 1.05, 2.4), (time - SEE) / 2.2), STOP_AT + Vector3(0, 0.44, 0), 32.0)
		_rabbit.look = Vector2(0.35 * sin((time - SEE) * 3.0), 0.0)
	# Um olha para o outro
	if once("stare", time, STARE):
		_rabbit.facing = -1.0
		_rabbit.look = Vector2()
		julia.mood = ["Eyes", "BrowsBrave", "Smile"]
	if time >= STARE:
		aim(Vector3(0.6, 1.8, 5.4), Vector3(0.7, 0.75, -0.2), 37.0)
	if once("run", time, RUN):
		Sound.set_tracks(["ambience_snow", "chase_3"], 0.7)
		Sound.play("boing")
		julia.mood = ["Eyes", "BrowsUp", "Open"]
		julia.bump()
	hop(_rabbit, [STOP_AT, Vector3(3.4, 0, 0.5), Vector3(8.4, 0, 1.0)], RUN, RUN + 1.8, time)
	if once("chase", time, RUN + 1.0):
		julia.mood = null
		Sound.play("slide_away")
	glide_away(julia, JULIA_AT, Vector3(8.6, 0, 0.8), RUN + 1.0, time, 1.8)
