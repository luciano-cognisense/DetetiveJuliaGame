extends "res://scripts/story/StoryScene.gd"
# O final: a bola de basquete erra, a corda acerta, os sonos voltam. Sem a máscara, o bandido é só alguém que não
# consegue dormir; as amigas dividem um soninho com ele, e todo mundo dorme na casa da Júlia.


const THROW_BALL = 1.7
const THROW_ROPE = 4.0
const CAUGHT = 4.8
const OPEN = 6.0
const TRUTH = 8.6
const SHARE = 13.0
const HOME = 17.0
const STOP = Vector3(1.0, 0, 0.35)
const JULIA_AT = Vector3(-1.35, 0, 0.35)
const RIM = Vector3(3.55, 1.62, -0.78)
const SACK = Vector3(2.0, 0, 0.55)
const FRIENDS = [Vector3(-0.05, 0, 0.75), Vector3(2.0, 0, 0.55), Vector3(2.75, 0, 0.75)]
# Onde cada um dorme, da esquerda para a direita
const SLEEPERS = {"julia": -0.95, "bandit_tired": -0.08, "didi": 0.79, "gaia": 1.62, "bea": 2.45}

var _bandit
var _didi
var _gaia
var _ball
var _lasso
var _rope
var _sack
var _sleeps = []
var _shared = []
var _asleep = []


func start():
	length = 22.5
	cuts = [TRUTH, HOME]
	Sound.set_tracks(["ambience_night", "chase"], 0.7)
	set_place(3)
	_bandit = add_actor("bandit", Vector3(-1.6, 0, 0.35))
	julia = add_actor(null, Vector3(-4.4, 0, 0.35))
	julia.wear(["outfit_detective", "hat"])
	add_prop("hoop", Vector3(3.55, 0, -1.05), 0.0, 1.1)
	_ball = add_prop("basketball", Vector3(0, -5, 0))
	_lasso = add_prop("lasso", Vector3(0, -5, 0), 0.0, 0.8)
	_rope = add_prop("rope", Vector3(0, -5, 0))


func play(time):
	if time < TRUTH:
		_play_chase(time)
	elif time < HOME:
		_play_truth(time)
	else:
		_play_night(time)


