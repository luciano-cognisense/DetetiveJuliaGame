extends "res://scripts/story/StoryScene.gd"
# O final, como no desenho: a bola de basquete erra, a corda acerta e o bandido fica preso na rua. Os sonos voltam para
# casa e cada menina dorme na própria cama. A Júlia é a última, com o caso resolvido.


const THROW_BALL = 1.7
const THROW_ROPE = 4.0
const CAUGHT = 4.8
const OPEN = 6.0
const PRISON = 8.2
# Quando a rua dá lugar aos quartos, e quando cada quarto dá lugar ao próximo
const BEDS = [11.0, 13.8, 16.4, 19.0]
const STOP = Vector3(1.0, 0, 0.35)
const JULIA_AT = Vector3(-1.35, 0, 0.35)
const RIM = Vector3(3.55, 1.62, -0.78)
const SACK = Vector3(2.0, 0, 0.55)
const FRIENDS = [Vector3(-0.50, 0, -0.15), Vector3(0.22, 0, -0.30)]
# Quem dorme em cada quarto: personagem (null é a Júlia) e lugar do quarto
var _beds = [["bea", Room.BEA], ["didi", 1], ["gaia", 2], [null, 0]]
const DREAM = Vector3(-1.72, 1.52, -1.35)

var _bandit
var _didi
var _gaia
var _ball
var _lasso
var _rope
var _sack
var _sleeps = []
var _sleeper
var _dream


func start():
	length = 24.5
	cuts = BEDS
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
	if time < BEDS[0]:
		_play_chase(time)
		_play_prison(time)
		return
	for i in range(BEDS.size() - 1, -1, -1):
		if time >= BEDS[i]:
			_play_bed(i, time - BEDS[i], time)
			return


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


# O bandido amarrado, de cara fechada, e as amigas em volta comemorando
func _play_prison(time):
	if once("friends", time, OPEN + 0.6):
		_didi = add_actor("didi", Vector3(-4.6, 0, -0.15))
		_gaia = add_actor("gaia", Vector3(-5.2, 0, -0.30))
	if time < OPEN + 0.6:
		return
	walk(_didi, [Vector3(-4.6, 0, -0.15), FRIENDS[0]], OPEN + 0.6, PRISON, time)
	walk(_gaia, [Vector3(-5.2, 0, -0.30), FRIENDS[1]], OPEN + 0.6, PRISON + 0.2, time)
	if once("sulk", time, PRISON):
		_bandit.pose = Julia3D.Pose.IDLE
		_bandit.mood = ["Eyes", "BrowsBrave", "Sad"]
		_bandit.bump()
		julia.pose = Julia3D.Pose.IDLE
		julia.mood = ["Eyes", "BrowsBrave", "Smile"]
		Sound.play("tap")
	if time >= PRISON:
		var close = smoothstep(PRISON, BEDS[0], time)
		aim(Vector3(0.45, 1.75, lerp(5.2, 4.7, close)), Vector3(0.35, 0.95, 0.0), 34.0)
		_bandit.idle_facing = 0.5 * sin((time - PRISON) * 2.4)
	if once("solved", time, PRISON + 0.7):
		for actor in [julia, _didi, _gaia]:
			actor.mood = null
			actor.pose = Julia3D.Pose.CHEER
		Sound.play("new_item")


# O soninho volta, ela boceja, vira para o lado e dorme
func _play_bed(index, since, time):
	var who = _beds[index][0]
	if once("bed_%d" % index, time, BEDS[index]):
		set_place(_beds[index][1])
		if index == 0:
			Sound.set_tracks(["ambience_room", "theme"], 0.35)
		_sleeper = add_actor(who, Vector3())
		if who == null:
			_sleeper.wear(["outfit_pajama"])
		lay(_sleeper, Room.BED + Vector3(0, 0.50, 0.20))
		_sleeper.pose = Julia3D.Pose.SAD
		room.sleeper_quilt.visible = true
		room.made_quilt.visible = false
		_dream = add_sleep(DREAM, 0.8)
	var arrive = smoothstep(0.1, 1.0, since)
	_dream.translation = DREAM + Vector3(0.5, 1.5, 0.3) * (1.0 - arrive) + Vector3(0, 0.05 * sin(time * 2.4), 0)
	if since < 0.9:
		_sleeper.mood = ["Eyes", "BrowsUp", "Smile"]
	elif since < 1.6:
		_sleeper.mood = ["EyesSleep", "BrowsUp", "Open"]
	else:
		_sleeper.mood = ["EyesSleep", "Brows", "Smile"]
	if once("yawn_%d" % index, time, BEDS[index] + 0.9):
		Sound.play("swipe", 0.5)
	_sleeper.idle_facing = 0.75 * smoothstep(1.6, 2.2, since)
	# Na cama da Júlia, a câmera se afasta devagar e a história termina
	var away = smoothstep(2.2, 5.5, since) if index == _beds.size() - 1 else 0.0
	aim(Vector3(-1.1, 2.6, 1.7).linear_interpolate(Vector3(0.4, 2.3, 4.4), away), Vector3(-2.0, 0.95, -1.15).linear_interpolate(Vector3(-0.9, 0.95, -0.9), away), 36.0)
