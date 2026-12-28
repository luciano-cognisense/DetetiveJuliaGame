extends "res://scripts/story/BeachScene.gd"
# Depois da fase 12: no calçadão, uma mulher com um pé descalço. Ela conta que cochilou no banco e a bota sumiu.


const BESIDE = Vector3(-0.15, 0, 0.15)
const ARRIVE = 2.2
const NAP = 3.6
const GONE = 6.2
const PROMISE = 8.6
const LEAVE = 10.6

var _lady


func start():
	length = 12.2
	Sound.set_tracks(["ambience_sea", "stage_2"], 0.6)
	set_place(BOARDWALK)
	_lady = add_lady(["Eyes", "BrowsSad", "Sad"])
	julia = add_actor(null, Vector3(-4.6, 0, 0.6))
	julia.wear(INVESTIGATOR)


func play(time):
	if time < ARRIVE:
		aim(Vector3(0.6, 1.6, 5.0).linear_interpolate(Vector3(0.5, 1.55, 4.5), time / ARRIVE), Vector3(0.45, 0.75, -0.5), 34.0)
		_lady.idle_facing = 0.35 * sin(time * 2.4)
	else:
		aim(Vector3(0.55, 1.65, 4.6), Vector3(0.45, 0.98, -0.5), 35.0)
	walk(julia, [Vector3(-4.6, 0, 0.6), BESIDE], 0.3, ARRIVE, time)
	if once("arrive", time, ARRIVE):
		julia.idle_facing = 1.0
		julia.mood = ["Eyes", "BrowsUp", "Ooh"]
		julia.bump()
		_lady.idle_facing = -0.45
		Sound.play("tap")
	# Ela tinha as duas botas quando fechou os olhos
	if once("nap", time, NAP):
		_lady.mood = ["EyesSleep", "BrowsUp", "Ooh"]
		think(Vector3(1.75, 1.85, -0.6), 0.56, [picture("boot", -0.46, -0.18, 0.85), picture("boot", -0.10, -0.18, 0.85), picture("sleep", 0.42, 0.05, 0.62)])
		Sound.play("swipe")
	# Quando abriu, só havia uma
	if once("gone", time, GONE):
		_lady.mood = ["Eyes", "BrowsSad", "Open"]
		_lady.bump()
		think(Vector3(1.75, 1.85, -0.6), 0.56, [picture("boot", -0.30, -0.20, 0.95), picture("boot", 0.30, -0.20, 0.95, GHOST), picture("cross", 0.32, 0.04, 0.36)])
		Sound.play("blocked")
	if once("promise", time, PROMISE):
		think(Vector3(-0.75, 1.55, 0.0), 0.42, ["magnifier"])
		julia.idle_facing = 0.45
		julia.mood = ["Eyes", "BrowsBrave", "Smile"]
		_lady.mood = ["Eyes", "BrowsUp", "Smile"]
		Sound.play("new_item")
	if time >= LEAVE:
		var direction = Vector3(5.6, 0, 1.0)
		if once("leave", time, LEAVE):
			drop_balloon()
			julia.pose = Julia3D.Pose.SLIDE
			julia.facing = atan2(direction.x, direction.z)
			_lady.idle_facing = 0.4
			Sound.play("slide_away")
		var along = clamp((time - LEAVE) / 1.5, 0.0, 1.0)
		julia.translation = BESIDE + direction * along * along
