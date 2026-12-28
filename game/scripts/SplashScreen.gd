extends Node


const Room = preload("res://scripts/clay/Room.gd")


# Called when the node enters the scene tree for the first time.
func _ready():
	var room = Room.new()
	add_child(room)
	room.build("splash")
	# Sem nada escolhido para a mão, ela leva a lanterna: é noite
	if not "hand_lantern" in Wardrobe.outfit():
		room.julia.wear(Wardrobe.outfit() + ["hand_lantern"])
	Sound.set_tracks(["theme", "ambience_room"])
	$CollectionBadge.visible = Wardrobe.has_news()
	$CasebookBadge.visible = Casebook.has_news()
	ScreenFrame.corner($Quit, ScreenFrame.LEFT)
	_show_stop_motion_status()
	if DataService._get_fx_enabled_status() == true:
		$ToggleFx.normal = load("res://textures/gui/buttons/atlases/ButtonFxEnabled.tres")
	else:
		$ToggleFx.normal = load("res://textures/gui/buttons/atlases/ButtonFxDisabled.tres")
	if not GlobalService.opened:
		GlobalService.opened = true
		_show_interface()


# Ao abrir o jogo, o título e os botões brotam um de cada vez
func _show_interface():
	var tween = Tween.new()
	add_child(tween)
	var start = 0.5
	for node in [$GameLogo, $Play, $Info, $Collection, $Casebook, $ToggleStopMotion, $ToggleFx, $Quit]:
		var texture = node.texture if node is Sprite else node.normal
		var center = node.position + texture.get_size() * node.scale / 2.0
		var time = 0.5 if node in [$GameLogo, $Play] else 0.32
		tween.interpolate_property(node, "scale", Vector2(), node.scale, time, Tween.TRANS_BACK, Tween.EASE_OUT, start)
		tween.interpolate_property(node, "position", center, node.position, time, Tween.TRANS_BACK, Tween.EASE_OUT, start)
		node.position = center
		node.scale = Vector2(0.001, 0.001)
		get_tree().create_timer(start).connect("timeout", self, "_on_piece_shown", [node == $GameLogo])
		start += 0.4 if node in [$GameLogo, $Play] else 0.1
	for badge in [$CollectionBadge, $CasebookBadge]:
		if badge.visible:
			badge.visible = false
			get_tree().create_timer(start + 0.3).connect("timeout", badge, "show")
	tween.start()


func _on_piece_shown(is_logo):
	if is_logo:
		Sound.play("title")
	else:
		Sound.play("swipe", 0.6)


func _notification(what):
	if what == MainLoop.NOTIFICATION_WM_GO_BACK_REQUEST:
		_on_Back_pressed()
	if what == MainLoop.NOTIFICATION_WM_QUIT_REQUEST: #TODO REMOVER QUANDO COMPILAR PRO ANDROID
		_on_Back_pressed()


func _on_Back_pressed():
	Sound.play("back")
	if $Credits.visible:
		$Credits.visible = false
	else:
		if $Exit.visible:
			$Exit.visible = false
		else:
			$Exit.visible = true


func _on_Play_pressed():
	if $Credits.visible or $Exit.visible:
		Sound.answer("")
		return
	get_tree().change_scene("res://scenes/screens/StageSelectionScreen.tscn")


func _on_Info_pressed():
	if $Credits.visible or $Exit.visible:
		Sound.answer("")
		return
	if not $Credits.visible:
		$Credits.visible = true


func _on_ToggleFx_pressed():
	if $Credits.visible or $Exit.visible:
		Sound.answer("")
		return
	DataService._set_fx_enabled_status(not DataService._get_fx_enabled_status())
	if DataService._get_fx_enabled_status() == true:
		$ToggleFx.normal = load("res://textures/gui/buttons/atlases/ButtonFxEnabled.tres")
	else:
		$ToggleFx.normal = load("res://textures/gui/buttons/atlases/ButtonFxDisabled.tres")


func _on_Collection_pressed():
	if $Credits.visible or $Exit.visible:
		Sound.answer("")
		return
	get_tree().change_scene("res://scenes/screens/CollectionScreen.tscn")


func _on_Casebook_pressed():
	if $Credits.visible or $Exit.visible:
		Sound.answer("")
		return
	get_tree().change_scene("res://scenes/screens/CasebookScreen.tscn")


func _on_ToggleStopMotion_pressed():
	if $Credits.visible or $Exit.visible:
		Sound.answer("")
		return
	ClayKit.set_stop_motion(not ClayKit.stop_motion)
	_show_stop_motion_status()


func _show_stop_motion_status():
	$ToggleStopMotion.normal = load("res://textures/gui/buttons/atlases/ButtonStopMotion" + ("Enabled" if ClayKit.stop_motion else "Disabled") + ".tres")


func _on_Yes_pressed():
	get_tree().quit()


# Fecha só no fim do quadro: há botões da tela inicial embaixo, que receberiam o mesmo toque
func _on_No_pressed():
	$Exit.set_deferred("visible", false)


func _on_Close_pressed():
	$Credits.set_deferred("visible", false)


func _on_Quit_pressed():
	if $Credits.visible or $Exit.visible:
		Sound.answer("")
		return
	$Exit.visible = true
