extends Node2D
# A foto grande de uma pista, por cima da tela. A lupa da Júlia passeia por ela e para no detalhe importante.
# O X ou um toque em qualquer lugar fecha. Usado no caderno e na vitória da fase em que a pista foi achada.


signal closed

const PHOTO = Rect2(-212, -156, 420, 280)
# Raio do vidro na tela, e na imagem Lens.png (tools/clay/gui.py)
const GLASS = 66.0
const LENS_GLASS = 134.0
const ZOOM = 2.1
# Instantes: a lupa entra, e chega ao detalhe
const ENTER = 0.35
const ARRIVE = 2.3

var _age = 0.0
var _arrived = false
var _print = Node2D.new()
var _photo = Sprite.new()
var _lens = Node2D.new()
var _glass = ColorRect.new()
var _path = Curve2D.new()


func _init():
	visible = false


func _ready():
	var shade = ColorRect.new()
	shade.rect_position = Vector2(-800, -480)
	shade.rect_size = Vector2(2400, 1440)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.color = Color(0.05, 0.04, 0.1, 0.72)
	add_child(shade)
	_print.position = Vector2(400, 240)
	add_child(_print)
	var paper = Sprite.new()
	paper.texture = load("res://textures/gui/casebook/PhotoPaper.png")
	paper.scale = Vector2(0.5, 0.5)
	_print.add_child(paper)
	_photo.scale = Vector2(0.5, 0.5)
	_photo.position = PHOTO.get_center()
	_print.add_child(_photo)
	_glass.rect_position = -Vector2.ONE * GLASS
	_glass.rect_size = Vector2.ONE * GLASS * 2.0
	_glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glass.material = ShaderMaterial.new()
	_glass.material.shader = load("res://shaders/lens.shader")
	_glass.material.set_shader_param("reach", Vector2.ONE * GLASS / PHOTO.size)
	_lens.add_child(_glass)
	var frame = Sprite.new()
	frame.texture = load("res://textures/gui/casebook/Lens.png")
	frame.scale = Vector2.ONE * GLASS / LENS_GLASS
	_lens.add_child(frame)
	_print.add_child(_lens)
	# O X mostra que dá para fechar, mas qualquer toque serve
	var cross = Sprite.new()
	cross.texture = load("res://textures/gui/buttons/ButtonNo.png")
	cross.scale = Vector2.ONE * 48.0 / cross.texture.get_width()
	cross.position = PHOTO.position + Vector2(PHOTO.size.x + 8, -4)
	_print.add_child(cross)
	set_process(false)


func open(id):
	_age = 0.0
	_arrived = false
	_photo.texture = load("res://textures/gui/casebook/" + id + ".png")
	_glass.material.set_shader_param("photo", _photo.texture)
	# Entra pela direita, passa pelo alto da foto e desce até o detalhe
	var detail = _at(Casebook.detail_of(id))
	_path.clear_points()
	_path.add_point(Vector2(520, 130))
	_path.add_point(_at(Vector2(0.74, 0.30)), Vector2(90, 20), Vector2(-60, -14))
	_path.add_point(_at(Vector2(0.27, 0.42)), Vector2(20, -70), Vector2(-14, 50))
	_path.add_point(detail, (_at(Vector2(0.27, 0.95)) - detail) * 0.5)
	visible = true
	set_process(true)
	_move_lens()
	# Cai na mesa com um leve giro
	_print.scale = Vector2.ONE * 0.6
	_print.rotation = 0.2
	var drop = create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	drop.tween_property(_print, "scale", Vector2.ONE, 0.3)
	drop.tween_property(_print, "rotation", 0.04, 0.3)


func close():
	Sound.play("back")
	visible = false
	set_process(false)
	emit_signal("closed")


# Um ponto da foto (0 a 1) na medida da tela
func _at(point):
	return PHOTO.position + point * PHOTO.size


func _process(delta):
	_age += delta
	_move_lens()
	if not _arrived and _age >= ARRIVE:
		_arrived = true
		Sound.play("new_item", 0.7)


func _move_lens():
	var way = clamp((_age - ENTER) / (ARRIVE - ENTER), 0.0, 1.0)
	var rest = max(0.0, _age - ARRIVE)
	var spot = _path.interpolate_baked(_path.get_baked_length() * smoothstep(0.0, 1.0, way), true)
	# Depois de chegar, só a mão que não fica bem parada
	_lens.position = spot + Vector2(sin(rest * 1.7), sin(rest * 2.3)) * 1.6 * min(rest, 1.0)
	# Um pulinho de aumento ao achar o detalhe
	var found = 1.0 + 0.16 * exp(-rest * 3.0) * sin(min(rest * 9.0, PI)) if rest > 0.0 else 1.0
	_lens.scale = Vector2.ONE * found
	_glass.material.set_shader_param("center", (_lens.position - PHOTO.position) / PHOTO.size)
	_glass.material.set_shader_param("zoom", lerp(1.6, ZOOM, smoothstep(0.75, 1.0, way)))


# Com a foto aberta, nenhum toque chega à tela de baixo. O toque que abriu não conta
func _input(event):
	if visible and event is InputEventScreenTouch and event.pressed:
		get_tree().set_input_as_handled()
		if _age > 0.25:
			close()
