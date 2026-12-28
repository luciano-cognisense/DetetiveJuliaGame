extends Spatial
# O ar de cada mundo: pó de sono, respingos do mar, brilhos do circo, neve, poeira, gaivotas e morcegos.


# Bichinhos que voam: [onde a asa se prende, batidas por segundo, pressa]
const FLYERS = {"bat": [0.07, 24.0, 1.1], "gull_fly": [0.03, 5.0, 0.45]}


var _flyers = []
var _time = 0.0


# area: AABB onde as partículas aparecem
func build(stage, mood, area, amount = 1.0):
	match stage:
		1:
			# Pó de sono: brilhos que descem devagar
			_fireflies(area, Color("cdb8ff"), int(16 * amount))
			_fireflies(area, Color("ffe08a"), int(10 * amount))
		2:
			# Respingos do mar, levados pela brisa
			var spray = _particles(int(12 * amount), 7.0, area, Vector3(1, -0.12, 0.1), 0.9, _ball(0.035), _plain(Color(1, 1, 1, 0.75)))
			spray.scale_amount_random = 0.6
		3:
			if ClayKit.place < 2:
				# Debaixo da lona: o brilho das luzes do show
				_fireflies(area, Color("ffe08a"), int(12 * amount))
				_fireflies(area, Color("ffb0c8"), int(7 * amount))
			else:
				var snow = _particles(int(60 * amount), 7.0, area, Vector3(0.25, -1, 0.1), 0.75, _ball(0.045), _plain(Color(1, 1, 1, 0.9)))
				snow.scale_amount_random = 0.6
		4:
			var streak = QuadMesh.new()
			streak.size = Vector2(1.5, 0.035)
			var dust = _particles(int(16 * amount), 5.0, area, Vector3(1, -0.05, 0.05), 3.2, streak, _plain(Color(1.0, 0.95, 0.8, 0.30)))
			dust.rotation_degrees.x = -50
			var grains = _particles(int(26 * amount), 6.0, area, Vector3(1, -0.15, 0.1), 2.0, _ball(0.03), _plain(Color("ffe9b0").linear_interpolate(mood["sky"], 0.3)))
			grains.scale_amount_random = 0.6


func _particles(amount, lifetime, area, direction, speed, mesh, material):
	var particles = CPUParticles.new()
	particles.amount = amount
	particles.lifetime = lifetime
	particles.preprocess = lifetime
	particles.local_coords = false
	particles.emission_shape = CPUParticles.EMISSION_SHAPE_BOX
	particles.emission_box_extents = area.size / 2.0
	particles.translation = area.position + area.size / 2.0
	particles.direction = direction.normalized()
	particles.spread = 8.0
	particles.gravity = Vector3()
	particles.initial_velocity = speed
	particles.initial_velocity_random = 0.4
	particles.mesh = mesh
	particles.material_override = material
	particles.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	# Nasce e some encolhendo, em vez de piscar
	var curve = Curve.new()
	for point in [Vector2(0, 0), Vector2(0.15, 1), Vector2(0.85, 1), Vector2(1, 0)]:
		curve.add_point(point)
	particles.scale_amount_curve = curve
	add_child(particles)
	return particles


func _fireflies(area, color, amount):
	var low = AABB(area.position, Vector3(area.size.x, 1.6, area.size.z))
	var quad = QuadMesh.new()
	quad.size = Vector2(0.42, 0.42)
	var glow = SpatialMaterial.new()
	glow.flags_unshaded = true
	glow.flags_transparent = true
	glow.params_blend_mode = SpatialMaterial.BLEND_MODE_ADD
	glow.params_billboard_mode = SpatialMaterial.BILLBOARD_PARTICLES
	glow.albedo_color = color
	glow.albedo_texture = ClayKit.glow_texture()
	var flies = _particles(amount, 5.0, low, Vector3(0.2, 1, 0), 0.28, quad, glow)
	flies.spread = 120.0
	flies.scale_amount_random = 0.5


func _ball(radius):
	var ball = SphereMesh.new()
	ball.radius = radius
	ball.height = radius * 2.0
	ball.radial_segments = 6
	ball.rings = 3
	return ball


func _plain(color):
	var material = SpatialMaterial.new()
	material.flags_unshaded = true
	material.albedo_color = color
	material.flags_transparent = color.a < 1.0
	material.params_cull_mode = SpatialMaterial.CULL_DISABLED
	return material


# Bichinho de asas dando voltas em torno de um ponto
func add_flyer(model, center, reach, scale, tint = Color.white):
	var root = Spatial.new()
	root.scale = Vector3.ONE * scale
	root.add_child(ClayKit.piece(model))
	var wings = []
	for side in [1, -1]:
		var hinge = Spatial.new()
		hinge.scale.x = side
		var wing = ClayKit.piece(model, Vector3(FLYERS[model][0], 0, 0), 0.0, 1.0, "Wing", ClayKit.material(tint))
		hinge.add_child(wing)
		root.add_child(hinge)
		wings.append(wing)
	add_child(root)
	_flyers.append({"node": root, "wings": wings, "center": center, "reach": reach, "phase": center.x * 1.7 + center.z, "flap": FLYERS[model][1], "pace": FLYERS[model][2]})
	_fly(_flyers[-1])


func animate(delta):
	_time += delta
	for flyer in _flyers:
		_fly(flyer)


func _path(flyer, t):
	return flyer["center"] + Vector3(sin(t) + 0.4 * sin(t * 2.3), 0.22 * sin(t * 3.1), 0.7 * sin(t * 1.4 + 1.0)) * flyer["reach"]


func _fly(flyer):
	var now = ClayKit.pose_time(_time)
	var t = now * flyer["pace"] + flyer["phase"]
	var here = _path(flyer, t)
	var ahead = _path(flyer, t + 0.05) - here
	flyer["node"].translation = here
	flyer["node"].rotation.y = atan2(ahead.x, ahead.z)
	var angle = sin(now * flyer["flap"] + flyer["phase"]) * 0.75 + 0.35
	for wing in flyer["wings"]:
		wing.rotation.z = angle


# Pausa também o que está no ar
func set_playing(value):
	for child in get_children():
		if child is CPUParticles:
			child.speed_scale = 1.0 if value else 0.0
