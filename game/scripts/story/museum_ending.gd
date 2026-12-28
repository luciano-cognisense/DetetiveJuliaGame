extends "res://scripts/story/MuseumScene.gd"
# O final. O robô só queria limpar embaixo das estátuas, e depois esquecia onde elas ficavam. A Júlia cola uma estrela no
# lugar de cada uma, e ele acerta todas. De manhã o museu abre, e uma estátua pisca para a Júlia.


const SAD = 1.8
const TELL_1 = 3.4
const TELL_2 = 6.4
const IDEA = 9.4
const HAPPY = 11.0
const STICK = 13.0
const PUSH = 17.6
const DONE = 24.4
const DAY = 26.8
const LOOK_BACK = 31.4
const WINK = 33.2
const SURPRISE = 35.2
const SPOTS = [Vector3(-1.75, 0, -0.75), Vector3(0.35, 0, -0.75), Vector3(2.45, 0, -0.75)]
const STATUES = ["statue_lady", "statue_sage", "statue_cat"]
# De que lado cada estátua chega
const COMES_FROM = [Vector3(-6.2, 0, -0.75), Vector3(6.6, 0, -0.75), Vector3(6.6, 0, -0.75)]
# A do meio vai primeiro, para nenhuma passar por cima de outra
const ORDER = [1, 2, 0]

var _robot
var _guard
var _restorer
var _stars = []
var _statues = []
var _friends = []


func start():
	length = 38.6
	cuts = [STICK, DAY]
	Sound.set_tracks(["ambience_museum", "chase_4"], 0.6)
	set_place(SPACE)
	_robot = add_robot(Vector3(1.05, 0, -0.1), -0.6)
	julia = add_actor(null, Vector3(-5.6, 0, 0.6))
	julia.wear(INVESTIGATOR)


func play(time):
	if time < STICK:
		_play_talk(time)
	elif time < DAY:
		_play_stars(time)
	else:
		_play_morning(time)


func _play_talk(time):
	var beside = Vector3(-0.75, 0, 0.35)
	aim(Vector3(0.35, 1.75, 5.2), Vector3(0.35, 1.0, -0.3), 36.0)
	if once("corner", time, 0.0):
		_robot.mood = ["EyesBig", "Ooh"]
	walk(julia, [Vector3(-5.6, 0, 0.6), beside], 0.1, 1.6, time, Julia3D.Pose.SLIDE)
	if once("arrive", time, 1.65):
		julia.idle_facing = 0.85
		julia.mood = ["Eyes", "BrowsUp", "Ooh"]
		Sound.play("step_crystal")
		Sound.set_tracks(["ambience_museum", "stage_4"], 0.6)
	# Não tem mais para onde correr, e ele não é malvado
	if once("sad", time, SAD):
		_robot.mood = ["EyesSad", "Sad"]
		_robot.look = Vector2(0, 0.18)
		Sound.play("robot_sad")
	if once("soft", time, SAD + 0.8):
		julia.mood = ["Eyes", "BrowsUp", "Smile"]
	# Ele só queria deixar tudo brilhando, até embaixo das estátuas
	if once("tell_1", time, TELL_1):
		_robot.mood = ["Eyes", "Smile"]
		_robot.look = Vector2()
		_robot.hold("duster")
		think(Vector3(1.75, 1.78, -0.2), 0.84, [statue_picture("statue_lady", -0.36, 0.56), picture("duster", 0.20, -0.16, 1.15, null, -0.3), star_picture(0.50, 0.26, 0.40), star_picture(0.06, 0.34, 0.30)])
		Sound.play("robot_beep", 0.8)
	if once("sweep", time, TELL_1 + 1.0):
		_robot.sweeping = true
		Sound.play("vacuum", 0.6)
	# Mas depois esquecia o lugar de cada uma
	if once("tell_2", time, TELL_2):
		_robot.sweeping = false
		_robot.hold("")
		_robot.mood = ["EyesSad", "Ooh"]
		think(Vector3(1.75, 1.78, -0.2), 0.84, [spot_picture(-0.34, 0.02, 0.44), spot_picture(0.34, 0.02, 0.44), statue_picture("statue_lady", 0.0, 0.52, GHOST)])
		julia.mood = ["Eyes", "BrowsSad", "Ooh"]
		Sound.play("robot_sad", 0.8)
	if once("idea", time, IDEA):
		julia.mood = ["Eyes", "BrowsUp", "Open"]
		think(Vector3(0.05, 1.70, 0.1), 0.56, [star_picture(0.0, 0.03, 0.95)])
		Sound.play("new_item")
	if once("happy", time, HAPPY):
		julia.mood = null
		julia.pose = Julia3D.Pose.CHEER
		_robot.mood = null
		_robot.happy = true
		_robot.facing = -0.35
		Sound.play("robot_happy")


