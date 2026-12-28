extends Node2D


# Declare member variables here. Examples:
var speed
var direction
var is_moving = false
var left_hole = false

var exit_hole_position


# Called when the node enters the scene tree for the first time.
func _ready():
	# Se estágio não é com cenário de gelo ou caverna de cristal, muda reflexo do jogador por sombra
	if(GlobalService.current_stage_index == 2 or GlobalService.current_stage_index == 4):
		get_node("Idle/Reflex").self_modulate = Color(0.0, 0.0, 0.0, 0.75)
		get_node("Sliding/Reflex").self_modulate = Color(0.0, 0.0, 0.0, 0.75)

	_play_animations()


func _move(next_tile):
	is_moving = true
	$Idle.visible = false
	$Sliding.visible = true
	if next_tile == "DryFloor":
		get_node("Sliding/Reflex").visible = false
	else:
		get_node("Sliding/Reflex").visible = true


func _stop(tile):
	is_moving = false
	get_node("Idle").visible = true
	get_node("Sliding").visible = false
	if tile == "DryFloor":
		get_node("Idle/Reflex").visible = false
	else:
		get_node("Idle/Reflex").visible = true


func _enter_in_a_hole(exit_hole):
	is_moving = false
	exit_hole_position = exit_hole.get_position()
	get_node("Sliding/Body").get_sprite_frames().set_animation_speed("default", 20.0)
	get_node("MovingBetweenHoles").play("UserTransforming")
	pass


func _play_animations():
	get_node("Idle/Body").playing = true
	get_node("Idle/Reflex").playing = true
	get_node("Sliding/Body").playing = true
	get_node("Sliding/Reflex").playing = true
	get_node("Walking/Down").playing = true
	get_node("Walking/Up").playing = true
	get_node("Walking/Right").playing = true
	get_node("Walking/Left").playing = true


func _pause_animations():
	get_node("Idle/Body").playing = false
	get_node("Idle/Reflex").playing = false
	get_node("Sliding/Body").playing = false
	get_node("Sliding/Reflex").playing = false
	get_node("Walking/Down").playing = false
	get_node("Walking/Up").playing = false
	get_node("Walking/Right").playing = false
	get_node("Walking/Left").playing = false


func _on_MovingBetweenHoles_animation_came_to_half_stage():
	set_position(exit_hole_position)
	pass


func _on_MovingBetweenHoles_animation_finished(anim_name):
	left_hole = true
	get_node("Sliding/Body").get_sprite_frames().set_animation_speed("default", 7.5)
	pass # Replace with function body.
