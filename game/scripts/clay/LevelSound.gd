extends Node
# Os sons de uma fase. Só observa o que acontece nela, como a Level3D: não muda nenhuma regra.


const Julia3D = preload("res://scripts/clay/Julia3D.gd")
const STEPS = {1: "step_room", 2: "step_grass", 3: "step_crystal", 4: "step_crystal"}
const AMBIENCES = {1: "ambience_room", 2: "ambience_sea", 3: "ambience_circus", 4: "ambience_museum"}
const CHASES = {1: "chase", 2: "chase_2", 3: "chase_3", 4: "chase_4"}
# Velocidade com que os sons contínuos entram e saem
const LOOP_IN = 14.0
const LOOP_OUT = 11.0

var _screen
var _stage
var _music
var _slide
var _drag
var _was_moving = false
var _was_pushing = false
var _was_in_hole = false
var _left_hole = false
var _direction = Vector2()
var _last_wind


func build(screen, stage):
	_screen = screen
	_stage = stage
	_slide = Sound.looped("slide_" + String(stage))
	_drag = Sound.looped("drag")
	_drag.pitch_scale = {1: 0.9, 2: 0.95, 3: 1.1, 4: 0.8}[stage]
	add_child(_slide)
	add_child(_drag)
	var last = int((GlobalService.current_level_index - 1) / 6) == 3
	# No último lugar de cada mundo é perseguição: a música corre
	_music = CHASES[stage] if last and CHASES.has(stage) else "stage_" + String(stage)
	Sound.set_tracks([_music, "ambience_night" if last and stage == 1 else ("ambience_snow" if stage == 3 and ClayKit.place > 1 else AMBIENCES[stage])])


# Chamada a cada quadro, depois da Level3D
func observe(delta, playing):
	var player = _screen.player
	var moving = playing and player.is_moving and not _screen.level_is_finished
	var sliding = moving and _screen.level_3d.julia.pose == Julia3D.Pose.SLIDE
	var pushing = moving and _screen._is_pushing_movable_object()
	_fade(_slide, 0.55 if pushing else 1.0, sliding, delta)
	_fade(_drag, 1.0, pushing, delta)
	if not playing or _screen.level_is_finished:
		return
	_observe_hole(player)
	_observe_move(player, moving, pushing)


func _fade(loop, volume, active, delta):
	var level = db2linear(loop.volume_db) if loop.playing else 0.0
	level = lerp(level, volume if active and Sound.is_enabled() else 0.0, 1.0 - exp(-(LOOP_IN if active else LOOP_OUT) * delta))
	if level < 0.004 and not active:
		loop.stop()
		return
	loop.volume_db = linear2db(max(level, 0.0001))
	if not loop.playing and active:
		# Cada deslizada começa em outro ponto do laço
		loop.play(randf() * loop.stream.get_length() * 0.9)


func _observe_hole(player):
	var animation = player.get_node("MovingBetweenHoles")
	var in_hole = animation.is_playing()
	if in_hole and not _was_in_hole:
		Sound.play("hole_in")
		_left_hole = false
	elif in_hole and not _left_hole and animation.current_animation_position >= animation.current_animation_length / 2.0:
		_left_hole = true
		Sound.play("hole_out")
	_was_in_hole = in_hole


func _observe_move(player, moving, pushing):
	var on_patch = _screen._get_current_tile() == "DryFloor"
	var wind = _wind_under(player)
	if moving:
		if not _was_moving:
			if on_patch or _screen.level_3d.julia.pose == Julia3D.Pose.HOP:
				Sound.play(STEPS[_stage], 0.7)
		elif player.direction != _direction and wind == null and _last_wind == null:
			# Bateu e já saiu para outro lado, porque havia um movimento na fila
			Sound.play("bump_" + String(_stage), 0.55)
		if wind != null and wind != _last_wind:
			Sound.play("wind")
		if pushing and not _was_pushing:
			Sound.play("push_" + String(_stage))
	elif _was_moving and not _was_in_hole:
		if on_patch:
			Sound.play(STEPS[_stage])
		else:
			Sound.play("bump_" + String(_stage))
	_was_moving = moving
	_was_pushing = pushing
	_last_wind = wind
	_direction = player.direction


func _wind_under(player):
	var cell = (player.position / _screen.tile_size).round()
	for wind in _screen.winds_in_level:
		if (wind.position / _screen.tile_size).round() == cell:
			return wind
	return null


# Fim da fase: a música dá lugar à melodia da medalha
func finish(medal):
	Sound.fade_track(_music)
	Sound.play("medal_" + medal.to_lower())
	if _music == "chase_2":
		# O cachorro foge latindo
		Sound.play("bark", 0.6)
	elif _music == "chase_3":
		# E o coelho, aos pulos
		Sound.play("boing", 0.8)
	elif _music == "chase_4":
		# O robô, apitando
		Sound.play("robot_scared", 0.7)


# Fim dos movimentos: a última batida e a melodia que murcha
func lose():
	Sound.fade_track(_music)
	Sound.play("bump_" + String(_stage))
	Sound.play("lose")


func new_item():
	Sound.play("new_item")


# queued: a Júlia já estava em movimento, então o gesto ficou na fila
func swiped(queued, playing):
	if not playing or _screen.player.get_node("MovingBetweenHoles").is_playing():
		return
	if queued:
		Sound.play("swipe")
	elif not _screen.player.is_moving:
		Sound.play("blocked")
