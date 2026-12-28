extends "res://scripts/story/StoryScene.gd"
# Depois da fase 6: o rastro leva à casa da Didi, que também perdeu o sono. As duas seguem as pegadas juntas.


const TRAIL_FROM = Vector3(1.5, 0, -1.25)
const TRAIL_TO = Vector3(5.0, 0, 0.9)
const DOORWAY = Vector3(-4.6, 0, -1.75)
const BESIDE_DIDI = Vector3(-0.55, 0, 0.45)
const KNOCK = 2.6
const MEET = 5.2
const FOUND = 7.2
const LEAVE = 10.2

var _didi
var _prints


func start():
	length = 11.8
	Sound.set_tracks(["ambience_room", "stage_1"], 0.6)
	set_place(1)
	_didi = add_actor("didi", Vector3(0.45, 0, 0.35), 0.1)
	_didi.pose = Julia3D.Pose.SAD
	julia = add_actor(null, DOORWAY)
	julia.wear(DETECTIVE)
	on_stage(julia, false)
	_prints = room.add_footprints(TRAIL_FROM, TRAIL_TO, 9, 0.62)
	hide_all(_prints)
	light_beam()
	move_beam(Vector3(0, -5, 0))


func play(time):
	if time < KNOCK:
		aim(Vector3(1.0, 1.55, 3.7), Vector3(0.62, 0.92, 0.1), 32.0)
		if once("sleepless", time, 0.7):
			think(Vector3(1.12, 1.45, 0.2), 0.42, ["moon", "cross"])
			Sound.play("swipe")
		# Os olhos quase fecham, mas o sono não vem
		_didi.mood = ["EyesSleep" if fmod(time, 1.2) > 0.75 else "Eyes", "BrowsSad", "Sad"]
		return
	room.open_door(smoothstep(KNOCK, KNOCK + 0.5, time))
	if once("knock", time, KNOCK):
		drop_balloon()
		on_stage(julia, false)
		_didi.pose = Julia3D.Pose.IDLE
		_didi.idle_facing = -1.0
		_didi.mood = ["Eyes", "BrowsUp", "Ooh"]
		_didi.bump()
		Sound.play("push_1")
	if time < MEET:
		aim(Vector3(-1.7, 1.9, 5.6), Vector3(-1.9, 0.72, -0.6), 38.0)
	on_stage(julia, time > KNOCK + 0.3)
	walk(julia, [DOORWAY, Vector3(-3.7, 0, 0.35), BESIDE_DIDI], KNOCK + 0.4, MEET - 0.1, time)
	if once("meet", time, MEET):
		julia.idle_facing = 0.9
		_didi.mood = ["Eyes", "Brows", "Smile"]
	if time >= MEET and time < LEAVE:
		aim(Vector3(1.35, 1.8, 4.9), Vector3(1.25, 0.62, -0.1), 36.0)
	if time >= MEET + 0.5:
		reveal(_prints, TRAIL_FROM, TRAIL_TO, smoothstep(MEET + 0.5, FOUND, time) * 0.75)
	if once("turn", time, MEET + 0.8):
		_didi.idle_facing = 0.9
	if once("found", time, FOUND):
		for actor in [julia, _didi]:
			actor.mood = ["Eyes", "BrowsUp", "Ooh"]
			actor.bump()
		Sound.play("treasure")
	if once("idea", time, FOUND + 0.9):
		think(Vector3(-0.05, 1.62, 0.4), 0.42, ["footprint"])
		julia.mood = ["Eyes", "BrowsBrave", "Smile"]
		_didi.mood = ["Eyes", "BrowsBrave", "Smile"]
		Sound.play("new_item")
	if once("cheer", time, FOUND + 2.1):
		drop_balloon()
		for actor in [julia, _didi]:
			actor.mood = null
			actor.idle_facing = 0.2
			actor.pose = Julia3D.Pose.CHEER
		Sound.play("wear_on")
	if once("leave", time, LEAVE):
		Sound.play("slide_away")
	if time >= LEAVE:
		aim(Vector3(1.35, 1.8, 4.9), Vector3(1.25, 0.62, -0.1), 36.0)
	walk(_didi, [_didi.translation if time < LEAVE else Vector3(0.45, 0, 0.35), Vector3(6.6, 0, 1.6)], LEAVE + 0.15, LEAVE + 1.6, time, Julia3D.Pose.SLIDE)
	walk(julia, [BESIDE_DIDI, Vector3(5.6, 0, 1.4)], LEAVE + 0.3, LEAVE + 1.75, time, Julia3D.Pose.SLIDE)
