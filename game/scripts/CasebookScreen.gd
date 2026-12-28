extends Node
# Caderno da Júlia: as três pistas do caso, que contam a história do bandido, e as cenas já vistas,
# para rever quando quiser.


const Room = preload("res://scripts/clay/Room.gd")
const CLUE_SPACING = 206.0
const SCENE_SPACING = 122.0

var _viewing = false
var _viewer_age = 0.0


# Called when the node enters the scene tree for the first time.
func _ready():
	var room = Room.new()
	add_child(room)
	room.build("menu")
	ScreenFrame.corner($Back, ScreenFrame.LEFT)
	Sound.set_tracks(["theme"])
	for i in range(Casebook.CLUES.size()):
		var id = Casebook.CLUES[i]["id"]
		var found = id in Casebook.clues()
		_add_button($Book/Clues, "casebook/" + (id + "Small" if found else "ClueLocked"), i * CLUE_SPACING, "_on_Clue_pressed", [id, found])
	for i in range(Casebook.SCENES.size()):
		var id = Casebook.SCENES[i]
		var seen = Casebook.has_seen(id)
		_add_button($Book/Scenes, "casebook/" + (id + "Small" if seen else "SceneLocked"), i * SCENE_SPACING, "_on_Scene_pressed", [id, seen])
	if Casebook.is_solved():
		var stamp = Sprite.new()
		stamp.texture = load("res://textures/gui/casebook/Solved.png")
		stamp.scale = Vector2(0.5, 0.5)
		stamp.position = Vector2(614, 292)
		stamp.rotation = -0.05
		$Book.add_child(stamp)
	# A pista que acabou de ser achada abre sozinha
	var news = Casebook.news
	Casebook.mark_seen()
	if news != "":
		_open_clue(news)


func _add_button(parent, picture, x, method, binds):
	var button = TouchScreenButton.new()
	button.normal = load("res://textures/gui/" + picture + ".png")
	button.scale = Vector2(0.5, 0.5)
	button.position.x = x
	button.connect("pressed", self, method, binds)
	parent.add_child(button)


func _process(delta):
	_viewer_age += delta


func _open_clue(id):
	_viewing = true
	_viewer_age = 0.0
	$Viewer/Print/Photo.texture = load("res://textures/gui/casebook/" + id + ".png")
	$Viewer.visible = true
	# Cai na mesa com um leve giro
	$Viewer/Print.scale = Vector2.ONE * 0.6
	$Viewer/Print.rotation = 0.2
	var drop = create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	drop.tween_property($Viewer/Print, "scale", Vector2.ONE, 0.3)
	drop.tween_property($Viewer/Print, "rotation", 0.04, 0.3)


func _close_clue():
	Sound.play("back")
	$Viewer.visible = false
	set_deferred("_viewing", false)


# Com uma pista aberta, tocar em qualquer lugar fecha. O toque que abriu não conta
func _input(event):
	if _viewing and _viewer_age > 0.25 and event is InputEventScreenTouch and event.pressed:
		_close_clue()


func _on_Clue_pressed(id, found):
	if _viewing:
		Sound.answer("")
	elif found:
		_open_clue(id)
	else:
		Sound.answer("blocked")


func _on_Scene_pressed(id, seen):
	if _viewing:
		Sound.answer("")
	elif seen:
		GlobalService.play_story(id, "res://scenes/screens/CasebookScreen.tscn")
	else:
		Sound.answer("blocked")


func _notification(what):
	if what == MainLoop.NOTIFICATION_WM_GO_BACK_REQUEST:
		if _viewing:
			_close_clue()
		else:
			Sound.play("back")
			_leave()
	if what == MainLoop.NOTIFICATION_WM_QUIT_REQUEST: #TODO REMOVER QUANDO COMPILAR PRO ANDROID
		_leave()


func _on_Back_pressed():
	if _viewing:
		Sound.answer("")
	else:
		_leave()


func _leave():
	get_tree().change_scene(GlobalService.casebook_exit)
	GlobalService.casebook_exit = GlobalService.SPLASH
