extends "res://scripts/story/MuseumScene.gd"
# Depois da fase 18 e do palpite: na sala do espaço, a dama de mármore vem andando. Atrás dela, empurrando, um robô de limpeza!
# Ele leva o maior susto e foge.


const JULIA_AT = Vector3(-1.55, 0, 0.45)
const FROM = Vector3(4.4, 0, -0.35)
const STOP_AT = Vector3(1.05, 0, -0.35)
const ARRIVE = 1.7
const HALT = 5.0
const PEEK = 5.6
const STARE = 7.4
const RUN = 8.8

var _statue
var _robot


func start():
	length = 12.2
	Sound.set_tracks(["ambience_museum", "stage_4"], 0.5)
	set_place(SPACE)
	julia = add_actor(null, Vector3(-4.9, 0, 0.6))
	julia.wear(INVESTIGATOR)
	_statue = add_statue("statue_lady", FROM, -0.5)
	_robot = add_robot(FROM + Vector3(REACH, 0, 0), -PI / 2)


func play(time):
	walk(julia, [Vector3(-4.9, 0, 0.6), JULIA_AT], 0.1, ARRIVE, time)
	if once("arrive", time, ARRIVE):
		julia.idle_facing = 0.6
	push(_robot, _statue, FROM, STOP_AT, ARRIVE + 0.2, HALT, time)
	for i in range(2):
		if once("scrape_%d" % i, time, ARRIVE + 0.4 + 1.4 * i):
			Sound.play("scrape", 0.8)
	if time < HALT:
		# De longe só se vê a estátua: quem empurra ainda está fora do quadro
		var screen = room.get_viewport().size
		var edge = 5.25 * tan(deg2rad(17.0)) * screen.x / screen.y
		var middle = min(-1.05, _statue.translation.x + 0.28 - edge)
		aim(Vector3(middle, 1.75, 4.9), Vector3(middle, 1.0, -0.3), 34.0)
	if once("see", time, ARRIVE + 1.9):
		julia.mood = ["Eyes", "BrowsUp", "Ooh"]
		julia.bump()
	# Uma cabecinha aparece atrás do mármore
	if time >= HALT and time < STARE:
		aim(Vector3(1.45, 1.35, 3.6).linear_interpolate(Vector3(1.60, 1.15, 2.7), (time - HALT) / 2.4), Vector3(1.55, 0.70, -0.2), 34.0)
	roll(_robot, [STOP_AT + Vector3(REACH, 0, 0), STOP_AT + Vector3(0.80, 0, 0.45)], PEEK, PEEK + 0.6, time)
	if once("peek", time, PEEK + 0.65):
		_robot.facing = -0.25
		_robot.look = Vector2(0.0, -0.1)
		Sound.play("robot_beep", 0.8)
	if once("notice", time, PEEK + 1.3):
		_robot.facing = -0.8
	if time >= STARE:
		aim(Vector3(0.1, 1.8, 5.4), Vector3(0.15, 0.85, -0.3), 37.0)
	if once("stare", time, STARE):
		_robot.facing = -1.0
		_robot.mood = ["EyesBig", "Ooh"]
		julia.mood = ["Eyes", "BrowsUp", "Open"]
		julia.idle_facing = 0.9
		julia.bump()
		Sound.play("treasure")
	if once("run", time, RUN):
		_robot.mood = null
		julia.mood = ["Eyes", "BrowsBrave", "Smile"]
		Sound.set_tracks(["ambience_museum", "chase_4"], 0.7)
		Sound.play("robot_scared")
	roll(_robot, [STOP_AT + Vector3(0.80, 0, 0.45), Vector3(3.0, 0, 0.7), Vector3(8.4, 0, 0.9)], RUN + 0.3, RUN + 2.0, time, Robot3D.Pose.RUN)
	if once("chase", time, RUN + 1.2):
		julia.mood = null
		Sound.play("slide_away")
	glide_away(julia, JULIA_AT, Vector3(8.8, 0, 0.9), RUN + 1.2, time, 1.9)
