extends "res://scripts/story/StoryScene.gd"
# Abertura: o sono não vem. Ela se levanta com a lanterna, descobre as pegadas, vira detetive e segue o rastro.


const BESIDE_BED = Vector3(-1.25, 0, 0.15)
const TRAIL_FROM = Vector3(0.3, 0, -1.25)
const TRAIL_TO = Vector3(4.4, 0, 0.95)
const WAKE = 3.6
const DISCOVER = 5.6
const DRESS = 7.6
const FOLLOW = 9.1

var _prints


func start():
	length = 11.0
	Sound.set_tracks(["ambience_room", "theme"], 0.6)
	set_place(0)
	julia = add_actor(null, Vector3())
	julia.wear(["outfit_pajama"])
	lay(julia, Room.BED + Vector3(0, 0.50, 0.20))
	# De braços encolhidos, debaixo da colcha
	julia.pose = Julia3D.Pose.SAD
	julia.mood = ["Eyes", "BrowsSad", "Sad"]
	room.sleeper_quilt.visible = true
	room.made_quilt.visible = false
	_prints = room.add_footprints(TRAIL_FROM, TRAIL_TO, 11, 0.62)
	hide_all(_prints)


func play(time):
	if time < WAKE:
		aim(Vector3(-1.35, 3.0, 0.95).linear_interpolate(Vector3(-1.45, 2.85, 0.75), time / WAKE), Vector3(-2.02, 0.86, -1.22))
		if once("sleepless", time, 0.8):
			think(Vector3(-1.62, 1.45, -1.35), 0.55, ["moon", "cross"])
			Sound.play("swipe")
		# Vira os olhos de um lado para o outro, sem sono
		julia.mood = ["EyesSleep" if fmod(time, 1.3) > 1.12 else "Eyes", "BrowsSad", "Sad"]
		julia.idle_facing = 0.28 * sin(time * 2.1)
		return
	if once("wake", time, WAKE):
		drop_balloon()
		room.sleeper_quilt.visible = false
		room.made_quilt.visible = true
		julia.rotation.x = 0.0
		julia.pose = Julia3D.Pose.IDLE
		julia.translation = BESIDE_BED
		julia.idle_facing = 0.85
		julia.mood = ["Eyes", "Brows", "Smile"]
		julia.wear(["outfit_pajama", "hand_lantern"])
		light_beam()
		Sound.play("tap")
	if time < DISCOVER + 0.3:
		aim(Vector3(0.5, 1.75, 4.6), Vector3(0.35, 0.62, -0.4))
	reveal(_prints, TRAIL_FROM, TRAIL_TO, smoothstep(WAKE + 0.4, DISCOVER + 0.4, time) * 0.72)
	if once("discover", time, DISCOVER):
		julia.mood = ["Eyes", "BrowsUp", "Ooh"]
		julia.bump()
		Sound.play("treasure")
	if time >= DISCOVER + 0.3 and time < DRESS + 0.2:
		# De perto, para ver a cara de susto e as pegadas
		aim(Vector3(0.75, 1.75, 3.9), Vector3(0.10, 0.62, -0.2), 32.0)
	if once("idea", time, DISCOVER + 0.9):
		think(Vector3(-0.35, 1.45, 0.3), 0.42, ["magnifier"])
		julia.mood = ["Eyes", "BrowsBrave", "Smile"]
		Sound.play("new_item")
	if once("dress", time, DRESS):
		drop_balloon()
		julia.mood = null
		julia.wear(DETECTIVE)
		julia.idle_facing = 0.3
		julia.pose = Julia3D.Pose.CHEER
		burst(julia.translation + Vector3(0, 0.7, 0.2), Color("b99bea"))
		Sound.play("wear_on")
	if time >= DRESS + 0.2:
		aim(Vector3(0.9, 1.75, 5.0), Vector3(0.75, 0.62, -0.2))
	if time >= FOLLOW:
		# Desliza no pó de sono, atrás das pegadas
		var direction = TRAIL_TO + Vector3(2.4, 0, 1.3) - BESIDE_BED
		if once("follow", time, FOLLOW):
			julia.pose = Julia3D.Pose.SLIDE
			julia.facing = atan2(direction.x, direction.z)
			Sound.play("slide_away")
		var along = clamp((time - FOLLOW) / 1.6, 0.0, 1.0)
		julia.translation = BESIDE_BED + direction * along * along * 1.05
