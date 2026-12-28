extends "res://scripts/story/MuseumScene.gd"
# Abertura do Mundo 4: de noite, no museu, o vigia mostra à Júlia um lugar vazio. A estátua foi parar em outro canto.


const ARRIVE = 2.0
const POINT = 2.8
const EMPTY = 3.8
const PAN = 6.4
const BACK_AT = 9.0
const DRESS = 10.2
const LEAVE = 12.2
const JULIA_AT = Vector3(-1.45, 0, 0.35)
const GUARD_AT = Vector3(-0.15, 0, -0.55)
const SPOT = Vector3(1.05, 0, -0.55)
const CORNER = Vector3(5.6, 0, -0.95)

var _guard


func start():
	length = 13.8
	Sound.set_tracks(["ambience_museum", "stage_4"], 0.6)
	set_place(HALL)
	add_prop("spot", SPOT, 0.0, 1.1)
	add_statue("statue_sage", Vector3(-2.75, 0, -0.95), 0.25)
	add_statue("statue_lady", CORNER, 2.5)
	_guard = add_actor("guard", GUARD_AT, 0.35)
	_guard.pose = Julia3D.Pose.SAD
	julia = add_actor(null, Vector3(-4.9, 0, 0.5))
	julia.wear(["outfit_coral"])


func play(time):
	if time < EMPTY or time >= BACK_AT:
		aim(Vector3(-0.2, 1.8, 5.5), Vector3(-0.2, 1.05, -0.4), 36.0)
	walk(julia, [Vector3(-4.9, 0, 0.5), JULIA_AT], 0.2, ARRIVE, time)
	if once("arrive", time, ARRIVE):
		julia.idle_facing = 0.75
		julia.mood = ["Eyes", "BrowsUp", "Smile"]
		_guard.pose = Julia3D.Pose.IDLE
		_guard.idle_facing = -0.5
		_guard.mood = ["Eyes", "BrowsSad", "Ooh"]
	# Aponta para o lugar vazio
	if once("point", time, POINT):
		_guard.idle_facing = 0.35
		_guard.mood = ["Eyes", "BrowsSad", "Sad"]
		_guard.freeze([Vector2(0.12, 0.1), Vector2(1.05, 0.55)])
		julia.mood = ["Eyes", "BrowsUp", "Ooh"]
		Sound.play("blocked", 0.7)
	if time >= EMPTY and time < PAN:
		aim(Vector3(0.75, 1.75, 4.3).linear_interpolate(Vector3(0.95, 1.65, 3.7), (time - EMPTY) / 2.6), Vector3(0.9, 0.85, -0.5), 34.0)
	if once("missing", time, EMPTY + 0.5):
		think(Vector3(1.12, 1.55, -0.45), 0.52, [statue_picture("statue_lady", 0.0, 0.60, GHOST)])
		Sound.play("swipe")
	# A câmera corre o salão e acha a estátua no canto errado, virada para o lado errado
	if time >= PAN and time < BACK_AT:
		var t = smoothstep(PAN, PAN + 1.3, time)
		aim(Vector3(0.95, 1.65, 3.7).linear_interpolate(Vector3(5.3, 1.75, 3.6), t), Vector3(0.9, 0.85, -0.5).linear_interpolate(CORNER + Vector3(-0.1, 1.0, 0), t), 34.0)
	if once("drop", time, PAN):
		drop_balloon()
	if once("found", time, PAN + 1.2):
		Sound.play("treasure")
	if once("puzzled", time, BACK_AT):
		_guard.playing = true
		_guard.idle_facing = -0.4
		_guard.mood = ["Eyes", "BrowsSad", "Ooh"]
		_guard.bump()
		julia.mood = ["Eyes", "BrowsBrave", "Smile"]
		julia.idle_facing = 0.35
		think(Vector3(-1.35, 1.78, 0.2), 0.40, ["magnifier"])
		Sound.play("new_item")
	if once("dress", time, DRESS):
		drop_balloon()
		julia.mood = null
		julia.wear(INVESTIGATOR)
		julia.pose = Julia3D.Pose.CHEER
		_guard.mood = ["Eyes", "BrowsUp", "Smile"]
		burst(JULIA_AT + Vector3(0, 0.7, 0.2), Color("ffc935"))
		Sound.play("wear_on")
	if once("leave", time, LEAVE):
		_guard.idle_facing = 0.6
		Sound.play("slide_away")
	glide_away(julia, JULIA_AT, Vector3(6.6, 0, 1.0), LEAVE, time)
