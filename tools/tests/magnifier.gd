extends SceneTree
# A lupa: no armário (também para quem vem da versão 0.7) e na foto da pista, com toques de verdade.
#   cd game && godot_headless --path . -s ../tools/tests/magnifier.gd
class NoFile:
	func open(_p, _m): pass
	func store_line(_l): pass
	func close(): pass
var t = 0.0
var step = 0
var s
var failures = 0
func ok(what, v):
	print("ok    " if v else "FALHA ", what)
	failures += 0 if v else 1
func at(p): return (root.get_final_transform() * root.canvas_transform).xform(p)
func touch(p):
	var e = InputEventScreenTouch.new()
	e.position = p
	e.pressed = true
	Input.parse_input_event(e)
	e = InputEventScreenTouch.new()
	e.position = p
	e.pressed = false
	Input.parse_input_event(e)
	Input.flush_buffered_events()
func _idle(d):
	t += d
	var data = root.get_node("DataService")
	var w = root.get_node("Wardrobe")
	var g = root.get_node("GlobalService")
	if step == 0 and t > 0.1:
		root.get_node("Sound").muted = true
		data.save_game = NoFile.new()
		data._create_game_data()
		ok("jogador novo começa com a lupa", "hand_magnifier" in w.outfit())
		data.game_data.erase("glass_given")
		data.game_data.erase("treasures_news")
		data.game_data["outfit"] = {"outfit": "outfit_detective", "hand": "hand_lantern"}
		ok("save da 0.7 ganha a lupa e fica com a lanterna", w.outfit() == ["outfit_detective", "hand_lantern", "hand_magnifier"] and w.has_news())
		w.toggle(w.ITEMS[5])
		ok("tirar a lupa vale", w.ITEMS[5]["id"] == "hand_magnifier" and not "hand_magnifier" in w.outfit())
		w.toggle(w.ITEMS[5])
		g.current_stage_index = 2
		g.current_level_index = 8
		g.opened = true
		root.get_node("ClayKit").last_level = [2, 8]
		change_scene("res://scenes/screens/LevelScreen.tscn")
		step = 1
		t = 0
	elif step == 1 and t > 0.5:
		s = current_scene
		s.steps_made = 8
		s.treasure_taken = true
		s.hud.collect()
		s._finish_level()
		step = 2
		t = 0
	elif step == 2 and t > 4.2:
		ok("a foto abre sozinha depois da vitória", is_instance_valid(s.viewer) and s.viewer.visible)
		touch(at(Vector2(560, 340)))
		step = 3
		t = 0
	elif step == 3 and t > 0.3:
		ok("o toque fecha a foto e não aperta Próxima", current_scene == s and not is_instance_valid(s.viewer))
		touch(at(Vector2(560, 340)))
		step = 4
		t = 0
	elif step == 4 and t > 0.5:
		ok("o toque seguinte aperta Próxima", current_scene != s and g.current_level_index == 9)
		root.get_node("Casebook").news = "clue_4"
		change_scene("res://scenes/screens/CasebookScreen.tscn")
		step = 5
		t = 0
	elif step == 5 and t > 3.2:
		ok("o caderno abre a pista nova", current_scene.get_node("Viewer").visible)
		touch(at(root.get_node("ScreenFrame").top_left() + Vector2(45, 40)))
		step = 6
		t = 0
	elif step == 6 and t > 0.3:
		ok("fechar sobre a seta não sai do caderno", current_scene.name == "Root" and current_scene.has_node("Book") and not current_scene.get_node("Viewer").visible)
		touch(at(root.get_node("ScreenFrame").top_left() + Vector2(45, 40)))
		step = 7
		t = 0
	elif step == 7 and t > 0.4:
		ok("a seta volta", not current_scene.has_node("Book"))
		print("Falhas: ", failures)
		OS.exit_code = 1 if failures else 0
		quit()
