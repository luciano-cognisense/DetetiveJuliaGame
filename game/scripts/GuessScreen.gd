extends Node
# Antes do flagrante, o jogador dá um palpite: quem é o ladrão de sono? Quem pegou a bota? Quem levou o nariz? Quem mexe nas estátuas? As pistas já achadas ajudam a pensar.
# Não há resposta errada: qualquer escolha segue para a cena que revela tudo.


const ROOMS = {1: preload("res://scripts/clay/Room.gd"), 2: preload("res://scripts/clay/Beach.gd"), 3: preload("res://scripts/clay/Circus.gd"), 4: preload("res://scripts/clay/Museum.gd")}
const SUSPECTS = {1: ["cat", "bandit", "owl"], 2: ["seagull", "dog", "crab"], 3: ["mage", "rabbit", "acrobat"], 4: ["guard", "restorer", "robot"]}
const SUSPECT_SPACING = 212.0
const CLUE_SPACING = 134.0
# Quanto tempo a escolha fica em destaque antes da cena
const REVEAL_AFTER = 1.3

var _case = GlobalService.current_stage_index
var _chosen = ""


func _ready():
	$Panel.texture = load("res://textures/gui/guess/Panel%d.png" % _case)
	var room = ROOMS[_case].new()
	add_child(room)
	room.build("menu", 2)
	Sound.set_tracks([{1: "ambience_room", 2: "ambience_sea", 3: "ambience_snow", 4: "ambience_museum"}[_case], "stage_%d" % _case], 0.6)
	ScreenFrame.corner($Back, ScreenFrame.LEFT)
	var clues = Casebook.clues_of(_case)
	for i in range(clues.size()):
		var id = clues[i]["id"]
		var photo = Sprite.new()
		photo.texture = load("res://textures/gui/casebook/" + (id + "Small" if id in Casebook.clues() else "ClueLocked") + ".png")
		photo.centered = false
		photo.scale = Vector2(0.5, 0.5) * 0.58
		photo.position.x = i * CLUE_SPACING
		$Clues.add_child(photo)
	var suspects = SUSPECTS[_case]
	for i in range(suspects.size()):
		var button = TouchScreenButton.new()
		button.normal = load("res://textures/gui/guess/" + suspects[i] + ".png")
		button.scale = Vector2(0.5, 0.5)
		button.position.x = i * SUSPECT_SPACING
		button.connect("pressed", self, "_on_Suspect_pressed", [suspects[i], button])
		$Suspects.add_child(button)


func _on_Suspect_pressed(who, button):
	if _chosen != "":
		Sound.answer("")
		return
	_chosen = who
	Casebook.set_guess(_case, who)
	Sound.answer("new_item")
	for other in $Suspects.get_children():
		if other != button:
			other.modulate = Color(0.55, 0.55, 0.62)
	var middle = button.position + button.normal.get_size() * 0.25
	var grow = create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	grow.tween_property(button, "scale", Vector2.ONE * 0.56, 0.3)
	grow.tween_property(button, "position", middle - button.normal.get_size() * 0.28, 0.3)
	get_tree().create_timer(REVEAL_AFTER).connect("timeout", self, "_reveal")


func _reveal():
	GlobalService.play_story(Casebook.scene_before(_case, 19), "res://scenes/screens/LevelScreen.tscn")


func _notification(what):
	if what == MainLoop.NOTIFICATION_WM_GO_BACK_REQUEST:
		Sound.play("back")
		_on_Back_pressed()
	if what == MainLoop.NOTIFICATION_WM_QUIT_REQUEST: #TODO REMOVER QUANDO COMPILAR PRO ANDROID
		_on_Back_pressed()


func _on_Back_pressed():
	if _chosen == "":
		get_tree().change_scene("res://scenes/screens/LevelSelectionScreen.tscn")
