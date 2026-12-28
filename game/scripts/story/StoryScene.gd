extends Spatial
# O que todas as cenas da história usam: o palco, os personagens, os balões de pensamento, a lanterna e a câmera.
# Cada cena define "length", monta o palco em start() e diz em play(time) o que acontece em cada instante.


const Room = preload("res://scripts/clay/Room.gd")
const Julia3D = preload("res://scripts/clay/Julia3D.gd")
const DETECTIVE = ["outfit_detective", "hat", "hand_lantern"]
const INVESTIGATOR = ["outfit_detective", "hat", "hand_magnifier"]
# A silhueta do que está faltando, nos balões
const GHOST = Color("b9b0cf")
const PICTURES = {"moon": 0.36, "cross": 0.95, "magnifier": 0.62, "sleep": 0.85, "footprint": 1.0}

var length = 10.0
# Instantes em que a tela escurece para trocar de lugar
var cuts = []
var room
var julia
var balloon
var _balloon_size = 1.0
var _beam
var _lantern_light
# O que já aconteceu nesta cena
var _done = {}


func start():
	pass


func play(_time):
	pass


# place: índice de ClayKit.PLACES, ou Room.BEA
func set_place(place):
	if room:
		room.free()
		balloon = null
		_beam = null
	room = _new_room(place)
	room.hold_camera()


# As cenas de outros mundos trocam o palco aqui
func _new_room(place):
	var stage = Room.new()
	add_child(stage)
	stage.build("menu", place)
	return stage


func once(name, time, at):
	if time < at or _done.has(name):
		return false
	_done[name] = true
	return true


# who: null para a Júlia, ou um nome de Julia3D.CAST
func add_actor(who, position, facing = 0.0):
	var actor = Julia3D.new(who)
	actor.translation = position
	actor.idle_facing = facing
	room.add_child(actor)
	return actor


func add_prop(model, position, angle = 0.0, scale = 1.0):
	var piece = ClayKit.piece(model, position, angle, scale, "Mesh", ClayKit.model_material(model))
	if ClayKit.has_part(model, "Glow"):
		piece.add_child(ClayKit.piece(model, Vector3(), 0.0, 1.0, "Glow", ClayKit.model_material(model, "Glow")))
	room.add_child(piece)
	return piece


func add_sleep(position, size = 0.7):
	return add_prop("sleep", position, 0.0, size)


# Anda por uma linha de pontos entre dois instantes. Antes e depois, não mexe em nada
func walk(actor, points, from, to, time, pose = Julia3D.Pose.HOP):
	if time < from or time > to + 0.1:
		return
	var total = 0.0
	for i in range(points.size() - 1):
		total += points[i].distance_to(points[i + 1])
	var left = total * clamp((time - from) / (to - from), 0.0, 1.0)
	for i in range(points.size() - 1):
		var step = points[i + 1] - points[i]
		if left <= step.length() or i == points.size() - 2:
			actor.translation = points[i] + step.normalized() * min(left, step.length())
			actor.facing = atan2(step.x, step.z)
			break
		left -= step.length()
	actor.pose = pose if time < to else Julia3D.Pose.IDLE


# Arco de um ponto a outro; height é o quanto sobe no meio
func arc(from, to, t, height):
	return from.linear_interpolate(to, t) + Vector3(0, height * 4.0 * t * (1.0 - t), 0)


func aim(from, to, fov = 34.0):
	room.camera.fov = fov
	room.camera.look_at_from_position(from, to, Vector3.UP)


# Deita o personagem de costas, com a cabeça para o fundo
func lay(actor, position, tilt = 0.22):
	actor.rotation.x = -PI / 2 + tilt
	actor.translation = position


# Balão de pensamento virado para a câmera. pictures: nomes de PICTURES, ou peças prontas (Spatial)
func think(position, size, pictures):
	drop_balloon()
	_balloon_size = size
	balloon = Spatial.new()
	balloon.translation = position
	room.add_child(balloon)
	balloon.look_at(2.0 * position - room.camera.translation, Vector3.UP)
	balloon.add_child(ClayKit.piece("thought", Vector3(), 0.0, 1.0, "Mesh", ClayKit.material(Color.white, 0.3, 0.0, 0.45)))
	for picture in pictures:
		if picture is String:
			var piece = ClayKit.piece(picture, Vector3(0, 0.02, 0.12 if picture != "cross" else 0.26), 0.0, PICTURES[picture], "Mesh", ClayKit.material(Color.white, 0.4, 0.0, 0.15))
			if picture == "footprint":
				piece.rotation = Vector3(PI / 2, 0, 0.5)
				piece.material_override = ClayKit.material(Color("8a6ad8"))
			balloon.add_child(piece)
		else:
			balloon.add_child(picture)
	for child in balloon.get_children():
		if child is MeshInstance:
			child.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	balloon.scale = Vector3.ONE * 0.01
	balloon.create_tween().tween_property(balloon, "scale", Vector3.ONE * size, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# Para as fotos: o balão já aberto, sem esperar a animação
func settle_balloon():
	if balloon:
		balloon.scale = Vector3.ONE * _balloon_size


func drop_balloon():
	if balloon:
		balloon.queue_free()
		balloon = null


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


# Só o rosto de alguém, para dentro de um balão
func face(who, position, size, mood):
	var small = portrait(who, position - Vector3(0, 1.02 * size, 0), size, mood)
	small.wear([])
	return small


# Personagem em miniatura, para dentro de um balão
func portrait(who, position, size, mood = null, secret = false):
	var small = Julia3D.new(who)
	small.translation = position
	small.scale = Vector3(size, size, size * 0.4)
	small.mood = mood
	if secret:
		small.silhouette(Color("2b2350"))
	return small


# O facho da lanterna no chão
func light_beam():
	_beam = MeshInstance.new()
	_beam.mesh = ClayKit.halo_mesh()
	_beam.material_override = ClayKit.halo_material(Color("ffe9a0"), 0.75)
	_beam.scale = Vector3.ONE * 2.1
	_beam.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	room.add_child(_beam)
	_lantern_light = OmniLight.new()
	_lantern_light.light_color = Color("ffe6a8")
	_lantern_light.light_energy = 0.7
	_lantern_light.omni_range = 2.2
	room.add_child(_lantern_light)


func move_beam(at):
	_beam.translation = at + Vector3(0, 0.03, 0)
	_lantern_light.translation = at + Vector3(0, 1.0, 0.3)


# O facho corre de uma ponta à outra e acende as pegadas por onde passa
func reveal(trail, from, to, amount):
	var at = from.linear_interpolate(to, amount)
	move_beam(at)
	for piece in trail:
		if amount > 0.0 and not piece.visible and from.distance_to(at) > from.distance_to(piece.translation) - 0.1:
			piece.visible = true
			Sound.play("step_room", 0.5)


# Tira o personagem de cena ou traz de volta (Julia3D cuida do próprio "visible")
func on_stage(actor, value):
	actor.emerged = 1.0 if value else 0.0
	actor.visible = value


func hide_all(pieces):
	for piece in pieces:
		piece.visible = false


func burst(position, color, amount = 36):
	var puff = Julia3D.confetti(color)
	puff.amount = amount
	puff.scale_amount = 0.55
	puff.initial_velocity = 3.4
	puff.translation = position
	puff.one_shot = true
	room.add_child(puff)
	puff.emitting = true
