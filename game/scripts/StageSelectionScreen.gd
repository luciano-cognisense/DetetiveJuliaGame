extends Node


const LEVELS = "res://scenes/screens/LevelSelectionScreen.tscn"


# Called when the node enters the scene tree for the first time.
func _ready():
	Sound.set_tracks(["theme"], 0.5)
	ScreenFrame.corner($Back, ScreenFrame.LEFT)
	ScreenFrame.make_room($Stages, 48.0, 768.0)
	for i in range(1, DataService.STAGES + 1):
		if DataService._get_stage_enabled(i):
			if i > 1:
				get_node("Stages/Stage#" + String(i) + "/DisabledStageSprites").visible = false
			get_node("Stages/Stage#" + String(i) + "/EnabledStageSprites").visible = true
			if _gold_medals_in_stage(i) > 0:
				if _gold_medals_in_stage(i) >= 10:
					get_node("Stages/Stage#" + String(i) + "/EnabledStageSprites/GoldMedals#1").texture = load("res://textures/gui/labels/atlases/LabelNumberSmall" + String(_gold_medals_in_stage(i) / 10) + ".tres")
					get_node("Stages/Stage#" + String(i) + "/EnabledStageSprites/GoldMedals#2").texture = load("res://textures/gui/labels/atlases/LabelNumberSmall" + String(_gold_medals_in_stage(i) % 10) + ".tres")
				else:
					get_node("Stages/Stage#" + String(i) + "/EnabledStageSprites/GoldMedals#2").texture = load("res://textures/gui/labels/atlases/LabelNumberSmall" + String(_gold_medals_in_stage(i)) + ".tres")
		else:
			get_node("Stages/Stage#" + String(i) + "/DisabledStageSprites").visible = true
			get_node("Stages/Stage#" + String(i) + "/EnabledStageSprites").visible = false
			if not LevelService.is_ready(i):
				# O cartão já diz "Em breve": esconde o preço em medalhas
				for n in ["1", "2"]:
					get_node("Stages/Stage#" + String(i) + "/DisabledStageSprites/GoldMedalsRequired#" + n).visible = false


func _notification(what):
	if what == MainLoop.NOTIFICATION_WM_GO_BACK_REQUEST:
		Sound.play("back")
		_on_Back_pressed()
	if what == MainLoop.NOTIFICATION_WM_QUIT_REQUEST: #TODO REMOVER QUANDO COMPILAR PRO ANDROID
		_on_Back_pressed()


func _on_Back_pressed():
	get_tree().change_scene("res://scenes/screens/SplashScreen.tscn")


func _on_StageButton_pressed(stage_index):
	if DataService._get_stage_enabled(stage_index):
		GlobalService.current_stage_index = stage_index
		var opening = Casebook.SCENES[stage_index][0]
		if not Casebook.has_seen(opening):
			GlobalService.play_story(opening, LEVELS)
		else:
			get_tree().change_scene(LEVELS)
	else:
		Sound.answer("blocked")


func _gold_medals_in_stage(stage):
	var gold_medals = 0
	for i in range(1, 25):
		if DataService._get_stage_level_medal(stage, i) == "Gold":
			gold_medals += 1
	return gold_medals
