extends "res://scripts/story/StoryScene.gd"
# Depois da fase 12: o plano. A Gaia ainda dorme, então é lá que o ladrão vai aparecer.


const JULIA_AT = Vector3(-0.35, 0, 0.45)
const DIDI_AT = Vector3(0.75, 0, 0.45)
const DOORWAY = Vector3(-4.6, 0, -1.7)
const WHO = 0.7
const ASLEEP = 3.4
const PLAN = 6.2
const LEAVE = 9.4

var _didi


func start():
	length = 12.2
	Sound.set_tracks(["ambience_room", "stage_1"], 0.6)
	set_place(1)
	julia = add_actor(null, JULIA_AT, 0.45)
	julia.wear(DETECTIVE)
	julia.mood = ["Eyes", "BrowsBrave", "Smile"]
	_didi = add_actor("didi", DIDI_AT, -0.45)
	_didi.mood = ["Eyes", "Brows", "Smile"]


func play(time):
	if time < LEAVE:
		aim(Vector3(0.25, 1.72, 4.7).linear_interpolate(Vector3(0.25, 1.72, 4.45), time / LEAVE), Vector3(0.2, 1.05, 0.2))
	if once("who", time, WHO):
		# Quem será? Só a sombra dele, com o saco nas costas
		think(Vector3(-0.35, 1.80, 0.2), 0.70, [portrait("bandit", Vector3(0, -0.40, 0.12), 0.64, null, true)])
		balloon.get_child(1).idle_facing = 0.7
		Sound.play("swipe")
	if once("asleep", time, ASLEEP):
		think(Vector3(0.75, 1.80, 0.2), 0.70, [face("gaia", Vector3(-0.08, -0.06, 0.12), 1.05, ["EyesSleep", "Brows", "Smile"]), _small_sleep(Vector3(0.36, 0.22, 0.3), 0.55)])
		_didi.mood = ["Eyes", "BrowsUp", "Open"]
		julia.mood = ["Eyes", "BrowsUp", "Ooh"]
		_didi.bump()
		Sound.play("swipe")
	if once("plan", time, PLAN):
		# A sombra vai atrás do soninho que falta
		think(Vector3(0.2, 1.82, 0.2), 0.78, [portrait("bandit", Vector3(-0.25, -0.34, 0.12), 0.54, null, true), face("gaia", Vector3(0.28, -0.03, 0.12), 0.78, ["EyesSleep", "Brows", "Smile"])])
		balloon.get_child(1).idle_facing = 1.1
		_didi.mood = ["Eyes", "BrowsSad", "Ooh"]
		Sound.play("treasure")
	if once("brave", time, PLAN + 1.6):
		drop_balloon()
		for actor in [julia, _didi]:
			actor.mood = ["Eyes", "BrowsBrave", "Open"]
			actor.pose = Julia3D.Pose.CHEER
		Sound.play("new_item")
	if once("leave", time, LEAVE):
		julia.mood = ["Eyes", "BrowsBrave", "Smile"]
		_didi.mood = ["Eyes", "BrowsBrave", "Smile"]
		Sound.play("push_1")
	if time >= LEAVE:
		# Correm para a porta
		aim(Vector3(-2.0, 1.9, 5.6), Vector3(-2.2, 0.72, -0.6), 38.0)
		room.open_door(smoothstep(LEAVE, LEAVE + 0.5, time))
		walk(julia, [JULIA_AT, Vector3(-3.5, 0, 0.35), DOORWAY], LEAVE + 0.1, LEAVE + 2.1, time)
		walk(_didi, [DIDI_AT, Vector3(-3.4, 0, 0.45), DOORWAY], LEAVE + 0.35, LEAVE + 2.6, time)
		on_stage(julia, time < LEAVE + 2.1)
		on_stage(_didi, time < LEAVE + 2.6)


func _small_sleep(position, size):
	return ClayKit.piece("sleep", position, 0.0, size, "Mesh", ClayKit.model_material("sleep"))
