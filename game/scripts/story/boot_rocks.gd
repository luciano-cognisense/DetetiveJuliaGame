extends "res://scripts/story/BeachScene.gd"
# Depois da fase 6: a bota nas pedras. Enquanto a Júlia procura o par dela, alguém leva a bota embora.


const SPOT = Vector3(1.15, 0, 0.1)
const STAND = Vector3(0.15, 0, 0.05)
const SEARCH = Vector3(-1.45, 0, -0.35)
const CORNER = Vector3(1.35, 0.1, -1.75)
const HIDEOUT = Vector3(2.6, 0.1, -2.1)
const ARRIVE = 1.7
const WHERE = 2.5
const TURN = 4.6
const SNATCH = 6.0
const NOTICE = 7.2
const PRINTS = 8.2
const LEAVE = 10.2

var _boot
var _prints


func start():
	length = 11.8
	Sound.set_tracks(["ambience_sea", "stage_2"], 0.6)
	set_place(ROCKS)
	_boot = add_prop("boot", SPOT, 0.5, 1.0)
	julia = add_actor(null, Vector3(-4.4, 0, 0.5))
	julia.wear(INVESTIGATOR)
	_prints = room.add_footprints(Vector3(1.45, 0, 0.35), Vector3(5.6, 0, 1.0), 12, 0.75)
	hide_all(_prints)


func play(time):
	if time < TURN:
		aim(Vector3(0.6, 1.7, 4.7), Vector3(0.45, 0.72, -0.3), 34.0)
	walk(julia, [Vector3(-4.4, 0, 0.5), STAND], 0.0, ARRIVE, time)
	if once("arrive", time, ARRIVE):
		julia.idle_facing = 0.75
		julia.mood = ["Eyes", "BrowsUp", "Ooh"]
		julia.bump()
		Sound.play("tap")
	# Uma bota, e a outra?
	if once("where", time, WHERE):
		think_boot(Vector3(-0.55, 1.52, 0.0), 0.50, [picture("boot", 0.30, -0.20, 0.95, GHOST), picture("cross", 0.32, 0.04, 0.36)])
		julia.mood = ["Eyes", "BrowsBrave", "Smile"]
		Sound.play("swipe")
	if once("turn", time, TURN):
		drop_balloon()
	walk(julia, [STAND, SEARCH], TURN, TURN + 0.9, time)
	if once("search", time, TURN + 0.9):
		julia.idle_facing = -0.55
	if time >= TURN and time < NOTICE:
		aim(Vector3(0.5, 1.75, 5.2), Vector3(0.35, 0.70, -0.4), 36.0)
		if time > TURN + 1.0:
			julia.idle_facing = -0.55 + 0.35 * sin((time - TURN) * 3.0)
	if once("splash", time, SNATCH - 0.35):
		Sound.play("splash", 0.7)
	if time >= SNATCH:
		# Num pulo a bota some atrás da pedra
		var t = clamp((time - SNATCH) / 0.8, 0.0, 1.0)
		_boot.translation = arc(SPOT, CORNER, t / 0.7, 0.30) if t < 0.7 else CORNER.linear_interpolate(HIDEOUT, (t - 0.7) / 0.3)
		_boot.rotation.z = -1.2 * t
		_boot.visible = t < 1.0
	if once("snatch", time, SNATCH):
		Sound.play("slide_away", 0.8)
	if once("notice", time, NOTICE):
		julia.idle_facing = 0.8
		julia.mood = ["Eyes", "BrowsUp", "Ooh"]
		julia.bump()
		Sound.play("blocked")
	if time >= NOTICE:
		aim(Vector3(0.7, 1.95, 4.9), Vector3(0.75, 0.55, 0.0), 35.0)
	walk(julia, [SEARCH, STAND], NOTICE + 0.35, PRINTS, time)
	for i in range(_prints.size()):
		if once("print_%d" % i, time, PRINTS + 0.1 * i):
			_prints[i].visible = true
			Sound.play("step_grass", 0.4)
	if once("read", time, PRINTS):
		julia.idle_facing = 0.9
	if once("idea", time, PRINTS + 0.9):
		var paw = ClayKit.piece("pawprint", Vector3(0, 0.04, 0.14), 0.0, 1.9)
		paw.rotation = Vector3(PI / 2, 0, 0.15)
		think(Vector3(-0.55, 1.52, 0.0), 0.46, [paw])
		julia.mood = ["Eyes", "BrowsBrave", "Smile"]
		Sound.play("new_item")
	if time >= LEAVE:
		var direction = Vector3(5.6, 0, 1.1)
		if once("leave", time, LEAVE):
			drop_balloon()
			julia.pose = Julia3D.Pose.SLIDE
			julia.facing = atan2(direction.x, direction.z)
			Sound.play("slide_away")
		var along = clamp((time - LEAVE) / 1.5, 0.0, 1.0)
		julia.translation = STAND + direction * along * along
