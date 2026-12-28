extends Node
# As cenas da história, em massinha e sem texto. Um toque em qualquer lugar pula.
# Quem abre escolhe a cena e a tela seguinte em GlobalService.play_story().


const Room = preload("res://scripts/clay/Room.gd")
const Julia3D = preload("res://scripts/clay/Julia3D.gd")
const END = {"opening": 11.0}
# Toques logo na chegada são sobra do botão que abriu a cena
const SKIP_AFTER = 0.4

var _story = GlobalService.story
var _room = Room.new()
var _julia
var _balloon
var _beam
var _lantern_light
var _prints = []
var _time = 0.0
var _left = false
# O que já aconteceu nesta cena
var _done = {}


func _ready():
	add_child(_room)
	_room.build("menu")
	_room.hold_camera()
	Sound.set_tracks(["ambience_room", "theme"], 0.6)
	ScreenFrame.corner($Skip, ScreenFrame.RIGHT)
	_julia = Julia3D.new()
	_room.add_child(_julia)
	$Curtain.color = Color.black
	call("_start_" + _story)
	set_time(0.0)


func _process(delta):
	set_time(_time + min(delta, 0.05))
	if _time >= END[_story]:
		_leave()


# Vai para um instante da cena. As fotos do caderno e os testes também usam
func set_time(time):
	_time = time
	$Curtain.color.a = max(1.0 - time / 0.5, clamp((time - END[_story] + 0.5) / 0.5, 0.0, 1.0))
	call("_play_" + _story, time)


func _once(name, time):
	if _time < time or _done.has(name):
		return false
	_done[name] = true
	return true


# ---------------------------------------------------------------- abertura

const BESIDE_BED = Vector3(-1.25, 0, 0.15)
const TRAIL_FROM = Vector3(0.3, 0, -1.25)
const TRAIL_TO = Vector3(4.4, 0, 0.95)
const WAKE = 3.6
const DISCOVER = 5.6
const DRESS = 7.6
const FOLLOW = 9.1


# O sono não vem. Ela se levanta com a lanterna, descobre as pegadas, vira detetive e segue o rastro
func _start_opening():
	_julia.wear(["outfit_pajama"])
	_julia.rotation.x = -PI / 2 + 0.22
	_julia.translation = Room.BED + Vector3(0, 0.50, 0.20)
	# De braços encolhidos, debaixo da colcha
	_julia.pose = Julia3D.Pose.SAD
	_julia.mood = ["Eyes", "BrowsSad", "Sad"]
	_room.sleeper_quilt.visible = true
	_room.made_quilt.visible = false
	_prints = _room.add_footprints(TRAIL_FROM, TRAIL_TO, 11, 0.62)
	for piece in _prints:
		piece.visible = false


