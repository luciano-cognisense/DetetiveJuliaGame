extends "res://scripts/story/CircusScene.gd"
# Depois da fase 6: nos bastidores, a mágica ensaia. Da cartola sai um coelho, e ele está mastigando uma cenoura.


const JULIA_AT = Vector3(-0.95, 0, 0.35)
const MAGE_AT = Vector3(1.95, 0, -0.35)
const TABLE = Vector3(0.75, 0, -0.15)
# A cartola está virada: a origem dela fica bem acima da aba
const HAT_AT = Vector3(0.75, 1.41, -0.15)
const PEEK = Vector3(0.75, 0.80, -0.15)
const ARRIVE = 1.9
const HAT_OFF = 2.6
const TRICK = 3.8
const CLOSE = 5.0
const ASK = 7.0
const SHRUG = 8.4
const JUMP = 9.8
const LEAVE = 11.4

var _mage
var _rabbit
var _hat


func start():
	length = 13.0
	Sound.set_tracks(["ambience_circus", "stage_3"], 0.6)
	set_place(BACKSTAGE)
	add_prop("cube_magic", TABLE, 0.25, 0.85)
	_mage = add_actor("mage", MAGE_AT, -0.35)
	julia = add_actor(null, Vector3(-4.8, 0, 0.6))
	julia.wear(INVESTIGATOR)
	_hat = add_prop("hat_top", Vector3(0, -5, 0), 0.0, 1.2)
	_hat.rotation.x = PI
	_rabbit = add_rabbit(Vector3(0, -5, 0), -0.2, "carrot_bitten")
	_rabbit.scale = Vector3.ONE * 0.85


func play(time):
	if time < CLOSE or time >= ASK:
		aim(Vector3(0.45, 1.8, 5.3), Vector3(0.45, 1.05, -0.3), 36.0)
	else:
		aim(Vector3(0.55, 1.75, 3.5).linear_interpolate(Vector3(0.6, 1.72, 3.1), (time - CLOSE) / 2.0), Vector3(0.75, 1.30, -0.1), 32.0)
	walk(julia, [Vector3(-4.8, 0, 0.6), JULIA_AT], 0.2, ARRIVE, time)
	if once("arrive", time, ARRIVE):
		julia.idle_facing = 0.9
		_mage.idle_facing = -0.55
		_mage.mood = ["Eyes", "BrowsUp", "Smile"]
	# A cartola sai da cabeça e vira de boca para cima em cima da caixa
	if once("hat", time, HAT_OFF):
		_mage.wear(["outfit_mage", "back_cape"])
		Sound.play("swipe")
	if time >= HAT_OFF and time < TRICK + 0.2:
		var t = clamp((time - HAT_OFF) / 0.7, 0.0, 1.0)
		_hat.translation = arc(MAGE_AT + Vector3(-0.1, 1.15, 0.1), HAT_AT, t, 0.25)
		_hat.rotation.x = PI * t
	if once("drums", time, HAT_OFF + 0.5):
		Sound.play("drumroll", 0.45)
	if once("poof", time, TRICK):
		_mage.pose = Julia3D.Pose.CHEER
		burst(PEEK + Vector3(0, 0.5, 0.1), Color("b98cf0"), 26)
		Sound.play("boing")
	if time >= TRICK and time < JUMP:
		var up = clamp((time - TRICK) / 0.35, 0.0, 1.0)
		_rabbit.translation = PEEK + Vector3(0, lerp(-0.45, 0.0, up) + 0.28 * sin(up * PI), 0)
	if once("chew", time, CLOSE):
		_rabbit.chewing = true
		julia.mood = ["Eyes", "BrowsUp", "Ooh"]
		_mage.pose = Julia3D.Pose.IDLE
		_mage.mood = ["Eyes", "BrowsUp", "Ooh"]
		Sound.play("crunch")
	if once("chew_2", time, CLOSE + 1.0):
		Sound.play("crunch", 0.8)
	# A Júlia pergunta pelo nariz
	if once("ask", time, ASK):
		_rabbit.chewing = false
		_rabbit.look = Vector2(-0.7, 0)
		julia.mood = ["Eyes", "Brows", "Smile"]
		think(Vector3(-0.35, 1.72, 0.1), 0.44, [nose_picture(0.0, 0.04)])
		Sound.play("swipe")
	# A mágica não viu; o coelho esconde o rosto e olha para o outro lado
	if once("shrug", time, SHRUG):
		_mage.mood = ["Eyes", "BrowsSad", "Ooh"]
		_mage.freeze([Vector2(0.75, 0.55), Vector2(0.75, 0.55)], [Vector2(0.05, 0), Vector2(0.05, 0)], 0.0, 0.06)
		_rabbit.look = Vector2(0.9, 0.1)
		Sound.play("blocked", 0.7)
	if once("jump", time, JUMP):
		drop_balloon()
		_mage.playing = true
		_mage.mood = ["Eyes", "BrowsUp", "Open"]
		_mage.idle_facing = 0.5
		_rabbit.look = Vector2()
		_rabbit.pose = Rabbit3D.Pose.RUN
		_rabbit.facing = 1.2
		julia.mood = ["Eyes", "BrowsUp", "Ooh"]
		julia.bump()
		Sound.play("boing")
	if time >= JUMP and time < JUMP + 0.5:
		_rabbit.translation = arc(PEEK, Vector3(1.6, 0, 0.75), (time - JUMP) / 0.5, 0.35)
	hop(_rabbit, [Vector3(1.6, 0, 0.75), Vector3(6.4, 0, 1.0)], JUMP + 0.5, JUMP + 2.0, time)
	if once("leave", time, LEAVE):
		julia.mood = null
		Sound.play("slide_away")
	glide_away(julia, JULIA_AT, Vector3(6.8, 0, 1.3), LEAVE, time)
