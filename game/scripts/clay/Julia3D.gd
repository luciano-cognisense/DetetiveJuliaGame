extends Spatial
# A Júlia de massinha. Só cuida da aparência: quem decide o que ela faz é a tela da fase.
# Os outros personagens ({"head", "wear"}) usam o mesmo corpo, com outra cabeça e outra roupa.


enum Pose {IDLE, SLIDE, HOP, CHEER, SAD}

# Quem mais usa o corpo da Júlia: a cabeça e o que veste
const CAST = {
	"didi": {"head": "head_didi", "wear": ["outfit_didi"]},
	"gaia": {"head": "head_gaia", "wear": ["outfit_gaia"]},
	"bea": {"head": "head_bea", "wear": ["outfit_bea"]},
	"bandit": {"head": "head_bandit", "wear": ["outfit_bandit", "back_sack"]},
	# Gente grande: o corpo cresce, e a cabeça nem tanto
	"dad": {"head": "head_dad", "wear": ["outfit_dad"], "size": 1.42, "head_size": 0.76},
	"lady": {"head": "head_lady", "wear": ["outfit_lady"], "size": 1.36, "head_size": 0.76},
	"vendor": {"head": "head_vendor", "wear": ["outfit_vendor"], "size": 1.36, "head_size": 0.76},
	# O circo do Mundo 3. O palhaço começa sem o nariz ("hat_nose")
	"clown": {"head": "head_clown", "wear": ["outfit_clown"], "size": 1.36, "head_size": 0.80},
	"mage": {"head": "head_mage", "wear": ["outfit_mage", "back_cape", "hat_top"], "size": 1.36, "head_size": 0.76},
	"acrobat": {"head": "head_acrobat", "wear": ["outfit_acrobat"]},
	# O museu do Mundo 4
	"guard": {"head": "head_guard", "wear": ["outfit_guard", "hat_guard"], "size": 1.40, "head_size": 0.76},
	"restorer": {"head": "head_restorer", "wear": ["outfit_restorer", "hand_brush"], "size": 1.36, "head_size": 0.76}}

const HIP = Vector3(0.068, 0.47, 0.0)
const SHOULDER = Vector3(0.118, 0.762, 0.0)
const NECK = Vector3(0.0, 0.81, 0.0)
# Mão, a partir do ombro: é onde ela segura as coisas
const HAND = Vector3(0.0, -0.31, 0.02)
# Tudo o que pode aparecer no rosto; cada expressão mostra uma peça de cada linha
const EYES = ["Eyes", "EyesShut", "EyesSleep"]
const BROWS = ["Brows", "BrowsUp", "BrowsSad", "BrowsBrave"]
const MOUTHS = ["Smile", "Open", "Ooh", "Sad"]

# A lupa: a inclinação que já vem no modelo (tools/clay/beach.py), quanto cai para fora e o tamanho ao ser mostrada
const GLASS_TILT = deg2rad(-35.0)
const GLASS_ROLL = 0.6
const GLASS_SIZE = 1.4

# Quanto tempo, parada, ainda olha para onde estava indo
const LOOK_AHEAD = 0.45

var pose = Pose.IDLE
# 1 = visível por inteiro, 0 = dentro do buraco
var emerged = 1.0
var playing = true
var facing = 0.0
var idle_facing = 0.0
# Inclina para trás na tela da fase, para o rosto aparecer na câmera alta
var lean = 0.0
# Expressão fixa: [olhos, sobrancelhas, boca], ou null para a da pose
var mood = null
# Nas fases e nos menus, a lupa fica erguida ao lado dela, com o vidro para a câmera. As cenas têm as suas poses.
# É a inclinação da câmera, em radianos, ou null
var glass_view = null

# Só da mulher da bota: sentada no banco, e com um pé descalço (o esquerdo dela)
var seated = false setget _set_seated
var barefoot = false setget _set_barefoot

var _size = 1.0
var _time = 0.0
var _spin = 0.0
var _tilt = 0.0
var _sway = 0.0
var _squash = 0.0
var _squash_speed = 0.0
var _stretch = 0.0
var _slide_time = 0.0
var _rest = 1.0
var _lurch = 0.0
var _lurch_speed = 0.0
var _hop = 0.0
var _breathe = 0.0
var _surprise = 0.0
var _pose_age = 1.0
# Braços e pernas: abertura para o lado (x) e giro para a frente (y), da esquerda e da direita
var _arms = [Vector2(0.2, 0.0), Vector2(0.2, 0.0)]
var _legs = [Vector2(), Vector2()]
var _nod = 0.0
var _pivot = Spatial.new()
var _body = Spatial.new()
var _head = Spatial.new()
var _arm_nodes = []
var _leg_nodes = []
var _face = {}
var _parts = []
var _clothes = []
# A lupa, quando está na mão
var _glass
var _clay
# A mesma massa, com o contorno de nanquim do desenho
var _inked
var _reflection_clay
var _reflections = []
var _reflecting = true


