extends "res://scripts/story/StoryScene.gd"
# Depois da fase 18: a espera na casa da Gaia. O bandido entra, leva o sono dela, é pego no flagra e foge pela porta.


const DOORWAY = Vector3(-4.6, 0, -1.72)
const BEDSIDE = Vector3(-3.55, 0, -0.35)
const DREAM = Vector3(-1.72, 1.52, -1.35)
const HIDE = [Vector3(1.05, 0, 0.35), Vector3(1.85, 0, 0.35)]
const CAUGHT_AT = [Vector3(-1.55, 0, 1.0), Vector3(-0.75, 0, 1.15)]
const WAIT = 2.2
const ENTER = 4.4
const STEAL = 7.2
const CAUGHT = 8.9
const RUN = 10.4

var _didi
var _gaia
var _bandit
var _dream


func start():
	length = 14.0
	Sound.set_tracks(["ambience_room", "stage_1"], 0.5)
	set_place(2)
	_gaia = add_actor("gaia", Vector3())
	lay(_gaia, Room.BED + Vector3(0, 0.50, 0.20))
	_gaia.pose = Julia3D.Pose.SAD
	_gaia.mood = ["EyesSleep", "Brows", "Smile"]
	room.sleeper_quilt.visible = true
	room.made_quilt.visible = false
	_dream = add_sleep(DREAM, 0.8)
	# O esconderijo: dois castelos de blocos no tapete
	add_prop("castle", Vector3(1.0, 0, 0.95), 0.15, 0.86)
	add_prop("castle_2", Vector3(1.92, 0, 0.95), -0.2, 0.86)
	julia = add_actor(null, HIDE[0], -0.5)
	julia.wear(["outfit_detective", "hat"])
	_didi = add_actor("didi", HIDE[1], -0.5)
	_bandit = add_actor("bandit", DOORWAY)
	on_stage(_bandit, false)
	light_beam()
	move_beam(Vector3(0, -5, 0))


func play(time):
	if time < STEAL + 1.2:
		_dream.translation = DREAM + Vector3(0, 0.05 * sin(time * 2.4), 0)
	if time < WAIT:
		aim(Vector3(-0.9, 2.7, 1.9).linear_interpolate(Vector3(-1.1, 2.55, 1.6), time / WAIT), Vector3(-2.05, 0.95, -1.15), 36.0)
		return
	if time < ENTER:
		# Os dois espiam por cima dos blocos
		aim(Vector3(1.3, 1.65, 4.5), Vector3(1.4, 0.78, 0.3), 30.0)
		var look = 0.7 * sin((time - WAIT) * 3.2)
		julia.idle_facing = look - 0.2
		_didi.idle_facing = -look - 0.2
		julia.mood = ["Eyes", "BrowsBrave", "Smile"]
		_didi.mood = ["Eyes", "BrowsUp", "Ooh"]
		return
	if time < CAUGHT:
		aim(Vector3(-2.4, 1.9, 4.6), Vector3(-2.9, 0.80, -0.8), 37.0)
	if time < RUN:
		room.open_door(smoothstep(ENTER, ENTER + 0.8, time))
	if once("creak", time, ENTER):
		Sound.play("push_1", 0.7)
	on_stage(_bandit, time > ENTER + 0.5 and time < RUN + 1.0)
	# Na ponta dos pés, parando para escutar
	walk(_bandit, [DOORWAY, Vector3(-4.35, 0, -0.75)], ENTER + 0.6, ENTER + 1.3, time)
	walk(_bandit, [Vector3(-4.35, 0, -0.75), BEDSIDE], ENTER + 1.7, STEAL - 0.4, time)
	if once("listen", time, ENTER + 0.7):
		_bandit.idle_facing = 0.6
		_bandit.mood = ["Eyes", "Brows", "Smile"]
	if once("steal", time, STEAL):
		_bandit.idle_facing = 0.9
		Sound.play("swipe")
	if time >= STEAL and time < CAUGHT:
		# O soninho sai de cima da Gaia e entra no saco
		var t = smoothstep(STEAL + 0.1, STEAL + 1.2, time)
		_dream.translation = arc(DREAM, BEDSIDE + Vector3(-0.2, 0.85, -0.15), t, 0.35)
		_dream.scale = Vector3.ONE * 0.8 * max(0.001, 1.0 - 0.75 * t)
	if once("stolen", time, STEAL + 1.2):
		_dream.visible = false
		_bandit.mood = ["EyesShut", "BrowsUp", "Open"]
		Sound.play("wear_off")
	if once("caught", time, CAUGHT):
		julia.wear(DETECTIVE)
		for i in range(2):
			var actor = [julia, _didi][i]
			actor.translation = CAUGHT_AT[i]
			actor.idle_facing = -1.25
			actor.mood = ["Eyes", "BrowsBrave", "Open"]
			actor.bump()
		_bandit.mood = ["Eyes", "BrowsUp", "Ooh"]
		_bandit.idle_facing = 0.75
		_bandit.bump()
		move_beam(BEDSIDE + Vector3(0.1, 0, 0.25))
		Sound.play("treasure")
	if time >= CAUGHT and time < RUN:
		aim(Vector3(-1.9, 1.65, 4.2), Vector3(-2.55, 0.72, 0.0), 38.0)
	if once("run", time, RUN):
		_bandit.mood = null
		Sound.play("slide_away")
	if time >= RUN:
		aim(Vector3(-2.2, 1.9, 5.3), Vector3(-2.6, 0.75, -0.5), 38.0)
		_beam.visible = false
	walk(_bandit, [BEDSIDE, Vector3(-4.3, 0, -0.6), DOORWAY], RUN, RUN + 1.0, time, Julia3D.Pose.HOP)
	if once("wake", time, RUN + 0.6):
		# A Gaia acorda com a confusão
		room.sleeper_quilt.visible = false
		room.made_quilt.visible = true
		_gaia.rotation.x = 0.0
		_gaia.translation = Vector3(-1.2, 0, 0.0)
		_gaia.pose = Julia3D.Pose.IDLE
		_gaia.idle_facing = -0.9
		_gaia.mood = ["Eyes", "BrowsUp", "Ooh"]
		_gaia.bump()
		Sound.play("tap")
	if once("chase", time, RUN + 1.3):
		_gaia.mood = ["Eyes", "BrowsBrave", "Smile"]
		Sound.play("new_item")
	walk(julia, [CAUGHT_AT[0], Vector3(-3.9, 0, 0.1), DOORWAY], RUN + 1.3, RUN + 2.7, time)
	walk(_didi, [CAUGHT_AT[1], Vector3(-3.8, 0, 0.3), DOORWAY], RUN + 1.5, RUN + 3.1, time)
	walk(_gaia, [Vector3(-1.2, 0, 0.0), Vector3(-3.7, 0, 0.3), DOORWAY], RUN + 1.9, RUN + 3.5, time)
	on_stage(julia, time < RUN + 2.7)
	on_stage(_didi, time < RUN + 3.1)