func _play_chase(time):
	var follow = smoothstep(0.0, 2.6, time)
	if time < OPEN - 0.2:
		aim(Vector3(lerp(-1.6, 0.75, follow), 1.75, 5.4), Vector3(lerp(-1.9, 0.75, follow), 0.95, -0.2), 36.0)
	else:
		aim(Vector3(1.0, 1.85, 5.2), Vector3(0.9, 1.0, 0.0), 35.0)
	walk(_bandit, [Vector3(-1.6, 0, 0.35), STOP], 0.0, 2.2, time)
	walk(julia, [Vector3(-4.4, 0, 0.35), JULIA_AT], 0.0, 2.2, time)
	# A bola passa por cima do bandido e cai certinho na cesta
	var hand = JULIA_AT + Vector3(-0.1, 1.15, 0.2)
	if once("ball", time, THROW_BALL):
		Sound.play("swipe")
	if time >= THROW_BALL and time < THROW_BALL + 1.0:
		_ball.translation = arc(hand, RIM, time - THROW_BALL, 0.75)
		_ball.rotation = Vector3(time * 9.0, 0, time * 5.0)
	elif time >= THROW_BALL + 1.0:
		var fall = time - THROW_BALL - 1.0
		_ball.translation = Vector3(RIM.x, 0.17 + 1.45 * abs(cos(min(fall * 5.2, 4.5 * PI))) * exp(-fall * 1.7), RIM.z + min(fall, 2.0) * 0.35)
	if once("basket", time, THROW_BALL + 1.0):
		Sound.play("bump_1")
		julia.idle_facing = 0.9
		julia.mood = ["Eyes", "BrowsUp", "Ooh"]
		julia.bump()
		# Ele ri: a bola errou
		_bandit.idle_facing = -0.5
		_bandit.mood = ["EyesShut", "BrowsUp", "Open"]
	# A corda gira e acerta
	var home = JULIA_AT + Vector3(0.1, 1.55, 0.1)
	var target = STOP + Vector3(0, 0.62, 0)
	if once("spin", time, THROW_ROPE - 0.8):
		# O braço no alto, girando o laço
		julia.freeze([Vector2(0.45, 0.1), Vector2(2.75, 0.1)])
		julia.mood = ["Eyes", "BrowsBrave", "Open"]
		Sound.play("swipe")
	if time >= THROW_ROPE - 0.8 and time < THROW_ROPE:
		_lasso.translation = home + Vector3(sin(time * 14.0), 0, cos(time * 14.0)) * 0.12
		_lasso.rotation.y = time * 14.0
	elif time >= THROW_ROPE and time < CAUGHT:
		_lasso.translation = arc(home, target, (time - THROW_ROPE) / (CAUGHT - THROW_ROPE), 0.35)
	if once("throw", time, THROW_ROPE):
		julia.freeze([Vector2(0.35, 0.0), Vector2(0.35, 1.5)])
		Sound.play("slide_away")
	if time >= THROW_ROPE - 0.8:
		_stretch_rope(JULIA_AT + (Vector3(0.16, 1.05, -0.12) if time < THROW_ROPE else Vector3(0.36, 0.76, 0.12)), _lasso.translation if time < CAUGHT else target)
	if once("caught", time, CAUGHT):
		_lasso.visible = false
		_bandit.wear(["outfit_bandit", "back_rope"])
		_bandit.idle_facing = 0.0
		_bandit.pose = Julia3D.Pose.SAD
		_bandit.mood = ["Eyes", "BrowsUp", "Ooh"]
		_bandit.bump()
		julia.playing = true
		julia.pose = Julia3D.Pose.CHEER
		julia.mood = null
		julia.idle_facing = 0.4
		_sack = add_prop("sack_open", SACK, 0.3, 1.1)
		Sound.play("treasure")
	# O saco se abre e os sonos voltam para casa
	if once("open", time, OPEN):
		burst(SACK + Vector3(0, 0.6, 0), Color("fff0a0"), 44)
		for i in range(7):
			_sleeps.append(add_sleep(SACK + Vector3(0, 0.4, 0), 0.6))
		Sound.play("medal_gold")
	for i in range(_sleeps.size()):
		var t = clamp((time - OPEN - i * 0.16) / 2.2, 0.0, 1.0)
		var goal = Vector3(-3.2 + i * 1.25, 3.4 + 0.5 * (i % 2), -0.8)
		_sleeps[i].translation = (SACK + Vector3(0, 0.45, 0)).linear_interpolate(goal, t * t * 0.6 + t * 0.4) + Vector3(0.18 * sin(t * 7.0 + i), 0, 0)
		_sleeps[i].scale = Vector3.ONE * (0.15 + 0.5 * smoothstep(0.0, 0.3, t))


# Estica a corda entre a mão e o laço
func _stretch_rope(from, to):
	_rope.look_at_from_position(from, to, Vector3.UP)
	_rope.rotate_object_local(Vector3.UP, PI)
	_rope.scale = Vector3(1, 1, from.distance_to(to))


