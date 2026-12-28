extends Node
# Armário da Júlia: o que existe, o que já foi liberado e o que ela está usando.
# Só muda a aparência. O progresso fica no mesmo arquivo salvo das fases.


# Uma peça por lugar (slot). "gold": total de medalhas de ouro que a libera (0 = já vem liberada).
# "stage", "level" e "cell": peça escondida numa fase, sempre fora do caminho mais curto;
# tools/tests/solve_levels.gd confere que dá para pegar e vencer dentro do limite de movimentos
const ITEMS = [
	{"id": "outfit_detective", "slot": "outfit", "gold": 0},
	{"id": "outfit_pajama", "slot": "outfit", "gold": 2},
	{"id": "outfit_coral", "slot": "outfit", "gold": 4},
	{"id": "outfit_stripes", "slot": "outfit", "gold": 6},
	{"id": "hat", "slot": "head", "gold": 0},
	{"id": "hand_magnifier", "slot": "glass", "gold": 0},
	{"id": "hand_lantern", "slot": "hand", "stage": 1, "level": 4, "cell": Vector2(8, 5)},
	{"id": "hat_straw", "slot": "head", "stage": 2, "level": 4, "cell": Vector2(10, 10)},
	{"id": "hat_top", "slot": "head", "stage": 3, "level": 4, "cell": Vector2(10, 9)},
	{"id": "hat_guard", "slot": "head", "stage": 4, "level": 5, "cell": Vector2(10, 7)},
]
# A lupa tem um lugar só dela ("glass"), para dar para levar a lanterna na outra mão.
# O que ela veste ao abrir o jogo pela primeira vez
const DEFAULT = {"outfit": "outfit_detective", "head": "hat", "glass": "hand_magnifier"}


func gold_medals():
	var total = 0
	for stage in range(1, DataService.STAGES + 1):
		for level in range(1, DataService.LEVELS_PER_STAGE + 1):
			if DataService._get_stage_level_medal(stage, level) == "Gold":
				total += 1
	return total


func _worn():
	if not DataService.game_data.has("outfit"):
		DataService.game_data["outfit"] = DEFAULT.duplicate()
		DataService.game_data["glass_given"] = true
	# Quem já jogava antes de a lupa entrar no armário também começa com ela na mão. Depois disso, só o jogador decide
	if not DataService.game_data.has("glass_given"):
		DataService.game_data["glass_given"] = true
		DataService.game_data["outfit"]["glass"] = DEFAULT["glass"]
		DataService.game_data["treasures_news"] = true
	return DataService.game_data["outfit"]


func found():
	if not DataService.game_data.has("treasures"):
		DataService.game_data["treasures"] = []
	return DataService.game_data["treasures"]


# A peça que ainda está escondida nesta fase, ou null
func hidden_in(stage, level):
	for item in ITEMS:
		if item.has("level") and item["stage"] == stage and item["level"] == level and not item["id"] in found():
			return item
	return null


func keep(item):
	if item["id"] in found():
		return
	found().append(item["id"])
	DataService.game_data["treasures_news"] = true
	DataService._save_game_data()


func is_unlocked(item):
	if item.has("gold"):
		return gold_medals() >= item["gold"]
	return item["id"] in found()


func outfit():
	return _worn().values()


func is_worn(item):
	return _worn().get(item["slot"], "") == item["id"]


# Veste a peça; se já estava vestida, tira. A roupa só se troca por outra
func toggle(item):
	if not is_worn(item):
		_worn()[item["slot"]] = item["id"]
	elif item["slot"] != "outfit":
		_worn().erase(item["slot"])
	DataService._save_game_data()


func unlocked_between(before, after):
	var items = []
	for item in ITEMS:
		if item.has("gold") and item["gold"] > before and item["gold"] <= after:
			items.append(item)
	return items


func has_news():
	return DataService.game_data.get("treasures_news", false) or unlocked_between(DataService.game_data.get("collection_seen", 0), gold_medals()).size() > 0


func mark_seen():
	DataService.game_data["treasures_news"] = false
	DataService.game_data["collection_seen"] = gold_medals()
	DataService._save_game_data()
