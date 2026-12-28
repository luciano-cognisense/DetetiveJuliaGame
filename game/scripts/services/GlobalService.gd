extends Node


const SPLASH = "res://scenes/screens/SplashScreen.tscn"


enum Screen {DEVELOPER, SPLASH, STAGE_SELECTION}
var current_screen = Screen.DEVELOPER

var current_stage_index = 1
var current_level_index = 1
# A abertura da tela inicial só acontece uma vez por sessão
var opened = false
# Para onde o botão de voltar do armário leva
var collection_exit = SPLASH
# O mesmo para o caderno
var casebook_exit = SPLASH
# A cena da história que vai passar e a tela que vem depois dela
var story = "opening"
var story_exit = SPLASH


func play_story(name, exit):
	story = name
	story_exit = exit
	get_tree().change_scene("res://scenes/screens/StoryScreen.tscn")


# A cena que vem antes de uma fase, na ordem da história
const SCENE_BEFORE = {7: "scene_2", 13: "scene_3", 19: "scene_4"}


# Abre uma fase. Se a cena que leva até ela ainda não passou, passa primeiro
func open_level(level):
	current_level_index = level
	var screen = "res://scenes/screens/LevelScreen.tscn"
	var scene = SCENE_BEFORE.get(level, "") if current_stage_index == 1 else ""
	if scene == "" or Casebook.has_seen(scene):
		get_tree().change_scene(screen)
	elif scene == "scene_4":
		# Antes do flagrante, o palpite: quem é o ladrão?
		get_tree().change_scene("res://scenes/screens/GuessScreen.tscn")
	else:
		play_story(scene, screen)
