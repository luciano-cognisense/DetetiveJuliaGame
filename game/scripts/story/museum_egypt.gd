extends "res://scripts/story/MuseumScene.gd"
# Depois da fase 6: na sala do Egito, a restauradora ia pintar o gato, mas ele não está no lugar. Com a lupa, a Júlia vê um
# rastro que brilha.


const JULIA_AT = Vector3(-1.75, 0, 0.45)
const LADY_AT = Vector3(0.05, 0, -0.35)
const SPOT = Vector3(1.05, 0, -0.75)
const CAT = Vector3(3.0, 0, -0.55)
const ARRIVE = 1.9
const ASK = 2.6
const SHRUG = 4.8
const LOOK = 6.8
const SHINE = 7.6
const LEAVE = 10.8

var _restorer
var _trail


func start():
	length = 12.4
	Sound.set_tracks(["ambience_museum", "stage_4"], 0.6)
	set_place(EGYPT)
	add_prop("spot", SPOT, 0.0, 1.1)
	add_statue("statue_cat", CAT, -0.9)
	_restorer = add_actor("restorer", LADY_AT, 0.7)
	_restorer.mood = ["Eyes", "BrowsUp", "Ooh"]
	julia = add_actor(null, Vector3(-4.9, 0, 0.6))
	julia.wear(INVESTIGATOR)
	_trail = room.add_trail(Vector3(1.45, 0, -0.15), Vector3(2.9, 0, 0.25), 5, 1.0) + room.add_trail(Vector3(3.3, 0, 0.35), Vector3(4.9, 0, 0.55), 5, 1.0)
	hide_all(_trail)


func play(time):
	if time < LOOK:
		aim(Vector3(0.55, 1.8, 5.5), Vector3(0.55, 1.0, -0.4), 36.0)
	walk(julia, [Vector3(-4.9, 0, 0.6), JULIA_AT], 0.2, ARRIVE, time)
	if once("arrive", time, ARRIVE):
		julia.idle_facing = 0.8
		_restorer.idle_facing = -0.45
	# O gato era para estar aqui
	if once("ask", time, ASK):
		_restorer.mood = ["Eyes", "BrowsSad", "Open"]
		think(Vector3(0.75, 2.02, -0.3), 0.66, [statue_picture("statue_cat", -0.28, 0.66), picture("cross", 0.36, 0.02, 0.50)])
		julia.mood = ["Eyes", "BrowsUp", "Ooh"]
		Sound.play("swipe")
	if once("shrug", time, SHRUG):
		drop_balloon()
		_restorer.mood = ["Eyes", "BrowsSad", "Ooh"]
		_restorer.freeze([Vector2(0.75, 0.55), Vector2(0.75, 0.55)], [Vector2(0.05, 0), Vector2(0.05, 0)], 0.0, 0.06)
		Sound.play("blocked", 0.7)
	# A lupa mostra um ziguezague brilhante no chão
	if once("look", time, LOOK):
		_restorer.playing = true
		_restorer.idle_facing = 0.8
		julia.mood = ["Eyes", "BrowsBrave", "Smile"]
	walk(julia, [JULIA_AT, Vector3(-0.55, 0, 0.75), Vector3(0.75, 0, 0.60)], LOOK, SHINE, time)
	if once("near", time, SHINE + 0.05):
		julia.idle_facing = 0.9
	if time >= LOOK:
		var t = smoothstep(LOOK, SHINE + 0.4, time)
		aim(Vector3(0.55, 1.8, 5.5).linear_interpolate(Vector3(1.75, 2.0, 4.5), t), Vector3(0.55, 1.0, -0.4).linear_interpolate(Vector3(1.75, 0.62, -0.1), t), 36.0)
	for i in range(_trail.size()):
		if once("trail_%d" % i, time, SHINE + 0.2 + 0.17 * i):
			_trail[i].visible = true
			if i % 2 == 0:
				Sound.play("tap", 0.4)
	if once("wow", time, SHINE + 1.9):
		_restorer.mood = ["Eyes", "BrowsUp", "Ooh"]
		_restorer.bump()
		Sound.play("treasure")
	# Lá longe, um bipe
	if once("beep", time, LEAVE - 0.8):
		julia.mood = ["Eyes", "BrowsUp", "Ooh"]
		Sound.play("robot_beep", 0.35)
	if once("leave", time, LEAVE):
		julia.mood = null
		Sound.play("slide_away")
	glide_away(julia, Vector3(0.75, 0, 0.60), Vector3(6.6, 0, 0.6), LEAVE, time)