# Uma estrela no lugar de cada estátua
func _play_stars(time):
	if once("hall", time, STICK):
		Sound.set_tracks(["ambience_museum", "stage_4"], 0.7)
		set_place(HALL)
		for at in SPOTS:
			add_prop("spot", at, 0.0, 1.1)
			var star = add_prop("sticker", at + Vector3(0, 0.075, 0), 0.0, 0.95)
			star.visible = false
			_stars.append(star)
		for i in range(3):
			_statues.append(add_statue(STATUES[i], COMES_FROM[i], 0.0))
		_robot = add_robot(Vector3(-4.6, 0, 0.9), PI / 2)
		julia = add_actor(null, Vector3(-4.0, 0, 0.35))
		julia.wear(["outfit_detective", "hat", "hand_star"])
	aim(Vector3(0.35, 2.15, 5.9), Vector3(0.35, 0.85, -0.5), 37.0)
	for i in range(3):
		var at = STICK + 0.3 + 1.2 * i
		var from = Vector3(-4.0, 0, 0.35) if i == 0 else SPOTS[i - 1] + Vector3(-0.15, 0, 1.05)
		walk(julia, [from, SPOTS[i] + Vector3(-0.15, 0, 1.05)], at, at + 0.75, time)
		if once("star_%d" % i, time, at + 0.85):
			julia.bump()
			_stars[i].visible = true
			burst(SPOTS[i] + Vector3(0, 0.3, 0), Color("ffc22e"), 12)
			Sound.play("tap")
	roll(_robot, [Vector3(-4.6, 0, 0.9), Vector3(-2.5, 0, 0.85)], STICK + 0.6, STICK + 1.8, time)
	if once("watch", time, STICK + 1.9):
		_robot.facing = 0.9
	if once("aside", time, PUSH - 0.6):
		julia.wear(["outfit_detective", "hat"])
	walk(julia, [SPOTS[2] + Vector3(-0.15, 0, 1.05), Vector3(0.55, 0, 0.95)], PUSH - 0.6, PUSH + 0.3, time)
	if once("turn", time, PUSH + 0.4):
		julia.idle_facing = 0.6
		julia.mood = ["Eyes", "BrowsUp", "Smile"]
	# O robô lê a estrela e acerta
	for k in range(3):
		var i = ORDER[k]
		var at = PUSH + 2.15 * k
		push(_robot, _statues[i], COMES_FROM[i], SPOTS[i], at, at + 1.75, time)
		if once("scrape_%d" % k, time, at + 0.1):
			Sound.play("scrape", 0.7)
		if once("right_%d" % k, time, at + 1.8):
			burst(SPOTS[i] + Vector3(0, 1.3, 0.3), [Color("ff9db0"), Color("7fd8c8"), Color("b98cf0")][k], 20)
			Sound.play("robot_beep" if k < 2 else "robot_happy", 0.9)
	if once("last", time, PUSH + 4.1):
		julia.idle_facing = -0.5
	if once("done", time, DONE - 0.2):
		_robot.happy = true
		_robot.facing = 0.4
		julia.mood = null
		julia.pose = Julia3D.Pose.CHEER
		julia.idle_facing = 0.0
		Sound.play("medal_gold")


