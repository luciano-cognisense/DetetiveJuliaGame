extends "res://scripts/story/BeachScene.gd"
# O final, como no roteiro: na barraca de brinquedos, uma galinha de borracha. Quack! O cachorro troca a bota por ela.
# A mulher fica com o par completo e com um amigo novo, e o pai espera no deque com a bicicleta rosa.


const SEE = 2.8
const TAKE = 4.4
const QUACK_1 = 5.6
const QUACK_2 = 7.2
const COME = 8.0
const TRADE = 9.6
const CHEER = 11.0
const RETURN = 13.4
const PAIR = 16.6
const HOME = 20.4
const JULIA_AT = Vector3(-0.65, 0, 0.45)
const DOG_FAR = Vector3(3.4, 0, 0.55)
const DOG_NEAR = Vector3(0.75, 0, 0.55)
const DROP = Vector3(0.10, 0, 1.0)

var _dog
var _vendor
var _boot
var _lady
var _dad
var _balloon_chicken


func start():
	length = 25.5
	cuts = [RETURN, HOME]
	Sound.set_tracks(["ambience_sea", "chase_2"], 0.7)
	set_place(SAND)
	_vendor = add_actor("vendor", Vector3(-2.35, 0, -1.55), 0.3)
	# Penduradas dos dois lados, para o rosto do vendedor aparecer no meio
	for x in [-3.25, -2.92, -1.78, -1.45]:
		add_prop("chicken", Vector3(x, 1.62, -0.62), 0.1, 0.62)
	julia = add_actor(null, Vector3(-6.5, 0, 0.9))
	julia.wear(INVESTIGATOR)
	_dog = add_dog(Vector3(-4.4, 0, 0.75))
	_boot = add_prop("boot", Vector3(0, -5, 0), 0.6, 0.95)


func play(time):
	if time < RETURN:
		_play_stall(time)
	elif time < HOME:
		_play_bench(time)
	else:
		_play_deck(time)


func _play_stall(time):
	if time < SEE:
		var follow = smoothstep(0.0, 2.2, time)
		aim(Vector3(lerp(-2.4, 0.2, follow), 1.8, 5.8), Vector3(lerp(-2.6, 0.2, follow), 0.8, -0.3), 37.0)
	run(_dog, [Vector3(-4.4, 0, 0.75), DOG_FAR], 0.0, 1.8, time)
	walk(julia, [Vector3(-6.5, 0, 0.9), JULIA_AT], 0.2, 2.4, time)
	if once("stop", time, 1.9):
		_dog.facing = 0.9
	if once("arrive", time, 2.4):
		julia.idle_facing = 1.1
		julia.mood = ["Eyes", "BrowsUp", "Ooh"]
		Sound.play("tap")
	# As galinhas penduradas na barraca
	if once("see", time, SEE):
		julia.idle_facing = -0.8
		_vendor.mood = ["Eyes", "BrowsUp", "Smile"]
		_vendor.idle_facing = 0.6
	if time >= SEE and time < TAKE:
		aim(Vector3(-1.3, 1.75, 3.5), Vector3(-1.55, 1.05, -0.5), 36.0)
	if once("idea", time, SEE + 0.5):
		julia.mood = ["Eyes", "BrowsBrave", "Smile"]
		_balloon_chicken = picture("chicken", 0.0, 0.12, 0.85)
		think(Vector3(-0.15, 1.62, 0.1), 0.42, [_balloon_chicken])
		Sound.play("new_item")
	if once("take", time, TAKE):
		drop_balloon()
		julia.wear(["outfit_detective", "hat", "hand_chicken"])
		julia.idle_facing = 0.9
		_hold_up(0.0)
		Sound.play("wear_on")
	if time >= TAKE and time < COME:
		aim(Vector3(1.0, 1.65, 4.9), Vector3(1.1, 0.72, 0.0), 35.0)
	for at in [QUACK_1, QUACK_2]:
		if once("quack_%d" % at, time, at):
			Sound.play("quack")
			burst(JULIA_AT + Vector3(0.35, 0.95, 0.4), Color("ffd22e"), 8)
		if time >= at and time < at + 0.6:
			_hold_up(sin((time - at) * 30.0) * exp(-(time - at) * 6.0))
	# Primeiro ele só vira a cabeça; no segundo, vem correndo
	if once("ears", time, QUACK_1 + 0.25):
		_dog.look = Vector2(-0.75, -0.1)
	if once("turn", time, QUACK_2 + 0.2):
		_dog.look = Vector2()
		_dog.facing = -PI / 2
		_dog.happy = true
	if once("bark", time, QUACK_2 + 0.5):
		Sound.play("bark", 0.8)
	run(_dog, [DOG_FAR, DOG_NEAR], COME, TRADE - 0.4, time, Dog3D.Pose.TROT)
	if time >= COME:
		aim(Vector3(0.35, 1.45, 4.3), Vector3(0.15, 0.62, 0.2), 34.0)
	if once("drop", time, TRADE - 0.3):
		_dog.hold("")
		_dog.pose = Dog3D.Pose.SIT
		_dog.facing = -1.0
		Sound.play("tap")
	if time >= TRADE - 0.3 and time < TRADE + 0.4:
		_boot.translation = arc(DOG_NEAR + Vector3(-0.35, 0.45, 0.2), DROP, clamp((time - TRADE + 0.3) / 0.35, 0.0, 1.0), 0.12)
	if once("trade", time, TRADE + 0.5):
		_dog.hold("chicken")
		julia.wear(["outfit_detective", "hat"])
		julia.playing = true
		julia.mood = ["EyesShut", "BrowsUp", "Smile"]
		julia.idle_facing = 0.6
		Sound.play("quack", 0.7)
	if once("solved", time, CHEER):
		_boot.visible = false
		julia.wear(["outfit_detective", "hat", "hand_boot"])
		julia.pose = Julia3D.Pose.CHEER
		julia.mood = null
		_vendor.pose = Julia3D.Pose.CHEER
		_vendor.mood = null
		burst(JULIA_AT + Vector3(0.3, 1.0, 0.2), Color("ffd22e"), 40)
		Sound.play("medal_gold")


