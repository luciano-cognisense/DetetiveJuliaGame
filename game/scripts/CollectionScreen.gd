extends Node
# Armário da Júlia: roupas ganhas com medalhas de ouro e o que estava escondido nas fases.


const Room = preload("res://scripts/clay/Room.gd")
const Julia3D = preload("res://scripts/clay/Julia3D.gd")
const COLUMNS = 4
const SPACING = Vector2(101, 112)
const SIZE = 0.44

var _room = Room.new()
var _buttons = []
var _cheer = 0.0


# Called when the node enters the scene tree for the first time.
func _ready():
	add_child(_room)
	_room.build("closet")
	ScreenFrame.corner($Back, ScreenFrame.LEFT)
	Sound.set_tracks(["theme"])
	for i in range(Wardrobe.ITEMS.size()):
		var button = TouchScreenButton.new()
		button.scale = Vector2(SIZE, SIZE)
		button.position = Vector2(i % COLUMNS, i / COLUMNS) * SPACING
		button.connect("pressed", self, "_on_Item_pressed", [Wardrobe.ITEMS[i]])
		$Items.add_child(button)
		_buttons.append(button)
	var digits = String(Wardrobe.gold_medals())
	for i in range(digits.length()):
		var digit = Sprite.new()
		digit.texture = load("res://textures/gui/labels/atlases/LabelNumberSteps" + digits[i] + ".tres")
		digit.centered = false
		digit.scale = Vector2(0.5, 0.5)
		digit.position.x = i * 22
		$Count.add_child(digit)
	Wardrobe.mark_seen()
	_refresh()


func _process(delta):
	_cheer -= delta
	_room.julia.pose = Julia3D.Pose.CHEER if _cheer > 0.0 else Julia3D.Pose.IDLE


func _refresh():
	for i in range(_buttons.size()):
		var item = Wardrobe.ITEMS[i]
		var state = "Locked"
		if Wardrobe.is_unlocked(item):
			state = "On" if Wardrobe.is_worn(item) else "Off"
		_buttons[i].normal = load("res://textures/gui/collection/" + item["id"] + state + ".png")


func _notification(what):
	if what == MainLoop.NOTIFICATION_WM_GO_BACK_REQUEST:
		Sound.play("back")
		_on_Back_pressed()
	if what == MainLoop.NOTIFICATION_WM_QUIT_REQUEST: #TODO REMOVER QUANDO COMPILAR PRO ANDROID
		_on_Back_pressed()


func _on_Back_pressed():
	get_tree().change_scene(GlobalService.collection_exit)
	GlobalService.collection_exit = GlobalService.SPLASH


func _on_Item_pressed(item):
	if not Wardrobe.is_unlocked(item):
		Sound.answer("blocked")
		return
	Wardrobe.toggle(item)
	Sound.answer("wear_on" if Wardrobe.is_worn(item) else "wear_off")
	_room.julia.wear(Wardrobe.outfit())
	if Wardrobe.is_worn(item):
		_cheer = 1.0
	_refresh()
