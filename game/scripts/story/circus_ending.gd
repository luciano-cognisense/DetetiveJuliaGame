extends "res://scripts/story/CircusScene.gd"
# O final. O coelho leva a Júlia até um boneco de neve com o nariz do palhaço: ele tinha comido o nariz de cenoura do
# boneco, e a trapezista, com pena, emprestou o do palhaço. Uma cenoura nova resolve tudo, e o show começa.


const SEE = 2.6
const COME_OUT = 5.0
const TELL_1 = 6.6
const TELL_2 = 9.4
const OFFER = 12.2
const SWAP = 14.0
const WARM = 16.6
const SHOW = 19.4
const GIVE = 21.8
const HONK = 23.6
const PARTY = 25.0
const JULIA_AT = Vector3(-0.75, 0, 0.45)
const SNOWMAN = Vector3(1.05, 0, -0.55)
const RABBIT_AT = Vector3(0.25, 0, 0.55)
const GIRL = Vector3(2.15, 0, -0.05)

var _rabbit
var _snowman
var _acrobat
var _clown
var _mage
var _swing


func start():
	length = 30.5
	cuts = [SHOW]
	Sound.set_tracks(["ambience_snow", "chase_3"], 0.7)
	set_place(LAKE)
	_snowman = add_snowman(SNOWMAN, -0.12, "clown_nose")
	julia = add_actor(null, Vector3(-6.4, 0, 0.8))
	julia.wear(INVESTIGATOR)
	_rabbit = add_rabbit(Vector3(-4.2, 0, 0.7), PI / 2, "carrot")
	_acrobat = add_actor("acrobat", Vector3(1.12, 0, -1.30), -0.3)
	_acrobat.mood = ["Eyes", "BrowsSad", "Ooh"]


func play(time):
	if time < SHOW:
		_play_lake(time)
	else:
		_play_show(time)


func _play_lake(time):
	if time < SEE or time >= COME_OUT:
		aim(Vector3(0.75, 1.75, 5.2), Vector3(0.75, 0.95, -0.3), 36.0)
	else:
		# O que ele tem no meio do rosto?
		aim(Vector3(0.95, 1.45, 2.9).linear_interpolate(Vector3(1.0, 1.35, 2.1), (time - SEE) / 2.4), SNOWMAN + Vector3(0, 1.02, 0), 32.0)
	hop(_rabbit, [Vector3(-4.2, 0, 0.7), RABBIT_AT], 0.0, 1.7, time)
	walk(julia, [Vector3(-6.4, 0, 0.8), JULIA_AT], 0.3, 2.2, time, Julia3D.Pose.SLIDE)
	if once("stop", time, 1.8):
		_rabbit.facing = 0.5
		Sound.set_tracks(["ambience_snow", "stage_3"], 0.6)
	if once("arrive", time, 2.2):
		julia.idle_facing = 0.95
		julia.mood = ["Eyes", "BrowsUp", "Ooh"]
		Sound.play("step_crystal")
	if once("see", time, SEE + 0.2):
		Sound.play("treasure")
	# A trapezista sai de trás do boneco
	walk(_acrobat, [Vector3(1.12, 0, -1.30), Vector3(2.25, 0, -0.75), GIRL], COME_OUT, COME_OUT + 0.9, time)
	if once("out", time, COME_OUT + 1.0):
		_acrobat.idle_facing = -0.6
	if once("tell_1", time, TELL_1):
		# O coelho comeu o nariz de cenoura dele
		_rabbit.pose = Rabbit3D.Pose.SIT
		_rabbit.look = Vector2(0, 0.25)
		_acrobat.mood = ["Eyes", "BrowsSad", "Open"]
		think(Vector3(2.55, 1.92, -0.3), 0.62, [_small_rabbit(-0.32), picture("carrot_bitten", 0.34, -0.04, 1.05, null, 0.5)])
		Sound.play("crunch")
	if once("tell_2", time, TELL_2):
		# E ela, com pena, trouxe o do palhaço
		_acrobat.mood = ["Eyes", "BrowsUp", "Ooh"]
		var small = _small_snowman(-0.26)
		think(Vector3(2.55, 1.92, -0.3), 0.62, [small, nose_picture(0.36, 0.06)])
		julia.mood = ["Eyes", "BrowsUp", "Smile"]
		Sound.play("swipe")
	# O coelho entende e oferece a cenoura
	if once("offer", time, OFFER):
		drop_balloon()
		_rabbit.pose = Rabbit3D.Pose.STAND
		_rabbit.look = Vector2(0.4, -0.2)
		_rabbit.facing = -0.9
		julia.mood = ["Eyes", "BrowsUp", "Open"]
		julia.idle_facing = 0.8
		Sound.play("boing", 0.7)
	if once("take", time, OFFER + 0.9):
		_rabbit.hold("")
		julia.wear(["outfit_detective", "hat", "hand_carrot"])
		Sound.play("tap")
	if once("swap", time, SWAP):
		_snowman.set_nose("carrot")
		julia.wear(["outfit_detective", "hat", "hand_nose"])
		julia.mood = null
		julia.pose = Julia3D.Pose.CHEER
		_acrobat.mood = null
		_acrobat.pose = Julia3D.Pose.CHEER
		_rabbit.happy = true
		_rabbit.facing = 0.3
		_rabbit.look = Vector2()
		burst(SNOWMAN + Vector3(0, 1.1, 0.3), Color("ff8a2e"), 34)
		Sound.play("medal_gold")
	# E o cachecol volta para quem estava com frio
	if once("warm", time, WARM):
		julia.pose = Julia3D.Pose.IDLE
		julia.mood = ["EyesShut", "BrowsUp", "Smile"]
		_acrobat.wear(["outfit_acrobat", "back_scarf"])
		_acrobat.pose = Julia3D.Pose.IDLE
		_acrobat.mood = ["EyesShut", "BrowsUp", "Smile"]
		_acrobat.idle_facing = -0.2
		burst(GIRL + Vector3(0, 0.9, 0.2), Color("f0b429"), 14)
		Sound.play("wear_on")


