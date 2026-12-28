extends Node


func _on_Transition_animation_finished(anim_name):
	get_tree().set_auto_accept_quit(false) #TODO REMOVER QUANDO COMPILAR PRO ANDROID
	get_tree().change_scene("res://scenes/screens/SplashScreen.tscn")
