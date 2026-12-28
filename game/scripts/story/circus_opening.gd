extends "res://scripts/story/CircusScene.gd"
# Abertura do Mundo 3: o picadeiro virou gelo e o palhaço entra patinando. Na hora do fom-fom, cadê o nariz?


const STOP = 2.4
const TOUCH = 3.4
const FACE = 4.6
const SAD = 6.6
const IDEA = 7.8
const DRESS = 9.2
const LEAVE = 11.0
const CENTER = Vector3(0.75, 0, -0.25)
const WATCH = Vector3(-1.25, 0, 0.45)

var _clown
var _dad


func start():
	length = 12.6
	Sound.set_tracks(["ambience_circus", "stage_3"], 0.6)
	set_place(RING)
	_clown = add_actor("clown", Vector3(6.4, 0, -0.5))
	julia = add_actor(null, WATCH, 0.7)
	julia.wear(["outfit_stripes"])
	julia.pose = Julia3D.Pose.CHEER
	_dad = add_actor("dad", Vector3(-2.45, 0, -0.1), 0.8)
	_dad.pose = Julia3D.Pose.CHEER
	add_trapeze(Vector3(2.9, 4.6, -0.9))


func play(time):
	if time < FACE:
		aim(Vector3(0.15, 1.75, 6.0).linear_interpolate(Vector3(0.05, 1.7, 5.5), time / FACE), Vector3(0.0, 1.0, -0.4), 36.0)
	if once("roll", time, 0.2):
		Sound.play("applause", 0.6)
	if time < STOP:
		# Entra patinando de costas para a lona, dando uma voltinha
		var ride = 1.0 - pow(1.0 - time / STOP, 2.0)
		_clown.pose = Julia3D.Pose.SLIDE
		_clown.translation = Vector3(6.4, 0, -0.5).linear_interpolate(CENTER, ride) + Vector3(0, 0, 0.5 * sin(ride * PI))
		_clown.facing = -PI / 2
	if once("stop", time, STOP):
		_clown.pose = Julia3D.Pose.CHEER
		_clown.idle_facing = -0.15
		julia.pose = Julia3D.Pose.IDLE
		_dad.pose = Julia3D.Pose.IDLE
		Sound.play("step_crystal")
	# Vai apertar o nariz, como sempre
	if once("touch", time, TOUCH):
		_clown.pose = Julia3D.Pose.IDLE
		_clown.mood = ["Eyes", "BrowsUp", "Smile"]
		Sound.play("drumroll", 0.5)
	if time >= TOUCH and time < FACE + 0.8:
		var press = 0.10 * sin((time - TOUCH) * 9.0)
		_clown.freeze([Vector2(0.25, 0.1), Vector2(-0.28, 2.35 + press)])
	if once("face", time, FACE):
		_clown.mood = ["Eyes", "BrowsUp", "Ooh"]
		Sound.play("blocked")
	if time >= FACE and time < SAD:
		aim(Vector3(0.75, 1.72, 3.2).linear_interpolate(Vector3(0.75, 1.68, 2.7), (time - FACE) / 2.0), Vector3(0.75, 1.42, -0.2), 34.0)
	# Tira a mão: não há nada ali
	if once("bare", time, FACE + 0.8):
		_clown.playing = true
		_clown.mood = ["Eyes", "BrowsSad", "Ooh"]
	if once("sad", time, SAD):
		_clown.mood = null
		_clown.pose = Julia3D.Pose.SAD
		julia.mood = ["Eyes", "BrowsUp", "Ooh"]
		_dad.mood = ["Eyes", "BrowsSad", "Ooh"]
		Sound.play("lose", 0.6)
	if time >= SAD:
		aim(Vector3(0.1, 1.75, 5.3), Vector3(0.05, 1.05, -0.3), 36.0)
	if once("gone", time, SAD + 0.2):
		think(Vector3(2.05, 2.15, -0.5), 0.50, [nose_picture(0.0, 0.04, GHOST), picture("cross", 0.02, 0.04, 0.55)])
	if once("idea", time, IDEA):
		think(Vector3(-0.45, 1.72, 0.2), 0.40, ["magnifier"])
		julia.mood = ["Eyes", "BrowsBrave", "Smile"]
		Sound.play("new_item")
	if once("dress", time, DRESS):
		drop_balloon()
		julia.mood = null
		julia.wear(INVESTIGATOR)
		julia.pose = Julia3D.Pose.CHEER
		_dad.mood = null
		_dad.pose = Julia3D.Pose.CHEER
		_clown.pose = Julia3D.Pose.IDLE
		_clown.mood = ["Eyes", "BrowsUp", "Smile"]
		_clown.idle_facing = -0.7
		burst(WATCH + Vector3(0, 0.7, 0.2), Color("ffc935"))
		Sound.play("wear_on")
	if once("leave", time, LEAVE):
		_dad.pose = Julia3D.Pose.IDLE
		Sound.play("slide_away")
	glide_away(julia, WATCH, Vector3(6.2, 0, 1.0), LEAVE, time)
