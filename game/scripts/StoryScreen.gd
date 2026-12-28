extends Node
# As cenas da história, em massinha e sem texto. Um toque em qualquer lugar pula.
# Cada cena é um script de res://scripts/story. Quem abre escolhe a cena e a tela seguinte em GlobalService.play_story().


# Toques logo na chegada são sobra do botão que abriu a cena
const SKIP_AFTER = 0.4

var scene
var _story = GlobalService.story
var _time = 0.0
var _left = false


func _ready():
	ScreenFrame.corner($Skip, ScreenFrame.RIGHT)
	$Curtain.color = Color.black
	scene = load("res://scripts/story/" + _story + ".gd").new()
	add_child(scene)
	scene.start()
	set_time(0.0)


func _process(delta):
	set_time(_time + min(delta, 0.05))
	if _time >= scene.length:
		_leave()


# Vai para um instante da cena. As fotos do caderno e os testes também usam
func set_time(time):
	_time = time
	var dark = 1.0 - time / 0.5
	# As cortinas do meio escondem a troca de lugar
	for cut in scene.cuts + [scene.length]:
		dark = max(dark, 1.0 - abs(time - cut) / 0.5)
	$Curtain.color.a = clamp(dark, 0.0, 1.0)
	scene.play(time)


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
