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


# Abre uma fase. Se a cena que leva até ela ainda não passou, passa primeiro
func open_level(level):
	current_level_index = level
	var screen = "res://scenes/screens/LevelScreen.tscn"
	var scene = Casebook.scene_before(current_stage_index, level)
	if scene == "" or Casebook.has_seen(scene):
		get_tree().change_scene(screen)
	elif level == 19:
		# Antes do flagrante, o palpite: quem foi?
		get_tree().change_scene("res://scenes/screens/GuessScreen.tscn")
	else:
		play_story(scene, screen)