# O braço estendido com a galinha; squeeze é o aperto
func _hold_up(squeeze):
	julia.mood = ["Eyes", "BrowsUp", "Open" if squeeze != 0.0 else "Smile"]
	julia.freeze([Vector2(0.30, 0.05), Vector2(0.25, 1.75 + 0.18 * squeeze)], [Vector2(0.05, 0), Vector2(0.05, 0)], 0.0, 0.04 * squeeze)


func _play_bench(time):
	if once("bench", time, RETURN):
		Sound.set_tracks(["ambience_sea", "stage_2"], 0.7)
		set_place(BOARDWALK)
		_lady = add_lady(["Eyes", "BrowsSad", "Sad"])
		julia = add_actor(null, Vector3(-3.6, 0, 0.5))
		julia.wear(["outfit_detective", "hat", "hand_boot"])
		_dog = add_dog(Vector3(-4.8, 0, 0.75), 0.0, "chicken")
	var beside = Vector3(0.05, 0, 0.1)
	aim(Vector3(0.65, 1.65, 4.8), Vector3(0.55, 0.88, -0.4), 35.0)
	walk(julia, [Vector3(-3.6, 0, 0.5), beside], RETURN + 0.2, RETURN + 1.7, time)
	run(_dog, [Vector3(-4.8, 0, 0.75), Vector3(-0.95, 0, 0.6)], RETURN + 0.3, RETURN + 2.2, time, Dog3D.Pose.TROT)
	if once("give", time, RETURN + 1.8):
		julia.idle_facing = 0.9
		julia.mood = ["Eyes", "BrowsUp", "Smile"]
		_lady.idle_facing = -0.5
		_lady.mood = ["Eyes", "BrowsUp", "Open"]
		_lady.bump()
		_dog.pose = Dog3D.Pose.SIT
		_dog.facing = 0.7
		Sound.play("treasure")
	if once("pair", time, PAIR):
		# O par completo: ela levanta do banco de um pulo
		julia.wear(["outfit_detective", "hat"])
		julia.mood = null
		julia.pose = Julia3D.Pose.CHEER
		_lady.barefoot = false
		_lady.seated = false
		_lady.translation = Vector3(1.0, 0, -0.35)
		_lady.idle_facing = -0.1
		_lady.mood = null
		_lady.pose = Julia3D.Pose.CHEER
		burst(Vector3(1.0, 0.4, 0.0), Color("ff9db0"), 30)
		Sound.play("wear_on")
	# E o cachorro ganha uma amiga
	if once("friend", time, PAIR + 1.4):
		_lady.pose = Julia3D.Pose.IDLE
		_lady.mood = ["EyesShut", "BrowsUp", "Smile"]
		_lady.idle_facing = 0.35
		julia.pose = Julia3D.Pose.IDLE
		julia.idle_facing = 0.7
	run(_dog, [Vector3(-0.95, 0, 0.6), Vector3(0.7, 0, 1.0), Vector3(1.95, 0, 0.25)], PAIR + 1.2, PAIR + 2.3, time, Dog3D.Pose.TROT)
	if once("sit", time, PAIR + 2.4):
		_dog.pose = Dog3D.Pose.SIT
		_dog.facing = -0.6
		_dog.happy = true
		Sound.play("quack", 0.7)


# De volta ao deque: o pai espera com a bicicleta
func _play_deck(time):
	var since = time - HOME
	var beside = Vector3(0.55, 0, 0.35)
	if once("deck", time, HOME):
		Sound.set_tracks(["ambience_sea", "theme"], 0.5)
		set_place(DECK)
		add_bike(Vector3(-0.05, 0, -0.45), PI / 2 - 0.15)
		_dad = add_actor("dad", Vector3(-0.95, 0, -0.05), 0.5)
		julia = add_actor(null, Vector3(4.6, 0, 0.6))
		julia.wear(["outfit_detective", "hat"])
	var away = smoothstep(2.4, 5.0, since)
	aim(Vector3(0.1, 1.7, 4.7).linear_interpolate(Vector3(0.2, 2.2, 6.6), away), Vector3(0.0, 0.92, -0.4).linear_interpolate(Vector3(0.0, 1.15, -0.8), away), 35.0)
	walk(julia, [Vector3(4.6, 0, 0.6), beside], HOME + 0.3, HOME + 1.9, time)
	if once("hug", time, HOME + 2.0):
		julia.idle_facing = -0.35
		julia.pose = Julia3D.Pose.CHEER
		_dad.pose = Julia3D.Pose.CHEER
		burst(Vector3(0, 1.4, 0.1), Color("ff9db0"), 30)
		Sound.play("new_item")
	if once("rest", time, HOME + 3.6):
		julia.pose = Julia3D.Pose.IDLE
		julia.mood = ["EyesShut", "BrowsUp", "Smile"]
		_dad.pose = Julia3D.Pose.IDLE
		_dad.mood = ["EyesShut", "BrowsUp", "Smile"]
		_dad.idle_facing = 0.35
