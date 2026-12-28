extends Node2D
# Canto esquerdo da fase: contador de movimentos ("4/10") e, embaixo dele, a silhueta do que
# a fase esconde: uma pista do caderno ou uma peça do armário.


const PLATE = Vector2(106, 48)
const MARGIN = Vector2(14, 9)
const DIGIT = 0.29
const DIGIT_STEP = 16.0
const SLASH_STEP = 13.0
const ITEM_SIZE = 50.0
const CALM = Color.white
const WARNING = Color("ffd23c")
const DANGER = Color("ff9a8a")

var _limit = 0
var _steps = -1
var _plate = Node2D.new()
var _digits = Node2D.new()
var _item
var _found


# picture: caminho das imagens "Locked" e "Off", ou "" quando a fase não esconde nada
func build(limit, picture):
	_limit = limit
	var plate = Sprite.new()
	plate.texture = load("res://textures/gui/others/StepCounter.png")
	plate.scale = Vector2(0.5, 0.5)
	_plate.position = PLATE / 2.0
	_plate.add_child(plate)
	_plate.add_child(_digits)
	add_child(_plate)
	if picture != "":
		_item = Sprite.new()
		_found = load(picture + "Off.png")
		_item.texture = load(picture + "Locked.png")
		_item.scale = Vector2.ONE * ITEM_SIZE / _item.texture.get_width()
		_item.position = Vector2(ITEM_SIZE / 2.0, PLATE.y + 5.0 + ITEM_SIZE / 2.0)
		_item.modulate.a = 0.8
		add_child(_item)
	show_steps(0)
	get_viewport().connect("size_changed", self, "_place")
	_place()


func _place():
	position = ScreenFrame.top_left() + MARGIN


# Onde a fila de comandos pode começar
func end():
	return position.x + PLATE.x + 8.0


func show_steps(steps):
	if steps == _steps:
		return
	_steps = steps
	for digit in _digits.get_children():
		digit.queue_free()
	var x = 0.0
	for letter in "%d/%d" % [steps, _limit]:
		var glyph = Sprite.new()
		if letter == "/":
			glyph.texture = load("res://textures/gui/labels/LabelSlash.png")
		else:
			glyph.texture = load("res://textures/gui/labels/atlases/LabelNumberSmall" + letter + ".tres")
		var step = SLASH_STEP if letter == "/" else DIGIT_STEP
		glyph.scale = Vector2(DIGIT, DIGIT)
		glyph.position.x = x + step / 2.0
		x += step
		_digits.add_child(glyph)
	_digits.position = Vector2(-x / 2.0 - 1.0, -1.0)
	var left = _limit - steps
	_digits.modulate = DANGER if left <= 1 else (WARNING if left <= 3 else CALM)
	if steps > 0:
		_pop(_plate, 1.22 if left <= 3 else 1.10, 1.0)


func collect():
	_item.texture = _found
	_item.modulate.a = 1.0
	_pop(_item, 1.6 * ITEM_SIZE / _item.texture.get_width(), ITEM_SIZE / _item.texture.get_width())


func _pop(node, from, to):
	node.scale = Vector2.ONE * from
	create_tween().tween_property(node, "scale", Vector2.ONE * to, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
