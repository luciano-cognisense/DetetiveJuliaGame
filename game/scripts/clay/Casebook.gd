extends Node
# Caderno da Júlia: os casos, as pistas (fotos escondidas nas fases) e as cenas da história.
# Guarda no save quais pistas já foram achadas.


# Cenas da história do Mundo 1, na ordem. As que ainda não existem aparecem trancadas no caderno
const SCENES = ["opening", "scene_2", "scene_3", "scene_4", "ending"]
# Três pistas por mundo. "cell" segue as regras de Wardrobe.ITEMS: fora do caminho mais curto, com folga
# no limite de movimentos, e nunca na mesma fase de uma peça do armário. "model" é a foto que aparece na fase
const CLUES = [
	{"id": "clue_1", "model": "clue", "stage": 1, "level": 2, "cell": Vector2(12, 6)},
	{"id": "clue_2", "model": "clue_sleep", "stage": 1, "level": 9, "cell": Vector2(14, 4)},
	{"id": "clue_3", "model": "clue_scrap", "stage": 1, "level": 17, "cell": Vector2(15, 11)},
]

# A última pista achada, que o caderno abre sozinho
var news = ""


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


# O palpite de quem é o ladrão. Não há resposta errada: ele só fica guardado
func set_guess(who):
	DataService.game_data["guess"] = who
	DataService._save_game_data()


func is_solved():
	return has_seen("ending")
