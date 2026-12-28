extends Node
# As telas foram desenhadas para 800x480. Em celulares mais compridos (ou tablets), o cenário
# 3D ocupa a tela inteira e a interface fica centralizada, sem tarjas pretas.


const BASE = Vector2(800, 480)
# Botões de canto (voltar, menu, sair): tamanho na tela e distância até a borda
const CORNER_SCALE = 0.42
const CORNER_SIZE = 67.0
const CORNER_MARGIN = Vector2(16, 10)

enum {LEFT, RIGHT}

var _corners = []
var _groups = []


func _ready():
	get_viewport().connect("size_changed", self, "_center")
	_center()


func _center():
	var root = get_viewport()
	var transform = Transform2D.IDENTITY
	transform.origin = _extra().round()
	root.canvas_transform = transform
	for i in range(_corners.size() - 1, -1, -1):
		if _corners[i][0].get_ref():
			_place_corner(_corners[i][0].get_ref(), _corners[i][1])
		else:
			_corners.remove(i)
	for i in range(_groups.size() - 1, -1, -1):
		if _groups[i][0].get_ref():
			_place_group(_groups[i])
		else:
			_groups.remove(i)


# Quanto a tela passa da área de 800x480, de cada lado
func _extra():
	return (get_viewport().get_visible_rect().size - BASE) / 2.0


# O canto de cima da tela de verdade, nas coordenadas da interface
func top_left():
	return -_extra().round()


# Encosta um botão no canto de cima da tela, qualquer que seja a proporção dela
func corner(button, side):
	button.scale = Vector2(CORNER_SCALE, CORNER_SCALE)
	_corners.append([weakref(button), side])
	_place_corner(button, side)


func _place_corner(button, side):
	var extra = _extra()
	var x = CORNER_MARGIN.x - extra.x if side == LEFT else BASE.x + extra.x - CORNER_MARGIN.x - CORNER_SIZE
	button.position = Vector2(x, CORNER_MARGIN.y - extra.y).round()


# Em telas estreitas, encolhe um pouco os itens de um menu para abrir lugar ao botão do canto esquerdo.
# left e right: onde os itens começam e terminam no desenho original
func make_room(parent, left, right):
	var items = []
	for item in parent.get_children():
		items.append([item, item.position, item.scale])
	_groups.append([weakref(parent), items, left, right])
	_place_group(_groups[-1])


func _place_group(group):
	var extra = _extra()
	var needed = CORNER_MARGIN.x * 1.5 + CORNER_SIZE
	var start = group[2]
	var shrink = 1.0
	# Em tablets o botão cabe acima dos itens
	if group[2] + extra.x < needed and extra.y < 40.0:
		start = needed - extra.x
		shrink = (group[3] - start) / (group[3] - group[2])
	for item in group[1]:
		item[0].position = Vector2(start + (item[1].x - group[2]) * shrink, BASE.y / 2.0 + (item[1].y - BASE.y / 2.0) * shrink)
		item[0].scale = item[2] * shrink
