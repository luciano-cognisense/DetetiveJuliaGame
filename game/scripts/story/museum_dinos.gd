extends "res://scripts/story/MuseumScene.gd"
# Depois da fase 12: na sala dos dinossauros o vigia cochila em pé, e uma estátua passa andando atrás das samambaias.
# Quem olhar bem vê uma anteninha.


const GUARD_AT = Vector3(1.35, 0, 0.15)
const JULIA_AT = Vector3(-1.15, 0, 0.45)
const FROM = Vector3(4.9, 0, -1.55)
const TO = Vector3(-6.8, 0, -1.55)
const WALK = 1.8
const ENTER = 4.4
const GONE = 9.4
const WAKE = 8.8
const TELL = 9.8
const LEAVE = 12.2

var _guard
var _statue
var _robot


func start():
	length = 13.8
	Sound.set_tracks(["ambience_museum", "stage_4"], 0.5)
	set_place(DINOS)
	_guard = add_actor("guard", GUARD_AT, -0.1)
	_guard.mood = ["EyesSleep", "Brows", "Ooh"]
	_statue = add_statue("statue_sage", FROM, 0.0)
	_robot = add_robot(FROM + Vector3(REACH, 0, 0), -PI / 2)
	# A cerca de folhagem que esconde quem empurra
	for i in range(30):
		add_prop("big_fern", Vector3(-5.6 + i * 0.40, 0, -0.95 - 0.24 * (i % 2)), i * 1.3, 1.08 + 0.10 * sin(i * 1.7))
	julia = add_actor(null, Vector3(-4.9, 0, 0.7))
	julia.wear(INVESTIGATOR)


func play(time):
	# Roncando, com a cabeça que cai e volta
	if time < WAKE:
		var nap = sin(time * 1.9)
		_guard.freeze([Vector2(0.10, 0.08), Vector2(0.10, 0.08)], [Vector2(), Vector2()], 0.05 + 0.03 * nap, 0.03 * sin(time * 0.95), 0.30 + 0.12 * nap)
	for i in range(3):
		if once("snore_%d" % i, time, 0.3 + 2.9 * i):
			Sound.play("snore", 0.8)
	if time < ENTER:
		aim(Vector3(1.0, 1.75, 4.9), Vector3(1.0, 1.05, -0.5), 36.0)
	else:
		var t = smoothstep(ENTER, ENTER + 1.0, time)
		aim(Vector3(1.0, 1.75, 4.9).linear_interpolate(Vector3(0.0, 1.8, 5.5), t), Vector3(1.0, 1.05, -0.5).linear_interpolate(Vector3(0.0, 1.05, -0.5), t), 36.0)
	push(_robot, _statue, FROM, TO, WALK, GONE, time)
	for i in range(4):
		if once("scrape_%d" % i, time, WALK + 0.3 + 1.4 * i):
			Sound.play("scrape", 0.7)
	walk(julia, [Vector3(-4.9, 0, 0.7), JULIA_AT], ENTER, ENTER + 1.4, time)
	if once("see", time, ENTER + 1.45):
		julia.idle_facing = 0.3
		julia.mood = ["Eyes", "BrowsUp", "Open"]
		julia.bump()
		Sound.play("treasure")
	# Um susto acorda o vigia
	if once("wake", time, WAKE):
		_guard.playing = true
		_guard.mood = ["Eyes", "BrowsUp", "Open"]
		_guard.idle_facing = -0.6
		_guard.bump()
		julia.idle_facing = 0.8
		Sound.play("robot_beep", 0.4)
	if once("tell", time, TELL):
		julia.mood = ["Eyes", "BrowsUp", "Ooh"]
		think(Vector3(-0.45, 1.85, 0.2), 0.60, [statue_picture("statue_sage", -0.26, 0.60), picture("cross", 0.36, 0.02, 0.50)])
		Sound.play("swipe")
	if once("doubt", time, TELL + 0.9):
		_guard.mood = ["Eyes", "BrowsSad", "Ooh"]
		_guard.idle_facing = -0.2
		Sound.play("blocked", 0.6)
	if once("leave", time, LEAVE):
		drop_balloon()
		julia.mood = null
		Sound.play("slide_away")
	glide_away(julia, JULIA_AT, Vector3(-6.0, 0, 0.6), LEAVE, time)
