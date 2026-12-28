extends "res://scripts/story/CircusScene.gd"
# Depois da fase 12: no pátio de neve, pegadas de sapatilha levam até o carroção. Atrás do arbusto, a pequena trapezista treme de frio.


const JULIA_AT = Vector3(-1.0, 0, 0.45)
const NEAR = Vector3(0.95, 0, 0.45)
const HIDE = Vector3(2.45, 0, -0.95)
const OUT = Vector3(2.35, 0, 0.05)
const LOOK = 1.6
const FOLLOW = 2.4
const FOUND = 5.2
const ASK = 7.6
const NO = 9.0
const RUN = 10.4
const LEAVE = 11.8

var _acrobat
var _prints


func start():
	length = 13.4
	Sound.set_tracks(["ambience_snow", "stage_3"], 0.6)
	set_place(YARD)
	julia = add_actor(null, Vector3(-4.6, 0, 0.6))
	julia.wear(INVESTIGATOR)
	_prints = room.add_footprints(Vector3(-0.55, 0, 0.75), Vector3(2.3, 0, -0.25), 9, 1.15)
	hide_all(_prints)
	_acrobat = add_actor("acrobat", HIDE, -0.5)
	_acrobat.mood = ["Eyes", "BrowsSad", "Ooh"]
	# O monte de neve que a esconde
	add_prop("snow_bush", Vector3(2.35, 0, -0.50), 0.2, 1.25)


func play(time):
	if time < FOUND:
		var pan = smoothstep(FOLLOW, FOUND - 0.6, time)
		aim(Vector3(lerp(-0.4, 1.2, pan), 1.85, 5.0), Vector3(lerp(-0.4, 1.2, pan), 0.75, -0.2), 34.0)
	walk(julia, [Vector3(-4.6, 0, 0.6), JULIA_AT], 0.2, LOOK, time)
	if once("look", time, LOOK):
		julia.idle_facing = 0.8
		julia.mood = ["Eyes", "BrowsBrave", "Smile"]
	for i in range(_prints.size()):
		if once("print_%d" % i, time, FOLLOW + 0.22 * i):
			_prints[i].visible = true
			Sound.play("step_grass", 0.4)
	walk(julia, [JULIA_AT, NEAR], FOLLOW + 1.0, FOUND - 0.3, time)
	# Tremendo de frio, sem o cachecol
	if time < RUN:
		var shiver = 0.05 * sin(time * 46.0)
		_acrobat.freeze([Vector2(-0.10, 0.95), Vector2(-0.10, 0.95)], [Vector2(), Vector2()], 0.06, shiver)
	if once("found", time, FOUND):
		julia.idle_facing = 1.0
		julia.mood = ["Eyes", "BrowsUp", "Ooh"]
		Sound.play("treasure")
	if time >= FOUND and time < ASK:
		aim(Vector3(2.15, 1.5, 3.4).linear_interpolate(Vector3(2.2, 1.45, 2.9), (time - FOUND) / 2.4), Vector3(2.3, 0.92, -0.8), 32.0)
	if time >= FOUND + 1.2:
		# Sai devagar de trás do arbusto
		_acrobat.translation = HIDE.linear_interpolate(OUT, smoothstep(ASK - 0.6, ASK + 0.3, time)) if time < RUN else _acrobat.translation
		if time < ASK + 0.3 and time > ASK - 0.6:
			_acrobat.translation.x += 0.55 * sin(PI * smoothstep(ASK - 0.6, ASK + 0.3, time))
	if time >= ASK:
		aim(Vector3(1.75, 1.75, 5.0), Vector3(1.75, 0.95, -0.2), 35.0)
	if once("ask", time, ASK + 0.3):
		julia.mood = ["Eyes", "BrowsUp", "Smile"]
		think(Vector3(1.55, 1.75, 0.1), 0.44, [nose_picture(0.0, 0.04)])
		Sound.play("swipe")
	# Ela sabe de alguma coisa, mas não conta: olha para o lago
	if once("no", time, NO):
		drop_balloon()
		_acrobat.mood = ["EyesShut", "BrowsSad", "Sad"]
		_acrobat.idle_facing = 0.6
		Sound.play("blocked", 0.6)
	if once("run", time, RUN):
		_acrobat.playing = true
		_acrobat.mood = ["Eyes", "BrowsSad", "Open"]
		julia.mood = ["Eyes", "BrowsUp", "Ooh"]
		julia.bump()
		Sound.play("step_grass")
	walk(_acrobat, [OUT, Vector3(7.4, 0, 0.7)], RUN, RUN + 1.8, time)
	if once("leave", time, LEAVE):
		julia.mood = null
		Sound.play("slide_away")
	glide_away(julia, NEAR, Vector3(6.6, 0, 0.7), LEAVE, time)