func _play_truth(time):
	if once("mask", time, TRUTH):
		_rope.visible = false
		for piece in _sleeps:
			piece.visible = false
		_bandit.free()
		_bandit = add_actor("bandit_tired", STOP + Vector3(0, 0, 0.35), 0.0)
		_sack.translation = Vector3(3.35, 0, -0.2)
		_ball.visible = false
		julia.pose = Julia3D.Pose.IDLE
		julia.translation = FRIENDS[0]
		julia.idle_facing = 0.75
		_didi = add_actor("didi", FRIENDS[1], -0.75)
		_gaia = add_actor("gaia", FRIENDS[2], -0.85)
	if time < SHARE:
		aim(Vector3(1.05, 1.62, 4.1).linear_interpolate(Vector3(1.05, 1.62, 3.8), (time - TRUTH) / (SHARE - TRUTH)), Vector3(1.05, 1.04, 0.3), 34.0)
		# Os olhos pesam, mas não fecham
		_bandit.mood = ["EyesSleep" if fmod(time, 1.5) > 1.2 else "Eyes", "BrowsSad", "Sad"]
		for actor in [julia, _didi, _gaia]:
			actor.mood = ["Eyes", "BrowsUp", "Ooh"] if time < TRUTH + 2.6 else ["Eyes", "BrowsSad", "Smile"]
	if once("sheep", time, TRUTH + 1.0):
		think(STOP + Vector3(0, 1.72, 0.1), 0.52, ["sheep", "cross"])
		Sound.play("swipe")
	if once("idea", time, SHARE - 0.9):
		drop_balloon()
		think(julia.translation + Vector3(0.1, 1.78, 0), 0.40, ["sleep"])
		Sound.play("new_item")
	if once("share", time, SHARE):
		drop_balloon()
		for actor in [julia, _didi, _gaia]:
			actor.mood = ["Eyes", "Brows", "Open"]
			_shared.append(add_sleep(actor.translation, 0.3))
		Sound.play("treasure")
	if time < SHARE:
		return
	aim(Vector3(1.05, 1.62, 3.8), Vector3(1.05, 1.04, 0.3), 34.0)
	# Um pedacinho do sono de cada uma vira um soninho para ele
	var t = smoothstep(SHARE + 0.2, SHARE + 1.6, time)
	var above = STOP + Vector3(0, 1.62, 0.1)
	for i in range(3):
		var from = [julia, _didi, _gaia][i].translation + Vector3(0, 0.75, 0.4)
		_shared[i].translation = arc(from, above, t, 0.45)
		_shared[i].visible = t < 1.0
		_shared[i].scale = Vector3.ONE * 0.34
	if once("whole", time, SHARE + 1.6):
		_shared.append(add_sleep(above, 0.75))
		burst(above, Color("cdb8ff"), 20)
		_bandit.pose = Julia3D.Pose.IDLE
		Sound.play("new_item")
	if _shared.size() > 3:
		_shared[3].translation = above + Vector3(0, 0.05 * sin(time * 3.0), 0)
		_bandit.mood = ["EyesSleep" if time > SHARE + 2.6 else "Eyes", "Brows", "Smile"]


# A festa do pijama: todo mundo dorme, e o bandido abraçado ao travesseiro
func _play_night(time):
	if once("night", time, HOME):
		set_place(0)
		Sound.set_tracks(["ambience_room", "theme"], 0.35)
		for who in SLEEPERS:
			var x = SLEEPERS[who]
			var actor = add_actor(null if who == "julia" else who, Vector3())
			if who == "julia":
				actor.wear(["outfit_pajama"])
			lay(actor, Vector3(x, 0.24, 0.15), 0.12)
			actor.mood = ["EyesSleep", "Brows", "Smile"]
			actor.idle_facing = 0.0
			var hug = who == "bandit_tired"
			actor.freeze([Vector2(0.05, 1.30), Vector2(0.05, 1.30)] if hug else [Vector2(0.16, 0.12), Vector2(0.16, 0.12)], [Vector2(0.04, 0), Vector2(0.04, 0)])
			add_prop("pillow", Vector3(x, 0.04, -0.95), 0.0, 0.92)
			if hug:
				var pillow = add_prop("pillow", Vector3(x, 0.40, -0.42), 0.25, 0.70)
				pillow.rotation.x = 0.12
			_asleep.append([actor, add_sleep(Vector3(x + 0.24, 1.0, -0.95), 0.5)])
		Sound.play("tap", 0.4)
	aim(Vector3(0.75, 3.1, 2.6).linear_interpolate(Vector3(0.75, 3.5, 3.1), (time - HOME) / (length - HOME)), Vector3(0.75, 0.35, -0.45), 38.0)
	for i in range(_asleep.size()):
		_asleep[i][1].translation.y = 1.0 + 0.06 * sin(time * 2.0 + i * 1.3)
