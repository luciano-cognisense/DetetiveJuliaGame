extends "res://scripts/story/StoryScene.gd"
# O que as cenas do Mundo 3 usam a mais: o palco do circo, o coelho, o boneco de neve e o trapézio.


const Circus = preload("res://scripts/clay/Circus.gd")
const Rabbit3D = preload("res://scripts/clay/Rabbit3D.gd")
const Snowman3D = preload("res://scripts/clay/Snowman3D.gd")
# Lugares, na ordem de Circus.CIRCUS_PLACES
const RING = 0
const BACKSTAGE = 1
const YARD = 2
const LAKE = 3
const WITH_NOSE = ["outfit_clown", "hat_nose"]


func _new_room(place):
	var stage = Circus.new()
	add_child(stage)
	stage.build("story", place)
	return stage


func add_rabbit(position, facing = 0.0, held = ""):
	var rabbit = Rabbit3D.new()
	rabbit.translation = position
	rabbit.facing = facing
	rabbit.hold(held)
	room.add_child(rabbit)
	return rabbit


# O coelho pula por uma linha de pontos, como StoryScene.walk faz com as pessoas
func hop(rabbit, points, from, to, time, pose = Rabbit3D.Pose.RUN):
	if time < from or time > to + 0.1:
		return
	walk(rabbit, points, from, to, time, pose)
	if time >= to:
		rabbit.pose = Rabbit3D.Pose.STAND


func add_snowman(position, facing, nose):
	var snowman = Snowman3D.new()
	snowman.translation = position
	snowman.rotation.y = facing
	snowman.set_nose(nose)
	room.add_child(snowman)
	return snowman


# O trapézio pendurado lá em cima. Girar "rotation.x" ou ".z" faz balançar
func add_trapeze(top):
	var rig = Spatial.new()
	rig.translation = top
	rig.add_child(ClayKit.piece("trapeze", Vector3(0, -3.0, 0)))
	room.add_child(rig)
	return rig


# O nariz dentro de um balão. Com "color", só a silhueta
func nose_picture(x, y, color = null):
	return picture("clown_nose", x, y, 2.0, color)


# Sai de cena deslizando, cada vez mais depressa
func glide_away(actor, from, direction, start, time, duration = 1.5):
	if time < start:
		return
	actor.pose = Julia3D.Pose.SLIDE
	actor.facing = atan2(direction.x, direction.z)
	var along = clamp((time - start) / duration, 0.0, 1.0)
	actor.translation = from + direction * along * along