# who: null para a Júlia, ou um nome de CAST
func _init(who = null):
	who = CAST[who] if who else null
	_clay = ClayKit.character_material()
	_inked = ClayKit.inked_material()
	add_child(_pivot)
	_pivot.add_child(_body)
	_head.translation = NECK
	_body.add_child(_head)
	if who and who.has("size"):
		_size = who["size"]
		_head.scale = Vector3.ONE * who["head_size"]
	var model = who["head"] if who else "julia"
	for part in ["Head", "Hair"] + EYES + BROWS + MOUTHS:
		var piece = ClayKit.piece(model, Vector3(), 0.0, 1.0, part, _inked if part in ["Head", "Hair"] else _clay)
		_head.add_child(piece)
		if not part in ["Head", "Hair"]:
			_face[part] = piece
	for side in [-1, 1]:
		var arm = Spatial.new()
		arm.translation = SHOULDER * Vector3(side, 1, 1)
		_arm_nodes.append(arm)
		_body.add_child(arm)
		var leg = Spatial.new()
		leg.translation = HIP * Vector3(side, 1, 1)
		_leg_nodes.append(leg)
		_body.add_child(leg)
	wear(who["wear"] if who else Wardrobe.outfit())
	_show_face("Eyes", "Brows", "Smile")


func _set_seated(value):
	seated = value
	wear(CAST["lady"]["wear"])


func _set_barefoot(value):
	barefoot = value
	wear(CAST["lady"]["wear"])


# side: 0 é o lado direito dela
func _leg_part(model, side):
	var part = "Leg" + ("Sit" if seated else "") + ("Bare" if barefoot and side == 1 else "")
	return part if ClayKit.has_part(model, part) else "Leg"


# models: uma roupa ("outfit_*"), o chapéu ("hat") e o que leva na mão ("hand_*") ou nas costas ("back_*")
func wear(models):
	for piece in _clothes:
		piece.free()
	_clothes.clear()
	_glass = null
	for model in models:
		if model.begins_with("outfit_"):
			_dress(model, "Torso", _body)
			for i in range(2):
				# O lado direito é o esquerdo espelhado
				_dress(model, "Arm", _arm_nodes[i]).scale.x = [-1, 1][i]
				_dress(model, _leg_part(model, i), _leg_nodes[i]).scale.x = [-1, 1][i]
		elif model.begins_with("hand_"):
			# Com a lupa em uma mão, a lanterna vai na outra
			var hand = 0 if model != "hand_magnifier" and "hand_magnifier" in models else 1
			var piece = _dress(model, "Mesh", _arm_nodes[hand])
			piece.translation = HAND
			if model == "hand_magnifier":
				_glass = piece
			if ClayKit.has_part(model, "Glow"):
				piece.add_child(ClayKit.piece(model, Vector3(), 0.0, 1.0, "Glow", ClayKit.model_material(model, "Glow")))
		elif model.begins_with("back_"):
			var piece = _dress(model, "Mesh", _body)
			if ClayKit.has_part(model, "Glow"):
				piece.add_child(ClayKit.piece(model, Vector3(), 0.0, 1.0, "Glow", ClayKit.material(Color.white, 0.4, 0.0, 1.1)))
		else:
			_dress(model, "Mesh", _head)
	if _reflection_clay:
		add_reflection(_reflection_clay)


func _dress(model, part, parent):
	var piece = ClayKit.piece(model, Vector3(), 0.0, 1.0, part, _inked)
	parent.add_child(piece)
	_clothes.append(piece)
	return piece


# Só o contorno, de uma cor lisa: quem ainda não foi descoberto
func silhouette(color):
	var flat = SpatialMaterial.new()
	flat.flags_unshaded = true
	flat.albedo_color = color
	for piece in _meshes(_pivot):
		piece.material_override = flat


func _meshes(node):
	var found = [node] if node is MeshInstance else []
	for child in node.get_children():
		found += _meshes(child)
	return found


func add_reflection(clay):
	_reflection_clay = clay
	for copy in _reflections:
		if is_instance_valid(copy):
			copy.free()
	_reflections.clear()
	for piece in _meshes(_pivot):
		if piece in _face.values():
			continue
		var copy = MeshInstance.new()
		copy.mesh = piece.mesh
		copy.material_override = clay
		copy.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
		copy.extra_cull_margin = 4.0
		copy.visible = _reflecting
		piece.add_child(copy)
		_reflections.append(copy)


func show_reflection(value):
	_reflecting = value
	for copy in _reflections:
		copy.visible = value


