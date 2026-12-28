extends Node


# O fundo de cada mundo
const ROOMS = {1: preload("res://scripts/clay/Room.gd"), 2: preload("res://scripts/clay/Beach.gd"), 3: preload("res://scripts/clay/Circus.gd"), 4: preload("res://scripts/clay/Museum.gd")}


# Called when the node enters the scene tree for the first time.
func _ready():
	Sound.set_tracks(["theme"], 0.5)
	ScreenFrame.corner($Back, ScreenFrame.LEFT)
	ScreenFrame.make_room($"Level Buttons", 32.0, 784.0)
	var room = ROOMS[GlobalService.current_stage_index].new()
	add_child(room)
	room.build("menu")
	$Soon.visible = not LevelService.is_ready(GlobalService.current_stage_index, 24)
	for i in range(1, 25):
		if DataService._get_level_enabled(i):
			get_node("Level Buttons/" + String(i)).normal = load("res://textures/gui/buttons/atlases/ButtonStage" + String(GlobalService.current_stage_index) + "LevelEnabled.tres")
			if Wardrobe.hidden_in(GlobalService.current_stage_index, i):
				_hang_badge(get_node("Level Buttons/" + String(i)), "collection/Hanger")
			elif Casebook.clue_in(GlobalService.current_stage_index, i):
				_hang_badge(get_node("Level Buttons/" + String(i)), "casebook/ClueBadge")
			get_node("Level Buttons/" + String(i) + "/Label").visible = true
			get_node("Level Buttons/" + String(i) + "/Medal").texture = load("res://textures/gui/others/atlases/Medal" + DataService._get_level_medal(i) + ".tres")
		else:
			get_node("Level Buttons/" + String(i)).normal = load("res://textures/gui/buttons/atlases/ButtonStage" + String(GlobalService.current_stage_index) + "LevelDisabled.tres")


# Marca a fase que ainda esconde algo: cabide (armário) ou lupa (pista)
func _hang_badge(button, picture):
	var badge = Sprite.new()
	badge.texture = load("res://textures/gui/" + picture + ".png")
	badge.position = Vector2(166, 22)
	button.add_child(badge)


func _notification(what):
	if what == MainLoop.NOTIFICATION_WM_GO_BACK_REQUEST:
		Sound.play("back")
		_on_Back_pressed()
	if what == MainLoop.NOTIFICATION_WM_QUIT_REQUEST: #TODO REMOVER QUANDO COMPILAR PRO ANDROID
		_on_Back_pressed()


func _on_Back_pressed():
	get_tree().change_scene("res://scenes/screens/StageSelectionScreen.tscn")


func _on_LevelButton_pressed(level_index):
	if DataService._get_level_enabled(level_index):
		GlobalService.open_level(level_index)
	else:
		Sound.answer("blocked")