func _play_opening(time):
	if time < WAKE:
		_aim(Vector3(-1.35, 3.0, 0.95).linear_interpolate(Vector3(-1.45, 2.85, 0.75), time / WAKE), Vector3(-2.02, 0.86, -1.22), 34.0)
		if _once("sleepless", 0.8):
			_think(Vector3(-1.62, 1.45, -1.35), 0.55, ["moon", "cross"])
			Sound.play("swipe")
		# Vira os olhos de um lado para o outro, sem sono
		_julia.mood = ["EyesSleep" if fmod(time, 1.3) > 1.12 else "Eyes", "BrowsSad", "Sad"]
		_julia.idle_facing = 0.28 * sin(time * 2.1)
		return
	if _once("wake", WAKE):
		_drop_balloon()
		_room.sleeper_quilt.visible = false
		_room.made_quilt.visible = true
		_julia.rotation.x = 0.0
		_julia.pose = Julia3D.Pose.IDLE
		_julia.translation = BESIDE_BED
		_julia.idle_facing = 0.85
		_julia.mood = ["Eyes", "Brows", "Smile"]
		_julia.wear(["outfit_pajama", "hand_lantern"])
		_light_beam()
		Sound.play("tap")
	if time < DISCOVER + 0.3:
		_aim(Vector3(0.5, 1.75, 4.6), Vector3(0.35, 0.62, -0.4), 34.0)
	# O facho da lanterna corre pelo chão e revela o rastro
	var sweep = smoothstep(WAKE + 0.4, DISCOVER + 0.4, time)
	var at = TRAIL_FROM.linear_interpolate(TRAIL_TO, sweep * 0.72)
	_beam.translation = at + Vector3(0, 0.03, 0)
	_lantern_light.translation = at + Vector3(0, 1.0, 0.3)
	for i in range(_prints.size()):
		if not _prints[i].visible and at.x > _prints[i].translation.x - 0.1 and time > WAKE + 0.4:
			_prints[i].visible = true
			Sound.play("step_room", 0.5)
	if _once("discover", DISCOVER):
		_julia.mood = ["Eyes", "BrowsUp", "Ooh"]
		_julia.bump()
		Sound.play("treasure")
	if time >= DISCOVER + 0.3 and time < DRESS + 0.2:
		# De perto, para ver a cara de susto e as pegadas
		_aim(Vector3(0.75, 1.75, 3.9), Vector3(0.10, 0.62, -0.2), 32.0)
	if _once("idea", DISCOVER + 0.9):
		_think(Vector3(-0.35, 1.45, 0.3), 0.42, ["magnifier"])
		_julia.mood = ["Eyes", "BrowsBrave", "Smile"]
		Sound.play("new_item")
	if _once("dress", DRESS):
		_drop_balloon()
		_julia.mood = null
		_julia.wear(["outfit_detective", "hat", "hand_lantern"])
		_julia.idle_facing = 0.3
		_julia.pose = Julia3D.Pose.CHEER
		var puff = Julia3D.confetti(Color("b99bea"))
		puff.amount = 36
		puff.scale_amount = 0.55
		puff.initial_velocity = 3.4
		puff.translation = _julia.translation + Vector3(0, 0.7, 0.2)
		puff.one_shot = true
		_room.add_child(puff)
		puff.emitting = true
		Sound.play("wear_on")
	if time >= DRESS + 0.2:
		_aim(Vector3(0.9, 1.75, 5.0), Vector3(0.75, 0.62, -0.2), 34.0)
	if time >= FOLLOW:
		# Desliza no pó de sono, atrás das pegadas
		var direction = TRAIL_TO + Vector3(2.4, 0, 1.3) - BESIDE_BED
		if _once("follow", FOLLOW):
			_julia.pose = Julia3D.Pose.SLIDE
			_julia.facing = atan2(direction.x, direction.z)
			Sound.play("slide_away")
		var along = clamp((time - FOLLOW) / 1.6, 0.0, 1.0)
		_julia.translation = BESIDE_BED + direction * along * along * 1.05


func _aim(from, to, fov):
	_room.camera.fov = fov
	_room.camera.look_at_from_position(from, to, Vector3.UP)


# Balão de pensamento virado para a câmera, com os desenhos dentro
func _think(position, size, pictures):
	_drop_balloon()
	_balloon = Spatial.new()
	_balloon.translation = position
	_room.add_child(_balloon)
	_balloon.look_at(2.0 * position - _room.camera.translation, Vector3.UP)
	var bright = ClayKit.material(Color.white, 0.3, 0.0, 0.45)
	_balloon.add_child(ClayKit.piece("thought", Vector3(), 0.0, 1.0, "Mesh", bright))
	for picture in pictures:
		var scale = {"moon": 0.36, "cross": 0.95, "magnifier": 0.62}[picture]
		var piece = ClayKit.piece(picture, Vector3(0, 0.02, 0.12 if picture != "cross" else 0.26), 0.0, scale, "Mesh", ClayKit.material(Color.white, 0.4, 0.0, 0.15))
		_balloon.add_child(piece)
	for child in _balloon.get_children():
		child.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	_balloon.scale = Vector3.ONE * 0.01
	_balloon.create_tween().tween_property(_balloon, "scale", Vector3.ONE * size, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _drop_balloon():
	if _balloon:
		_balloon.queue_free()
		_balloon = null


func _light_beam():
	_beam = MeshInstance.new()
	_beam.mesh = ClayKit.halo_mesh()
	_beam.material_override = ClayKit.halo_material(Color("ffe9a0"), 0.75)
	_beam.scale = Vector3.ONE * 2.1
	_beam.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	_room.add_child(_beam)
	_lantern_light = OmniLight.new()
	_lantern_light.light_color = Color("ffe6a8")
	_lantern_light.light_energy = 0.7
	_lantern_light.omni_range = 2.2
	_room.add_child(_lantern_light)


# ---------------------------------------------------------------- saída

func _input(event):
	if _time > SKIP_AFTER and event is InputEventScreenTouch and event.pressed:
		_leave()


func _notification(what):
	if what == MainLoop.NOTIFICATION_WM_GO_BACK_REQUEST or what == MainLoop.NOTIFICATION_WM_QUIT_REQUEST:
		_leave()


func _leave():
	if _left:
		return
	_left = true
	Casebook.mark_scene_seen(_story)
	# No próximo quadro: o toque que pula não pode cair em um botão da tela seguinte
	get_tree().call_deferred("change_scene", GlobalService.story_exit)