# Pose fixa, para fotos e cenas. arms/legs: [esquerda, direita], cada uma (abertura, giro para a frente)
func freeze(arms, legs = [Vector2(), Vector2()], tilt = 0.0, sway = 0.0, nod = 0.0):
	playing = false
	_arms = arms
	_legs = legs
	_tilt = tilt
	_sway = sway
	_nod = nod
	_spin = idle_facing
	if mood:
		_show_face(mood[0], mood[1], mood[2])
	_apply_pose()


func _show_face(eyes, brows, mouth):
	for part in _face:
		_face[part].visible = part in [eyes, brows, mouth]


# Bolinhas de massa das festas
static func confetti(extra_color):
	var confetti = CPUParticles.new()
	var ball = SphereMesh.new()
	ball.radius = 0.085
	ball.height = 0.17
	ball.radial_segments = 8
	ball.rings = 4
	confetti.mesh = ball
	var paint = SpatialMaterial.new()
	paint.vertex_color_use_as_albedo = true
	paint.flags_unshaded = true
	confetti.material_override = paint
	var colors = Gradient.new()
	colors.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	colors.offsets = PoolRealArray([0.0, 0.25, 0.5, 0.75])
	colors.colors = PoolColorArray([Color("ff6f61"), Color("ffd23c"), Color("4fc3e8"), extra_color])
	confetti.color_initial_ramp = colors
	confetti.amount = 60
	confetti.lifetime = 2.2
	confetti.explosiveness = 0.55
	confetti.direction = Vector3.UP
	confetti.spread = 38.0
	confetti.initial_velocity = 7.5
	confetti.initial_velocity_random = 0.45
	confetti.gravity = Vector3(0, -8.0, 0)
	confetti.scale_amount_random = 0.5
	return confetti


func bump():
	_squash_speed = -6.0
	_lurch_speed = 6.0
	_surprise = 0.45


# Para onde o corpo se vira ao deslizar. De lado, um pouco aberto para a câmera, para o rosto aparecer
func _heading():
	return facing - 0.42 * sin(facing)


func _process(delta):
	if not playing:
		return
	delta = min(delta, 0.05)
	_time += delta
	_surprise -= delta
	# Mola do "amassa e volta" ao bater
	_squash_speed += (-_squash * 260.0 - _squash_speed * 13.0) * delta
	_squash += _squash_speed * delta
	_lurch_speed += (-_lurch * 190.0 - _lurch_speed * 11.0) * delta
	_lurch += _lurch_speed * delta

	var target_tilt = lean * cos(_spin) if pose in [Pose.IDLE, Pose.HOP] else lean
	var breath = sin(_time * 2.6)
	var arms = [Vector2(0.30 + 0.03 * breath, 0.05), Vector2(0.30 + 0.03 * breath, 0.05)]
	var legs = [Vector2(0.05, 0), Vector2(0.05, 0)]
	var target_sway = 0.0
	var target_stretch = 0.0
	var target_nod = 0.0
	_hop = 0.0
	_breathe = 0.010 * breath
	var surfing = pose == Pose.SLIDE and emerged > 0.99
	_slide_time = _slide_time + delta if surfing else 0.0
	if surfing or pose == Pose.HOP:
		_rest = 0.0
	match pose:
		Pose.SLIDE:
			_breathe = 0.0
			if surfing:
				# Em pé, com um pé na frente do outro e os braços abertos, se equilibrando.
				# Subindo a tela, inclina-se para a frente, senão a câmera alta só veria o chapéu.
				var wobble = sin(_time * 10.0)
				target_tilt = -0.16 - 0.30 * cos(facing) - 0.10 * abs(sin(facing))
				arms = [Vector2(1.45 + 0.38 * wobble, 0.15), Vector2(1.45 - 0.38 * wobble, 0.15)]
				legs = [Vector2(0.24, 0.30 + 0.06 * wobble), Vector2(0.20, -0.30 + 0.06 * wobble)]
				target_sway = 0.13 * wobble
				target_stretch = 0.02 + 0.12 * exp(-_slide_time * 7.0)
				_spin = lerp_angle(_spin, _heading(), 1.0 - exp(-22.0 * delta))
			else:
				# Pelos buracos, passa encolhida e girando
				target_tilt = -0.45
				arms = [Vector2(2.5, 0.0), Vector2(2.5, 0.0)]
				_spin += delta * 26.0
				_rest = 1.0
		Pose.HOP:
			var step = sin(_time * 13.0)
			_hop = abs(step) * 0.12
			arms = [Vector2(0.35, -0.8 * step), Vector2(0.35, 0.8 * step)]
			legs = [Vector2(0.03, 0.7 * step), Vector2(0.03, -0.7 * step)]
		Pose.CHEER:
			_hop = abs(sin(_time * 6.0)) * 0.30
			var shake = 0.25 * sin(_time * 16.0)
			arms = [Vector2(2.05 + shake, 0.25), Vector2(2.05 - shake, 0.25)]
			legs = [Vector2(0.10 + _hop, 0), Vector2(0.10 + _hop, 0)]
		Pose.SAD:
			target_tilt = 0.10
			target_nod = 0.32
			arms = [Vector2(0.06, 0.12), Vector2(0.06, 0.12)]
			_breathe = -0.04 + 0.015 * sin(_time * 1.6)
	if _glass and glass_view != null and pose == Pose.IDLE:
		# Parada, segura a lupa erguida
		arms[1] = Vector2(0.62 + 0.03 * breath, 0.55)
	var ease_arms = 1.0 - exp(-15.0 * delta)
	for i in range(2):
		_arms[i] = _arms[i].linear_interpolate(arms[i], ease_arms)
		_legs[i] = _legs[i].linear_interpolate(legs[i], ease_arms)
	_sway = lerp(_sway, target_sway, 1.0 - exp(-14.0 * delta))
	_nod = lerp(_nod, target_nod, 1.0 - exp(-10.0 * delta))
	if pose != Pose.SLIDE:
		# Ao parar, continua olhando para onde ia por um instante antes de se virar para a câmera
		_rest += delta
		if not pose in [Pose.IDLE, Pose.HOP]:
			_rest = 1.0
		var target = idle_facing
		if pose == Pose.HOP:
			target = facing
		elif _rest < LOOK_AHEAD:
			target = _heading()
		_spin = lerp_angle(_spin, target, 1.0 - exp(-14.0 * delta))
	_tilt = lerp(_tilt, target_tilt, 1.0 - exp(-14.0 * delta))
	_stretch = lerp(_stretch, target_stretch, 1.0 - exp(-20.0 * delta))

	# Em stop motion a pose só troca 12 vezes por segundo; o deslizar pela fase continua suave
	_pose_age += delta
	if ClayKit.stop_motion and _pose_age < 1.0 / 12.0 and emerged > 0.99:
		return
	_pose_age = 0.0
	_choose_face()
	_apply_pose()


