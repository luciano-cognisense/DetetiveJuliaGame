extends Node
# Caderno da Júlia: uma página para cada caso, com as três pistas que contam a história e as cenas já vistas,
# para rever quando quiser. A seta ao lado do título vira a página.


const ROOMS = {1: preload("res://scripts/clay/Room.gd"), 2: preload("res://scripts/clay/Beach.gd"), 3: preload("res://scripts/clay/Circus.gd"), 4: preload("res://scripts/clay/Museum.gd")}
const CLUE_SPACING = 206.0
const SCENE_SPACING = 122.0

var _case = 1
var _viewing = false
var _viewer_age = 0.0


# Called when the node enters the scene tree for the first time.
func _ready():
	var news = Casebook.news
	_case = Casebook.case_of(news) if news != "" else GlobalService.current_stage_index
	if not Casebook.SCENES.has(_case):
		_case = 1
	var room = ROOMS[_case].new()
	add_child(room)
	room.build("menu")
	ScreenFrame.corner($Back, ScreenFrame.LEFT)
	Sound.set_tracks(["theme"])
	_show_case()
	# A pista que acabou de ser achada abre sozinha
	Casebook.mark_seen()
	if news != "":
		_open_clue(news)


# Monta a página de um caso
func _show_case():
	$Book/Panel.texture = load("res://textures/gui/casebook/Panel%d.png" % _case)
	for part in [$Book/Clues, $Book/Scenes, $Book/Marks]:
		for child in part.get_children():
			child.queue_free()
	# A outra página só aparece quando o caso dela já começou
	if _case > 1:
		_add_button($Book/Marks, "casebook/PagePrevious", 8, "_on_Page_pressed", [_case - 1])
	if Casebook.SCENES.has(_case + 1) and DataService._get_stage_enabled(_case + 1):
		_add_button($Book/Marks, "casebook/PageNext", 560, "_on_Page_pressed", [_case + 1])
	var clues = Casebook.clues_of(_case)
	for i in range(clues.size()):
		var id = clues[i]["id"]
		var found = id in Casebook.clues()
		_add_button($Book/Clues, "casebook/" + (id + "Small" if found else "ClueLocked"), i * CLUE_SPACING, "_on_Clue_pressed", [id, found])
	var scenes = Casebook.SCENES[_case]
	for i in range(scenes.size()):
		var id = scenes[i]
		var seen = Casebook.has_seen(id)
		_add_button($Book/Scenes, "casebook/" + (id + "Small" if seen else "SceneLocked"), i * SCENE_SPACING, "_on_Scene_pressed", [id, seen])
	if Casebook.is_solved(_case):
		var stamp = Sprite.new()
		stamp.texture = load("res://textures/gui/casebook/Solved.png")
		stamp.scale = Vector2(0.5, 0.5)
		stamp.position = Vector2(522, 240)
		stamp.rotation = -0.05
		$Book/Marks.add_child(stamp)


func _on_Page_pressed(page):
	if _viewing:
		Sound.answer("")
		return
	_case = page
	Sound.answer("swipe")
	_show_case()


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
