extends "res://scripts/story/StoryScene.gd"
# O que as cenas do Mundo 2 usam a mais: o palco da praia, o cachorro, a bicicleta rosa e os balões com a bota.


const Beach = preload("res://scripts/clay/Beach.gd")
const Dog3D = preload("res://scripts/clay/Dog3D.gd")
const INVESTIGATOR = ["outfit_detective", "hat", "hand_magnifier"]
# Lugares, na ordem de Beach.BEACH_PLACES
const DECK = 0
const ROCKS = 1
const BOARDWALK = 2
const SAND = 3
# A silhueta da bota que falta, nos balões
const GHOST = Color("b9b0cf")
# Onde a mulher fica sentada, no banco do calçadão
const SEAT = Vector3(1.0, -0.21, -0.93)


func _new_room(place):
	var stage = Beach.new()
	add_child(stage)
	stage.build("story", place)
	return stage


func add_dog(position, facing = 0.0, held = "boot"):
	var dog = Dog3D.new()
	dog.translation = position
	dog.facing = facing
	dog.hold(held)
	room.add_child(dog)
	return dog


# O cachorro corre ou trota por uma linha de pontos, como StoryScene.walk faz com as pessoas
func run(dog, points, from, to, time, pose = Dog3D.Pose.RUN):
	if time < from or time > to + 0.1:
		return
	walk(dog, points, from, to, time, pose)
	if time >= to:
		dog.pose = Dog3D.Pose.STAND


# Objeto em pé dentro de um balão. Com "color", só a silhueta dele
func picture(model, x, y, size, color = null, tilt = 0.0):
	var clay = ClayKit.material(Color.white, 0.4, 0.0, 0.15)
	if color:
		# Só a silhueta: o que está faltando
		clay = SpatialMaterial.new()
		clay.flags_unshaded = true
		clay.albedo_color = color
	var piece = ClayKit.piece(model, Vector3(x, y, 0.46 if model == "cross" else 0.16), -PI / 2 if model == "boot" else 0.0, size, "Mesh", clay)
	piece.rotation.z = tilt
	return piece


# O balão fica virado para quem assiste, então a bota aparece de lado
func think_boot(position, size, others = []):
	think(position, size, [picture("boot", -0.30 if others else 0.0, -0.20, 0.95)] + others)


# A bicicleta com ou sem a Júlia em cima. A frente aponta para +Z
func add_bike(position, facing = 0.0):
	var rig = Spatial.new()
	rig.translation = position
	rig.rotation.y = facing
	rig.add_child(ClayKit.piece("bike", Vector3(), -PI / 2, 1.0, "Mesh", ClayKit.material(Color.white, 0.5)))
	room.add_child(rig)
	return rig


# Pedala: as pernas se alternam e o corpo balança de leve
func pedal(rider, time):
	var turn = sin(time * 7.0)
	rider.freeze([Vector2(0.20, 0.95), Vector2(0.20, 0.95)], [Vector2(0.10, 0.75 + 0.35 * turn), Vector2(0.10, 0.75 - 0.35 * turn)], 0.10, 0.03 * turn)


# A mulher da bota, sentada no banco e com um pé descalço
func add_lady(mood):
	var lady = add_actor("lady", SEAT)
	lady.barefoot = true
	lady.seated = true
	lady.mood = mood
	return lady
