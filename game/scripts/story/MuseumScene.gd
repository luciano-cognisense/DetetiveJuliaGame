extends "res://scripts/story/StoryScene.gd"
# O que as cenas do Mundo 4 usam a mais: as salas do museu, as estátuas e o robô de limpeza.


const Museum = preload("res://scripts/clay/Museum.gd")
const Robot3D = preload("res://scripts/clay/Robot3D.gd")
# Lugares, na ordem de Museum.MUSEUM_PLACES
const HALL = 0
const EGYPT = 1
const DINOS = 2
const SPACE = 3
# O robô empurra encostado na estátua
const REACH = 0.66

var _morning = false


func _new_room(place):
	var stage = Museum.new()
	add_child(stage)
	stage.build("story", place, _morning)
	return stage


# model: "statue_lady", "statue_cat" ou "statue_sage"
func add_statue(model, position, facing = 0.0):
	var statue = Spatial.new()
	statue.translation = position
	statue.rotation.y = facing
	statue.add_child(ClayKit.piece(model))
	for part in ["Eyes", "Wink"]:
		if ClayKit.has_part(model, part):
			var eyes = ClayKit.piece(model, Vector3(), 0.0, 1.0, part, ClayKit.character_material())
			eyes.name = part
			eyes.visible = part == "Eyes"
			statue.add_child(eyes)
	room.add_child(statue)
	return statue


func wink(statue, value):
	statue.get_node("Eyes").visible = not value
	statue.get_node("Wink").visible = value


func add_robot(position, facing = 0.0, held = ""):
	var robot = Robot3D.new()
	robot.translation = position
	robot.facing = facing
	robot.hold(held)
	room.add_child(robot)
	return robot


# O robô anda por uma linha de pontos, como StoryScene.walk faz com as pessoas
func roll(robot, points, from, to, time, pose = Robot3D.Pose.TROT):
	if time < from or time > to + 0.1:
		return
	walk(robot, points, from, to, time, pose)
	if time >= to:
		robot.pose = Robot3D.Pose.STAND


# O robô leva uma estátua de um ponto a outro, empurrando por trás
func push(robot, statue, from, to, start, end, time):
	if time < start or time > end + 0.1:
		return
	var ahead = (to - from).normalized()
	statue.translation = from.linear_interpolate(to, smoothstep(start, end, time))
	robot.translation = statue.translation - ahead * REACH
	robot.facing = atan2(ahead.x, ahead.z)
	robot.pushing = time < end
	robot.pose = Robot3D.Pose.TROT if time < end else Robot3D.Pose.STAND


# A estátua dentro de um balão. A origem delas é nos pés. Com "color", só a silhueta
func statue_picture(model, x, size = 0.62, color = null):
	return picture(model, x, -0.52 * size / 0.62, size, color)


# O lugar vazio, visto de cima, dentro de um balão
func spot_picture(x, y, size):
	var piece = picture("spot", x, y, size)
	piece.rotation.x = 1.0
	return piece


func star_picture(x, y, size):
	var piece = picture("sticker", x, y, size)
	piece.rotation.x = PI / 2
	return piece


# Sai de cena deslizando, cada vez mais depressa
func glide_away(actor, from, direction, start, time, duration = 1.5):
	if time < start:
		return
	actor.pose = Julia3D.Pose.SLIDE
	actor.facing = atan2(direction.x, direction.z)
	var along = clamp((time - start) / duration, 0.0, 1.0)
	actor.translation = from + direction * along * along
