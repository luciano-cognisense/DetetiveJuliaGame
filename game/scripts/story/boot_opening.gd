extends "res://scripts/story/BeachScene.gd"
# Abertura do Mundo 2: passeio de bicicleta com o pai no deque. Lá embaixo, nas pedras, há uma bota sozinha.


const LANE = 0.35
const STOP = 3.0
const PEEK = 3.9
const LOOK_DOWN = 5.2
const FACE = 7.6
const DRESS = 9.2
const LEAVE = 10.9
const RAIL = Vector3(0.75, 0, -1.05)
const LONE_BOOT = Vector3(1.05, -0.62, -3.35)

var _dad
var _bike


func start():
	length = 12.6
	Sound.set_tracks(["ambience_sea", "theme"], 0.6)
	set_place(DECK)
	_bike = add_bike(Vector3(-5.2, 0, LANE), PI / 2)
	julia = Julia3D.new()
	julia.wear(["outfit_coral"])
	julia.translation = Vector3(0, 0.19, -0.19)
	julia.mood = ["Eyes", "BrowsUp", "Open"]
	_bike.add_child(julia)
	_dad = add_actor("dad", Vector3(-6.6, 0, -0.45))
	# A pedra chata onde a bota ficou
	var rock = add_prop("boulder_2", LONE_BOOT + Vector3(0.05, -0.95, 0.05), 0.3, 1.9)
	rock.scale.y = 1.12
	add_prop("boot", LONE_BOOT + Vector3(0, 0.02, 0), 0.75, 0.95)


func play(time):
	var ride = smoothstep(0.0, 1.0, time / STOP) * 0.6 + clamp(time / STOP, 0.0, 1.0) * 0.4
	if time < PEEK + 0.1:
		aim(Vector3(lerp(-2.6, 0.7, ride), 1.75, 5.6), Vector3(lerp(-3.0, 0.4, ride), 0.85, -0.3), 36.0)
	if time < STOP:
		_bike.translation.x = lerp(-5.2, 0.0, ride)
		pedal(julia, time)
	walk(_dad, [Vector3(-6.6, 0, -0.45), Vector3(-1.35, 0, -0.35)], 0.0, STOP + 0.5, time)
	if once("bell", time, 0.7):
		Sound.play("bike_bell")
	if once("off", time, STOP + 0.25):
		_bike.remove_child(julia)
		room.add_child(julia)
		julia.translation = _bike.translation + Vector3(0.45, 0, -0.35)
		julia.playing = true
		julia.mood = null
		julia.idle_facing = 1.2
		Sound.play("tap")
	walk(julia, [Vector3(0.45, 0, 0.0), RAIL], STOP + 0.4, PEEK, time)
	if once("peek", time, PEEK):
		# De costas, debruçada no guarda-corpo
		julia.idle_facing = 2.75
		_dad.idle_facing = 0.5
	if time >= PEEK + 0.1 and time < LOOK_DOWN:
		aim(Vector3(1.7, 1.9, 3.1), Vector3(0.75, 0.6, -1.3), 34.0)
	if once("spotted", time, PEEK + 0.75):
		julia.bump()
		Sound.play("swipe")
	if time >= LOOK_DOWN and time < FACE:
		# O que ela vê: uma bota só, em cima da pedra
		var near = smoothstep(LOOK_DOWN, FACE, time)
		aim(Vector3(0.75, 1.75, -1.0).linear_interpolate(Vector3(0.85, 1.05, -1.75), near), LONE_BOOT + Vector3(0, 0.16, 0), 34.0)
	if once("boot", time, LOOK_DOWN + 0.3):
		Sound.play("treasure")
	if once("face", time, FACE):
		julia.idle_facing = 0.25
		julia.mood = ["Eyes", "BrowsUp", "Ooh"]
		_dad.mood = ["Eyes", "BrowsUp", "Smile"]
	if time >= FACE:
		aim(Vector3(0.5, 1.75, 4.6), Vector3(0.05, 0.95, -0.6), 34.0)
	if once("idea", time, FACE + 0.5):
		think(Vector3(1.55, 1.62, -0.8), 0.42, ["magnifier"])
		julia.mood = ["Eyes", "BrowsBrave", "Smile"]
		Sound.play("new_item")
	if once("dress", time, DRESS):
		drop_balloon()
		julia.mood = null
		julia.wear(INVESTIGATOR)
		julia.pose = Julia3D.Pose.CHEER
		_dad.pose = Julia3D.Pose.CHEER
		_dad.mood = null
		burst(julia.translation + Vector3(0, 0.7, 0.2), Color("ff9db0"))
		Sound.play("wear_on")
	if time >= LEAVE:
		var direction = Vector3(4.6, 0, 0.5)
		if once("leave", time, LEAVE):
			julia.pose = Julia3D.Pose.SLIDE
			julia.facing = atan2(direction.x, direction.z)
			_dad.pose = Julia3D.Pose.IDLE
			_dad.idle_facing = 0.9
			Sound.play("slide_away")
		var along = clamp((time - LEAVE) / 1.5, 0.0, 1.0)
		julia.translation = RAIL + direction * along * along * 1.1