func _choose_face():
	if mood:
		_show_face(mood[0], mood[1], mood[2])
		return
	# Pisca de tempos em tempos
	var eyes = "EyesSleep" if fmod(_time, 3.4) < 0.12 else "Eyes"
	if _surprise > 0.0 and pose == Pose.IDLE:
		_show_face("Eyes", "BrowsUp", "Ooh")
	elif pose == Pose.CHEER:
		_show_face("EyesShut", "BrowsUp", "Open")
	elif pose == Pose.SAD:
		_show_face(eyes, "BrowsSad", "Sad")
	elif pose == Pose.SLIDE:
		_show_face("Eyes", "BrowsUp", "Open")
	else:
		_show_face(eyes, "Brows", "Smile")


func _apply_pose():
	_pivot.rotation.y = _spin
	_body.rotation.x = _tilt + _lurch * 0.6
	_body.rotation.z = _sway
	_body.scale = Vector3(1.0 - _stretch * 0.45, 1.0 + _stretch, 1.0 - _stretch * 0.45)
	_body.translation = Vector3(0, _hop, _tilt * -0.16)
	var s = 1.0 + _squash + _breathe
	var size = lerp(0.45, 1.0, emerged)
	_pivot.scale = Vector3(2.0 - s, s, 2.0 - s) * size * _size
	_pivot.translation.y = -(1.0 - emerged) * 1.1
	visible = emerged > 0.02
	for i in range(2):
		var side = [-1, 1][i]
		_arm_nodes[i].rotation = Vector3(-_arms[i].y, 0, side * _arms[i].x)
		# As pernas compensam a inclinação do corpo, para os pés ficarem no chão
		_leg_nodes[i].rotation = Vector3(-_legs[i].y - _body.rotation.x * 0.8, 0, side * _legs[i].x - _sway)
	_head.rotation = Vector3(_nod, 0, -_sway * 0.6)
	if _glass and glass_view != null:
		_show_glass()


# O vidro sempre de frente para a câmera e para fora do corpo, para onde quer que ela vá
func _show_glass():
	var arm = _pivot.transform.basis * _body.transform.basis * _arm_nodes[1].transform.basis
	var hand = arm.xform(HAND) + (_pivot.transform.basis * _body.transform.basis).xform(_arm_nodes[1].translation)
	var roll = -GLASS_ROLL * clamp(hand.x / 0.25, -1.0, 1.0)
	var view = Basis(Vector3.RIGHT, -glass_view) * Basis(Vector3.BACK, roll) * Basis(Vector3.RIGHT, -GLASS_TILT)
	_glass.transform.basis = (arm.orthonormalized().inverse() * view).scaled(Vector3.ONE * GLASS_SIZE)