func _small_rabbit(x):
	var small = Rabbit3D.new()
	small.translation = Vector3(x, -0.34, 0.14)
	small.scale = Vector3(0.92, 0.92, 0.4)
	small.facing = 0.3
	small.hold("carrot_bitten")
	small.chewing = true
	return small


func _small_snowman(x):
	var small = Snowman3D.new()
	small.translation = Vector3(x, -0.42, 0.14)
	small.scale = Vector3(0.56, 0.56, 0.22)
	small.set_nose("")
	return small


# De volta ao picadeiro
func _play_show(time):
	var middle = Vector3(0.75, 0, -0.35)
	var beside = Vector3(-0.35, 0, 0.35)
	if once("ring", time, SHOW):
		Sound.set_tracks(["ambience_circus", "stage_3"], 0.7)
		set_place(RING)
		_clown = add_actor("clown", middle, -0.3)
		_clown.pose = Julia3D.Pose.SAD
		_mage = add_actor("mage", Vector3(2.35, 0, -0.55), -0.4)
		_mage.mood = ["Eyes", "BrowsSad", "Sad"]
		julia = add_actor(null, Vector3(-4.8, 0, 0.6))
		julia.wear(["outfit_detective", "hat", "hand_nose"])
		_rabbit = add_rabbit(Vector3(-6.2, 0, 0.9), PI / 2)
		# A trapezista já está no lugar dela
		_swing = add_trapeze(Vector3(-1.75, 5.05, -0.95))
		_acrobat = Julia3D.new("acrobat")
		_acrobat.wear(["outfit_acrobat", "back_scarf"])
		_acrobat.translation = Vector3(0, -4.06, 0)
		_acrobat.mood = ["EyesShut", "BrowsUp", "Open"]
		_swing.add_child(_acrobat)
	var since = time - SHOW
	_swing.rotation.z = 0.20 * sin(since * 2.1)
	_acrobat.freeze([Vector2(2.92, 0.0), Vector2(2.92, 0.0)], [Vector2(0.05, 0.25 * sin(since * 2.1)), Vector2(0.05, -0.25 * sin(since * 2.1))])
	if time < HONK - 0.6 or time >= PARTY:
		var away = smoothstep(PARTY, PARTY + 2.5, time)
		aim(Vector3(0.3, 1.75, 5.5).linear_interpolate(Vector3(0.2, 2.1, 6.6), away), Vector3(0.3, 1.05, -0.3).linear_interpolate(Vector3(0.2, 1.35, -0.5), away), 36.0)
	else:
		aim(Vector3(0.65, 1.7, 3.6), Vector3(0.7, 1.35, -0.2), 34.0)
	walk(julia, [Vector3(-4.8, 0, 0.6), beside], SHOW + 0.3, SHOW + 1.9, time, Julia3D.Pose.SLIDE)
	hop(_rabbit, [Vector3(-6.2, 0, 0.9), Vector3(1.65, 0, 0.75)], SHOW + 0.4, SHOW + 2.2, time, Rabbit3D.Pose.TROT)
	if once("arrive_2", time, SHOW + 1.95):
		julia.idle_facing = 0.8
		julia.mood = ["Eyes", "BrowsUp", "Smile"]
	if once("give", time, GIVE):
		_clown.pose = Julia3D.Pose.IDLE
		_clown.mood = ["Eyes", "BrowsUp", "Open"]
		_clown.idle_facing = -0.5
		_clown.bump()
		_mage.mood = ["Eyes", "BrowsUp", "Smile"]
		_rabbit.facing = -0.2
		_rabbit.pose = Rabbit3D.Pose.SIT
		Sound.play("treasure")
	if once("wear", time, HONK - 0.5):
		julia.wear(["outfit_detective", "hat"])
		_clown.wear(WITH_NOSE)
		_clown.mood = ["Eyes", "BrowsUp", "Smile"]
		_clown.idle_facing = -0.1
		Sound.play("wear_on")
	if once("smile", time, HONK + 0.8):
		_clown.playing = true
	if time >= HONK and time < HONK + 0.8:
		_clown.freeze([Vector2(0.25, 0.1), Vector2(-0.28, 2.35 + 0.12 * sin((time - HONK) * 14.0))])
	if once("honk", time, HONK):
		_clown.mood = ["EyesShut", "BrowsUp", "Smile"]
		Sound.play("honk")
	if once("party", time, PARTY):
		for actor in [_clown, _mage, julia]:
			actor.mood = null
			actor.pose = Julia3D.Pose.CHEER
			actor.idle_facing = 0.0
		_rabbit.happy = true
		Sound.play("applause")
		Sound.play("medal_gold", 0.7)
	for i in range(4):
		if once("confetti_%d" % i, time, PARTY + 0.7 * i):
			burst(Vector3([-1.0, 1.9, 0.4, -2.2][i], 1.6, 0.2), [Color("ff9db0"), Color("b98cf0"), Color("7fd8c8"), Color("ff8a2e")][i], 30)
	if once("honk_2", time, PARTY + 2.6):
		Sound.play("honk", 0.7)
