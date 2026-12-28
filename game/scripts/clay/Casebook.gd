extends Node
# Caderno da Júlia: os casos, as pistas (fotos escondidas nas fases) e as cenas da história.
# Guarda no save quais pistas já foram achadas.


# As cenas de cada mundo, na ordem: a abertura, as que vêm antes das fases 7, 13 e 19, e o final
const SCENES = {
	1: ["opening", "scene_2", "scene_3", "scene_4", "ending"],
	2: ["boot_opening", "boot_rocks", "boot_lady", "boot_dog", "boot_ending"],
	3: ["circus_opening", "circus_backstage", "circus_yard", "circus_lake", "circus_ending"],
	4: ["museum_opening", "museum_egypt", "museum_dinos", "museum_space", "museum_ending"]}
# Três pistas por mundo. "cell" segue as regras de Wardrobe.ITEMS: fora do caminho mais curto, com folga
# no limite de movimentos, e nunca na mesma fase de uma peça do armário. "model" é a foto que aparece na fase
# e "detail", o ponto da foto grande (0 a 1) em que a lupa para
const CLUES = [
	{"id": "clue_1", "model": "clue", "stage": 1, "level": 2, "cell": Vector2(12, 6), "detail": Vector2(0.46, 0.74)},
	{"id": "clue_2", "model": "clue_sleep", "stage": 1, "level": 9, "cell": Vector2(14, 4), "detail": Vector2(0.48, 0.77)},
	{"id": "clue_3", "model": "clue_scrap", "stage": 1, "level": 17, "cell": Vector2(15, 11), "detail": Vector2(0.51, 0.71)},
	{"id": "clue_4", "model": "clue_bite", "stage": 2, "level": 8, "cell": Vector2(16, 4), "detail": Vector2(0.64, 0.61)},
	{"id": "clue_5", "model": "clue_paw", "stage": 2, "level": 11, "cell": Vector2(8, 8), "detail": Vector2(0.655, 0.72)},
	{"id": "clue_6", "model": "clue_fur", "stage": 2, "level": 15, "cell": Vector2(11, 5), "detail": Vector2(0.63, 0.58)},
	{"id": "clue_7", "model": "clue_carrot", "stage": 3, "level": 8, "cell": Vector2(14, 4), "detail": Vector2(0.65, 0.82)},
	{"id": "clue_8", "model": "clue_slipper", "stage": 3, "level": 14, "cell": Vector2(14, 6), "detail": Vector2(0.74, 0.68)},
	{"id": "clue_9", "model": "clue_scarf", "stage": 3, "level": 16, "cell": Vector2(12, 6), "detail": Vector2(0.65, 0.8)},
	{"id": "clue_10", "model": "clue_trail", "stage": 4, "level": 8, "cell": Vector2(14, 7), "detail": Vector2(0.68, 0.66)},
	{"id": "clue_11", "model": "clue_brush", "stage": 4, "level": 12, "cell": Vector2(15, 6), "detail": Vector2(0.62, 0.74)},
	{"id": "clue_12", "model": "clue_socket", "stage": 4, "level": 16, "cell": Vector2(8, 7), "detail": Vector2(0.63, 0.33)},
]

# A última pista achada, que o caderno abre sozinho
var news = ""


# As pistas de um caso
func clues_of(stage):
	var found = []
	for clue in CLUES:
		if clue["stage"] == stage:
			found.append(clue)
	return found


# O ponto da foto que a lupa mostra
func detail_of(id):
	for clue in CLUES:
		if clue["id"] == id:
			return clue["detail"]
	return Vector2(0.5, 0.5)


# O caso de uma pista
func case_of(id):
	for clue in CLUES:
		if clue["id"] == id:
			return clue["stage"]
	return 1


# A cena que leva a uma fase, ou "" se não há nenhuma antes dela
func scene_before(stage, level):
	var order = {7: 1, 13: 2, 19: 3}
	return SCENES[stage][order[level]] if SCENES.has(stage) and order.has(level) else ""


func clues():
	if not DataService.game_data.has("clues"):
		DataService.game_data["clues"] = []
	return DataService.game_data["clues"]


# A pista que ainda está solta nesta fase, ou null
func clue_in(stage, level):
	for clue in CLUES:
		if clue["stage"] == stage and clue["level"] == level and not clue["id"] in clues():
			return clue
	return null


func keep(clue):
	if clue["id"] in clues():
		return
	clues().append(clue["id"])
	news = clue["id"]
	DataService.game_data["clue_news"] = true
	DataService._save_game_data()


func has_news():
	return DataService.game_data.get("clue_news", false)


func mark_seen():
	news = ""
	DataService.game_data["clue_news"] = false
	DataService._save_game_data()


# Cada cena da história toca sozinha uma vez; depois, só quando o jogador pedir
func has_seen(scene):
	return scene in DataService.game_data.get("scenes_seen", [])


func mark_scene_seen(scene):
	if not has_seen(scene):
		DataService.game_data["scenes_seen"] = DataService.game_data.get("scenes_seen", []) + [scene]
		DataService._save_game_data()


# O palpite de quem é o culpado. Não há resposta errada: ele só fica guardado
func set_guess(stage, who):
	DataService.game_data["guess" if stage == 1 else "guess_" + String(stage)] = who
	DataService._save_game_data()


func is_solved(stage):
	return has_seen(SCENES[stage][-1])