# De manhã, com o museu aberto
func _play_morning(time):
	if once("day", time, DAY):
		Sound.set_tracks(["stage_4"], 0.7)
		_morning = true
		set_place(HALL)
		_statues.clear()
		for i in range(3):
			add_prop("spot", SPOTS[i], 0.0, 1.1)
			_statues.append(add_statue(STATUES[i], SPOTS[i], 0.0))
		_guard = add_actor("guard", Vector3(3.55, 0, -0.15), -0.3)
		_restorer = add_actor("restorer", Vector3(-2.95, 0, -0.2), 0.3)
		# As visitas são os amigos dos outros casos
		for who in [["dad", Vector3(1.30, 0, 0.0)], ["clown", Vector3(2.35, 0, 0.35)], ["acrobat", Vector3(-0.62, 0, 0.30)]]:
			_friends.append(add_actor(who[0], who[1], 0.0))
		_friends[1].wear(["outfit_clown", "hat_nose"])
		julia = add_actor(null, Vector3(0.30, 0, 0.55))
		julia.wear(["outfit_detective", "hat"])
		_robot = add_robot(Vector3(-1.45, 0, 0.75), 0.2, "sticker")
		for actor in _friends + [julia, _guard, _restorer]:
			actor.pose = Julia3D.Pose.CHEER
		_robot.happy = true
		Sound.play("applause")
	if time < LOOK_BACK:
		aim(Vector3(0.35, 1.95, 6.0).linear_interpolate(Vector3(0.35, 1.8, 5.3), smoothstep(DAY, LOOK_BACK, time)), Vector3(0.35, 1.05, -0.4), 37.0)
	for i in range(3):
		if once("confetti_%d" % i, time, DAY + 0.8 + 0.8 * i):
			burst(Vector3([-1.2, 1.9, 0.4][i], 1.9, 0.4), [Color("ff9db0"), Color("b98cf0"), Color("7fd8c8")][i], 28)
	# A turma vai ver o resto do museu, e a Júlia fica
	if once("go", time, LOOK_BACK - 1.5):
		for actor in _friends + [_guard, _restorer]:
			actor.pose = Julia3D.Pose.IDLE
		julia.pose = Julia3D.Pose.IDLE
		_robot.happy = false
	var starts = [Vector3(1.30, 0, 0.0), Vector3(2.35, 0, 0.35), Vector3(-0.62, 0, 0.30)]
	for i in range(3):
		walk(_friends[i], [starts[i], Vector3(7.5 + i * 0.7, 0, 0.6)] if i < 2 else [starts[i], Vector3(-0.62, 0, 1.0), Vector3(7.0, 0, 1.1)], LOOK_BACK - 1.4 + 0.15 * i, LOOK_BACK + 0.8 + 0.15 * i, time)
	if once("back", time, LOOK_BACK):
		julia.translation = Vector3(-0.75, 0, 0.15)
		julia.idle_facing = -0.55
		julia.mood = ["Eyes", "BrowsUp", "Smile"]
		_robot.visible = false
		_restorer.visible = false
		on_stage(_restorer, false)
	if time >= LOOK_BACK:
		aim(Vector3(-1.15, 1.75, 3.7).linear_interpolate(Vector3(-1.2, 1.72, 3.2), (time - LOOK_BACK) / 4.0), Vector3(-1.25, 1.22, -0.5), 34.0)
	if time >= WINK - 0.6 and time < SURPRISE:
		aim(Vector3(-1.45, 1.70, 2.3), Vector3(-1.45, 1.28, -0.5), 34.0)
	# Será que foi impressão?
	if once("wink", time, WINK):
		wink(_statues[0], true)
		burst(SPOTS[0] + Vector3(0.3, 1.75, 0.3), Color("fff0b8"), 8)
		Sound.play("twinkle")
	if once("unwink", time, WINK + 0.9):
		wink(_statues[0], false)
	if once("surprise", time, SURPRISE):
		julia.idle_facing = 0.0
		julia.mood = ["Eyes", "BrowsUp", "Ooh"]
		julia.bump()
	if once("smile", time, SURPRISE + 1.2):
		julia.mood = ["EyesShut", "BrowsUp", "Open"]
		Sound.play("treasure", 0.7)
