extends Node
# Antes do flagrante, o jogador dá um palpite: quem é o ladrão de sono? As pistas já achadas ajudam a pensar.
# Não há resposta errada: qualquer escolha segue para a cena que revela tudo.


const Room = preload("res://scripts/clay/Room.gd")
const SUSPECTS = ["cat", "bandit", "owl"]
const SUSPECT_SPACING = 212.0
const CLUE_SPACING = 134.0
# Quanto tempo a escolha fica em destaque antes da cena
const REVEAL_AFTER = 1.3

var _chosen = ""


func _ready():
	var room = Room.new()
	add_child(room)
	room.build("menu", 2)
	Sound.set_tracks(["ambience_room", "stage_1"], 0.6)
	ScreenFrame.corner($Back, ScreenFrame.LEFT)
	for i in range(Casebook.CLUES.size()):
		var id = Casebook.CLUES[i]["id"]
		var photo = Sprite.new()
		photo.texture = load("res://textures/gui/casebook/" + (id + "Small" if id in Casebook.clues() else "ClueLocked") + ".png")
		photo.centered = false
		photo.scale = Vector2(0.5, 0.5) * 0.58
		photo.position.x = i * CLUE_SPACING
		$Clues.add_child(photo)
	for i in range(SUSPECTS.size()):
		var button = TouchScreenButton.new()
		button.normal = load("res://textures/gui/guess/" + SUSPECTS[i] + ".png")
		button.scale = Vector2(0.5, 0.5)
		button.position.x = i * SUSPECT_SPACING
		button.connect("pressed", self, "_on_Suspect_pressed", [SUSPECTS[i], button])
		$Suspects.add_child(button)


func _on_Suspect_pressed(who, button):
	if _chosen != "":
		Sound.answer("")
		return
	_chosen = who
	Casebook.set_guess(who)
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
	GlobalService.play_story("scene_4", "res://scenes/screens/LevelScreen.tscn")


func _notification(what):
	if what == MainLoop.NOTIFICATION_WM_GO_BACK_REQUEST:
		Sound.play("back")
		_on_Back_pressed()
	if what == MainLoop.NOTIFICATION_WM_QUIT_REQUEST: #TODO REMOVER QUANDO COMPILAR PRO ANDROID
		_on_Back_pressed()


func _on_Back_pressed():
	if _chosen == "":
		get_tree().change_scene("res://scenes/screens/LevelSelectionScreen.tscn")
